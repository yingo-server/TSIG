#!/usr/bin/env python3
"""TSIG gfont probe — standalone reader for KDraw/Kvenjoy .gfont files.

Supports v3 (plain), v5-v8 (TEA-CBC encrypted header + ZIP glyphs) and a
best-effort parser for the newer plaintext "enjoy" container.
No third-party dependencies.

Usage:
  python3 gfont_probe.py font.gfont [more.gfont ...]
  python3 gfont_probe.py --dump 永 font.gfont
  python3 gfont_probe.py --json font.gfont
"""
from __future__ import annotations

import argparse
import io
import json
import struct
import sys
import zipfile
from dataclasses import dataclass, field
from typing import Dict, List, Optional, Tuple

TEA_KEY = bytes([1, 9, 8, 9, 0, 8, 2, 6, 1, 9, 9, 2, 0, 8, 2, 8])
DELTA = 0x9E3779B9
MASK = 0xFFFFFFFF

FONT_TYPES = {0: "中文2500字库", 1: "none", 2: "English", 3: "中文3500字库", 4: "中文6900字库"}


def _tea_encrypt_block(block: bytes, key: bytes) -> bytes:
    x0, x1 = struct.unpack_from(">2I", block, 0)
    k0, k1, k2, k3 = struct.unpack_from(">4I", key, 0)
    s = 0
    for _ in range(16):
        s = (s + DELTA) & MASK
        x0 = (x0 + ((((x1 << 4) + k0) & MASK) ^ ((x1 + s) & MASK) ^ (((x1 >> 5) + k1) & MASK))) & MASK
        x1 = (x1 + ((((x0 << 4) + k2) & MASK) ^ ((x0 + s) & MASK) ^ (((x0 >> 5) + k3) & MASK))) & MASK
    return struct.pack(">2I", x0, x1)


def _tea_decrypt_block(block: bytes, key: bytes) -> bytes:
    x0, x1 = struct.unpack_from(">2I", block, 0)
    k0, k1, k2, k3 = struct.unpack_from(">4I", key, 0)
    s = (DELTA * 16) & MASK
    for _ in range(16):
        x1 = (x1 - ((((x0 << 4) + k2) & MASK) ^ ((x0 + s) & MASK) ^ (((x0 >> 5) + k3) & MASK))) & MASK
        x0 = (x0 - ((((x1 << 4) + k0) & MASK) ^ ((x1 + s) & MASK) ^ (((x1 >> 5) + k1) & MASK))) & MASK
        s = (s - DELTA) & MASK
    return struct.pack(">2I", x0, x1)


def _xor(a: bytes, b: bytes) -> bytes:
    return bytes(x ^ y for x, y in zip(a, b))


def tea_cbc_decrypt(cipher: bytes, key: bytes = TEA_KEY) -> bytes:
    """Decrypt the Kvenjoy TEA-CBC header container and strip its padding."""
    if len(cipher) % 8 != 0:
        raise ValueError("cipher length is not a multiple of 8")
    lpb = bytes(8)
    lcb = bytes(8)
    plain = bytearray()
    for i in range(0, len(cipher), 8):
        cb = cipher[i:i + 8]
        ccb = _xor(cb, lpb)
        lpb = _tea_decrypt_block(ccb, key)
        plain.extend(_xor(lpb, lcb))
        lcb = cb
    if not plain:
        return b""
    padding_size = plain[0] & 0x07
    plain_size = len(cipher) - 10 - padding_size
    if plain_size < 0:
        return b""
    start = 3 + padding_size
    return bytes(plain[start:start + plain_size])


def tea_cbc_encrypt(plain: bytes, key: bytes = TEA_KEY, rng=None) -> bytes:
    """Encrypt a header the Kvenjoy way (random salt + zero padding)."""
    import random as _random

    rng = rng or _random.Random(1)
    padding_size = (8 - ((len(plain) + 10) % 8)) % 8
    buf = bytearray()
    buf.append(0x20 | padding_size)
    buf.extend(rng.randrange(50, 128) for _ in range(padding_size + 2))
    buf.extend(plain)
    target = len(plain) + 10 + padding_size
    buf.extend(b"\x00" * (target - len(buf)))
    cipher = bytearray()
    lcb = bytes(8)
    lpb = bytes(8)
    for i in range(0, len(buf), 8):
        pb = bytes(buf[i:i + 8])
        cpb = _xor(pb, lcb)
        lcb = _xor(_tea_encrypt_block(cpb, key), lpb)
        cipher.extend(lcb)
        lpb = cpb
    return bytes(cipher)


class Reader:
    def __init__(self, data: bytes):
        self.data = data
        self.pos = 0

    def u8(self) -> int:
        v = self.data[self.pos]
        self.pos += 1
        return v

    def u16(self) -> int:
        v = struct.unpack_from(">H", self.data, self.pos)[0]
        self.pos += 2
        return v

    def u32(self) -> int:
        v = struct.unpack_from(">I", self.data, self.pos)[0]
        self.pos += 4
        return v

    def f32(self) -> float:
        v = struct.unpack_from(">f", self.data, self.pos)[0]
        self.pos += 4
        return v

    def raw(self, n: int) -> bytes:
        v = self.data[self.pos:self.pos + n]
        if len(v) != n:
            raise EOFError("unexpected end of data")
        self.pos += n
        return v

    def utf(self) -> str:
        n = self.u16()
        return self.raw(n).decode("utf-8", "replace")

    def raw_string(self) -> bytes:
        n = self.u16()
        return self.raw(n)


@dataclass
class Stroke:
    points: List[Tuple[float, float]] = field(default_factory=list)
    commands: List[int] = field(default_factory=list)


@dataclass
class Glyph:
    codepoint: int
    strokes: List[List[Tuple[float, float]]] = field(default_factory=list)
    bezier: int = 0
    priority: int = 0
    raw_point_count: int = 0

    def bbox(self):
        pts = [p for s in self.strokes for p in s]
        if not pts:
            return None
        xs = [p[0] for p in pts]
        ys = [p[1] for p in pts]
        return (min(xs), min(ys), max(xs), max(ys))


def parse_glyph(r: Reader) -> Glyph:
    code = r.u16()
    float_count = r.u32()
    if float_count > 2_000_000:
        raise ValueError(f"glyph {code}: absurd float count {float_count}")
    floats = [r.f32() for _ in range(float_count)]
    cmd_count = r.u32()
    if cmd_count > 2_000_000:
        raise ValueError(f"glyph {code}: absurd command count {cmd_count}")
    cmds = r.raw(cmd_count)
    # Optional trailing priority (4 bytes) when present.
    priority = 0
    remaining = len(r.data) - r.pos
    if remaining >= 4:
        try:
            priority = struct.unpack_from(">I", r.data, r.pos)[0]
        except struct.error:
            priority = 0

    glyph = Glyph(codepoint=code, priority=priority)
    pi = 0
    current: List[Tuple[float, float]] = []
    for cmd in cmds:
        if cmd == 0:
            if current:
                glyph.strokes.append(current)
                current = []
            current.append((floats[pi], floats[pi + 1]))
            pi += 2
        elif cmd == 1:
            current.append((floats[pi], floats[pi + 1]))
            pi += 2
        elif cmd == 2:
            # Cubic bezier: 2 control points + end point. For probing we keep the end
            # point and count the curve; the app flattens it for rendering.
            current.append((floats[pi + 4], floats[pi + 5]))
            pi += 6
            glyph.bezier += 1
        else:
            raise ValueError(f"glyph {code}: unknown command 0x{cmd:02x}")
    if current:
        glyph.strokes.append(current)
    glyph.raw_point_count = pi // 2
    return glyph


@dataclass
class GFont:
    version: int
    vendor: str = ""
    font_type: int = 0
    name: str = ""
    author: str = ""
    description: str = ""
    boundary: int = 0
    declared_glyphs: int = 0
    password: str = ""
    unknown: bytes = b""
    uuid: str = ""
    non_zipped: int = 0
    glyphs: Dict[int, Glyph] = field(default_factory=dict)
    warnings: List[str] = field(default_factory=list)
    container: str = "legacy"

    def meta(self) -> dict:
        return {
            "container": self.container,
            "version": self.version,
            "vendor": self.vendor,
            "type": self.font_type,
            "typeName": FONT_TYPES.get(self.font_type, str(self.font_type)),
            "name": self.name,
            "author": self.author,
            "description": self.description,
            "boundary": self.boundary,
            "declaredGlyphs": self.declared_glyphs,
            "password": self.password,
            "uuid": self.uuid,
            "nonZipped": self.non_zipped,
            "glyphs": len(self.glyphs),
            "warnings": self.warnings,
        }


def _parse_meta(r: Reader) -> None:
    pass


def parse_legacy(data: bytes) -> GFont:
    r = Reader(data)
    version = r.u32()
    font = GFont(version=version)
    if version >= 5:
        header_len = r.u32()
        if header_len == 0 or header_len > len(data):
            raise ValueError("invalid header length")
        enc = r.raw(header_len)
        header = tea_cbc_decrypt(enc)
        hr = Reader(header)
    else:
        hr = r  # plaintext header follows directly
    font.vendor = hr.utf()
    font.font_type = hr.u32()
    font.name = hr.utf()
    font.author = hr.utf()
    font.description = hr.utf()
    font.boundary = hr.u32()
    font.declared_glyphs = hr.u32()
    if version >= 2:
        font.password = hr.utf()
    if version >= 4:
        font.unknown = hr.raw_string()
    if version >= 7:
        font.uuid = hr.utf()
    # position r after header block for v5+ (already there); for plaintext sync pos
    if version < 5:
        r.pos = hr.pos
    n_nonzipped = r.u32()
    font.non_zipped = n_nonzipped
    if n_nonzipped > 4096:
        raise ValueError(f"absurd non-zipped glyph count {n_nonzipped}")
    for _ in range(n_nonzipped):
        start = r.pos
        g = parse_glyph(r)
        font.glyphs[g.codepoint] = g
        if r.pos <= start:
            raise ValueError("glyph parser made no progress")
    zip_start = r.pos
    _load_zip(font, data[zip_start:])
    return font


def _load_zip(font: GFont, blob: bytes) -> None:
    try:
        zf = zipfile.ZipFile(io.BytesIO(blob))
    except zipfile.BadZipFile:
        # maybe leading zeros; scan for PK\x03\x04
        idx = blob.find(b"PK\x03\x04")
        if idx < 0:
            raise
        font.warnings.append(f"ZIP magic found at +{idx} after non-zipped glyphs")
        zf = zipfile.ZipFile(io.BytesIO(blob[idx:]))
    count = 0
    dup = 0
    for name in zf.namelist():
        base = name.rsplit("/", 1)[-1]
        if not base.isdigit():
            font.warnings.append(f"ignored ZIP entry {name!r}")
            continue
        cp = int(base)
        raw = zf.read(name)
        try:
            g = parse_glyph(Reader(raw))
        except Exception as exc:  # noqa: BLE001
            font.warnings.append(f"bad glyph {name}: {exc}")
            continue
        if cp in font.glyphs:
            dup += 1
        font.glyphs[cp] = g
        count += 1
    if dup:
        font.warnings.append(f"{dup} duplicate codepoints (last wins)")
    if count != font.declared_glyphs and count + font.non_zipped != font.declared_glyphs:
        font.warnings.append(
            f"declared {font.declared_glyphs} glyphs, got {count} zip + {font.non_zipped} non-zipped"
        )


def parse_enjoy(data: bytes, start: int) -> GFont:
    font = GFont(version=3, container="enjoy")
    r = Reader(data)
    r.pos = start + 5  # skip b"enjoy"
    string_count = r.u32()
    strings = [r.utf() for _ in range(min(string_count, 8))]
    font.name = strings[0] if strings else ""
    font.author = strings[1] if len(strings) > 1 else ""
    font.description = strings[2] if len(strings) > 2 else ""
    if len(strings) > 3:
        font.vendor = strings[3]
    font.boundary = r.u16()
    r.u16()
    font.declared_glyphs = r.u16()
    r.u16()
    preview_count = r.u32()
    font.warnings.append(f"enjoy preview records: {preview_count}")
    for _ in range(preview_count):
        r.u16()
        m = r.u32()
        r.raw(m * 4)
        n = r.u32()
        r.raw(n)
    zip_pos = r.pos
    blob = data[zip_pos:]
    if not blob.startswith(b"PK"):
        idx = blob.find(b"PK\x03\x04")
        if idx >= 0:
            blob = blob[idx:]
    _load_zip(font, blob)
    return font


def parse_gfont(data: bytes) -> GFont:
    if len(data) < 16:
        raise ValueError("file too small")
    version = struct.unpack_from(">I", data, 0)[0]
    if version in (3, 5, 6, 7, 8):
        try:
            return parse_legacy(data)
        except Exception as legacy_exc:  # noqa: BLE001
            idx = data.find(b"enjoy")
            if idx >= 0:
                try:
                    return parse_enjoy(data, idx)
                except Exception as enjoy_exc:  # noqa: BLE001
                    raise ValueError(f"legacy parse failed: {legacy_exc}; enjoy parse failed: {enjoy_exc}")
            raise
    idx = data.find(b"enjoy")
    if idx >= 0:
        return parse_enjoy(data, idx)
    raise ValueError(f"unknown gfont version {version}")


def cmd_probe(paths: List[str], as_json: bool) -> int:
    out = []
    for path in paths:
        try:
            data = open(path, "rb").read()
            font = parse_gfont(data)
            meta = font.meta()
            meta["file"] = path
            meta["size"] = len(data)
            if as_json:
                out.append(meta)
            else:
                print(f"== {path} ({len(data):,} bytes)")
                print(json.dumps(meta, ensure_ascii=False, indent=2))
        except Exception as exc:  # noqa: BLE001
            print(f"!! {path}: {type(exc).__name__}: {exc}", file=sys.stderr)
            if not as_json:
                continue
    if as_json:
        print(json.dumps(out, ensure_ascii=False, indent=2))
    return 0


def cmd_dump(paths: List[str], text: str) -> int:
    for path in paths:
        data = open(path, "rb").read()
        try:
            font = parse_gfont(data)
        except Exception as exc:  # noqa: BLE001
            print(f"!! {path}: {exc}", file=sys.stderr)
            continue
        print(f"== {path} · {font.name} (v{font.version})")
        for ch in text:
            cp = ord(ch)
            g = font.glyphs.get(cp)
            if not g:
                print(f"  U+{cp:04X} {ch}: MISSING")
                continue
            bb = g.bbox()
            print(
                f"  U+{cp:04X} {ch}: strokes={len(g.strokes)} points={g.raw_point_count} "
                f"bezier={g.bezier} bbox={None if bb is None else tuple(round(v, 1) for v in bb)}"
            )
            for i, stroke in enumerate(g.strokes[:8]):
                pts = " ".join(f"({x:.1f},{y:.1f})" for x, y in stroke[:6])
                print(f"    stroke[{i}] n={len(stroke)}: {pts}{' ...' if len(stroke) > 6 else ''}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description="TSIG gfont probe")
    ap.add_argument("files", nargs="+")
    ap.add_argument("--json", action="store_true", help="emit JSON")
    ap.add_argument("--dump", metavar="TEXT", help="dump glyphs for characters in TEXT")
    args = ap.parse_args()
    if args.dump:
        return cmd_dump(args.files, args.dump)
    return cmd_probe(args.files, args.json)


if __name__ == "__main__":
    raise SystemExit(main())

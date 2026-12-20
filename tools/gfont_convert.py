#!/usr/bin/env python3
"""Convert between .gfont and TSIG .tfont (trajectory font).

Usage:
  python3 tools/gfont_convert.py in.gfont out.tfont
  python3 tools/gfont_convert.py in.tfont out.gfont
  python3 tools/gfont_convert.py --inspect in.tfont
"""
from __future__ import annotations

import io
import os
import struct
import sys
import zipfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gfont_probe import TEA_KEY, parse_gfont, tea_cbc_encrypt, GFont, Glyph, parse_glyph, Reader  # noqa: E402

TFONT_MAGIC = b"TFONT\x01"


def write_tfont(font: GFont, path: str) -> None:
    name = font.name.encode("utf-8")
    flags = 1  # y-down
    units = font.boundary or 1000
    header = bytearray()
    header += TFONT_MAGIC
    header += struct.pack(">HBH", units, flags, len(name)) + name
    codes = sorted(font.glyphs)
    header += struct.pack(">I", len(codes))
    blocks = {}
    for cp in codes:
        g = font.glyphs[cp]
        b = bytearray()
        b += struct.pack(">hH", 0, len(g.strokes))
        for st in g.strokes:
            b += struct.pack(">H", len(st))
            for x, y in st:
                b += struct.pack(">hh", max(-32768, min(32767, int(round(x)))), max(-32768, min(32767, int(round(y)))))
        blocks[cp] = bytes(b)
    offset = len(header) + 12 * len(codes)
    index = bytearray()
    for cp in codes:
        data = blocks[cp]
        index += struct.pack(">III", cp, offset, len(data))
        offset += len(data)
    with open(path, "wb") as f:
        f.write(header)
        f.write(index)
        for cp in codes:
            f.write(blocks[cp])
    print(f"wrote {path}: {len(codes)} glyphs, {os.path.getsize(path):,} bytes")


def read_tfont(path: str):
    data = open(path, "rb").read()
    if data[:6] != TFONT_MAGIC:
        raise ValueError("not a tfont file")
    pos = 6
    units, flags, name_len = struct.unpack_from(">HBH", data, pos)
    pos += 5
    name = data[pos:pos + name_len].decode("utf-8", "replace")
    pos += name_len
    (count,) = struct.unpack_from(">I", data, pos)
    pos += 4
    glyphs = {}
    for i in range(count):
        cp, off, length = struct.unpack_from(">III", data, pos)
        pos += 12
        p = off
        advance, stroke_count = struct.unpack_from(">hH", data, p)
        p += 4
        strokes = []
        for _ in range(stroke_count):
            (n,) = struct.unpack_from(">H", data, p)
            p += 2
            pts = []
            for _ in range(n):
                x, y = struct.unpack_from(">hh", data, p)
                p += 4
                pts.append((float(x), float(y)))
            strokes.append(pts)
        glyphs[cp] = strokes
    return units, bool(flags & 1), name, glyphs


def write_gfont_from_tfont(name: str, units: int, glyphs: dict, path: str) -> None:
    header = bytearray()
    def utf(s: str):
        b = s.encode("utf-8")
        return struct.pack(">H", len(b)) + b
    header += utf("tsig")
    header += struct.pack(">I", 4)
    header += utf(name)
    header += utf("TSIG")
    header += utf("converted from tfont")
    header += struct.pack(">II", units, len(glyphs))
    header += utf("")          # password
    header += struct.pack(">H", 0)  # unknown raw
    enc = tea_cbc_encrypt(bytes(header), TEA_KEY)
    out = bytearray()
    out += struct.pack(">II", 6, len(enc))
    out += enc
    out += struct.pack(">I", 0)
    zbuf = io.BytesIO()
    with zipfile.ZipFile(zbuf, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for cp, strokes in glyphs.items():
            floats = []
            cmds = []
            for st in strokes:
                if not st:
                    continue
                cmds.append(0)
                floats.extend(st[0])
                for pt in st[1:]:
                    cmds.append(1)
                    floats.extend(pt)
            gb = bytearray()
            gb += struct.pack(">HI", cp & 0xFFFF, len(floats))
            for f in floats:
                gb += struct.pack(">f", float(f))
            gb += struct.pack(">I", len(cmds)) + bytes(cmds)
            zf.writestr(str(cp), bytes(gb))
    out += zbuf.getvalue()
    with open(path, "wb") as f:
        f.write(out)
    print(f"wrote {path}: {len(glyphs)} glyphs, {len(out):,} bytes")


def main() -> int:
    if len(sys.argv) < 3:
        print(__doc__)
        return 2
    src, dst = sys.argv[1], sys.argv[2]
    if src.lower().endswith(".tfont"):
        units, ydown, name, glyphs = read_tfont(src)
        write_gfont_from_tfont(name, units, glyphs, dst)
    else:
        font = parse_gfont(open(src, "rb").read())
        write_tfont(font, dst)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

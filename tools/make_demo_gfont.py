#!/usr/bin/env python3
"""Generate the bundled TSIG demo .gfont (our own strokes, no third-party font data).

Output: app/assets/fonts/tsig_demo.gfont  (gfont v6, TEA-CBC header + ZIP glyphs)
The strokes are hand-authored rough calligraphy so the app has something to render.
"""
from __future__ import annotations

import io
import os
import random
import struct
import sys
import zipfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gfont_probe import tea_cbc_encrypt  # noqa: E402


def stroke(*pts):
    return list(pts)


GLYPHS = {
    "点": [
        stroke((0, -500), (0, -320)),
        stroke((-150, -430), (120, -430)),
        stroke((-100, -320), (-100, -180), (100, -180), (100, -320)),
        stroke((-170, -100), (-130, -60)),
        stroke((-70, -110), (-40, -60)),
        stroke((20, -110), (50, -60)),
        stroke((110, -110), (150, -60)),
    ],
    "石": [
        stroke((-210, -430), (190, -430)),
        stroke((-50, -430), (-130, -250), (-200, -80)),
        stroke((-110, -210), (-110, -70), (150, -70), (150, -210)),
    ],
    "成": [
        stroke((-190, -380), (170, -380)),
        stroke((0, -490), (-30, -300), (-160, -90)),
        stroke((-60, -280), (140, -280), (140, -90), (100, -120)),
        stroke((80, -480), (120, -200), (210, -80)),
        stroke((150, -270), (70, -110)),
        stroke((200, -470), (235, -420)),
    ],
    "金": [
        stroke((0, -500), (-160, -330)),
        stroke((0, -500), (160, -330)),
        stroke((-120, -360), (120, -360)),
        stroke((-100, -260), (100, -260)),
        stroke((0, -360), (0, -90)),
        stroke((-150, -190), (-110, -120)),
        stroke((150, -190), (110, -120)),
        stroke((-170, -90), (170, -90)),
    ],
    "T": [
        stroke((-140, -430), (140, -430)),
        stroke((0, -430), (0, -40)),
    ],
    "S": [
        stroke((130, -400), (40, -460), (-90, -460), (-140, -390), (-110, -310), (90, -250), (140, -170), (90, -80), (-50, -40), (-140, -90)),
    ],
    "I": [
        stroke((-100, -460), (100, -460)),
        stroke((0, -460), (0, -40)),
        stroke((-100, -40), (100, -40)),
    ],
    "G": [
        stroke((150, -400), (70, -460), (-60, -460), (-150, -380), (-150, -120), (-60, -40), (80, -40), (150, -110), (150, -250), (30, -250)),
    ],
    "·": [
        stroke((0, -260), (2, -258)),
    ],
    " ": [],
}


def encode_glyph(cp: int, strokes) -> bytes:
    floats = []
    cmds = []
    for st in strokes:
        if not st:
            continue
        cmds.append(0)
        floats.extend([st[0][0], st[0][1]])
        for x, y in st[1:]:
            cmds.append(1)
            floats.extend([x, y])
    buf = bytearray()
    buf += struct.pack(">HI", cp, len(floats))
    for f in floats:
        buf += struct.pack(">f", float(f))
    buf += struct.pack(">I", len(cmds))
    buf += bytes(cmds)
    return bytes(buf)


def utf(s: str) -> bytes:
    b = s.encode("utf-8")
    return struct.pack(">H", len(b)) + b


def main(out_path: str):
    header = bytearray()
    header += utf("tsig")
    header += struct.pack(">I", 4)  # Chinese 6900-ish
    header += utf("TSIG 演示字库")
    header += utf("TSIG")
    header += utf("点石成金 · Transmuting Stone into Gold")
    header += struct.pack(">I", 600)  # boundary（缩放到适合手机预览的字面大小）
    header += struct.pack(">I", len(GLYPHS))
    header += utf("")  # password (v2+)
    header += struct.pack(">H", 0)  # unknown raw (v4+)
    enc = tea_cbc_encrypt(bytes(header), rng=random.Random(20261220))

    out = bytearray()
    out += struct.pack(">II", 6, len(enc))
    out += enc
    out += struct.pack(">I", 0)  # no non-zipped glyphs

    zbuf = io.BytesIO()
    with zipfile.ZipFile(zbuf, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for ch, strokes in GLYPHS.items():
            zf.writestr(str(ord(ch)), encode_glyph(ord(ch), strokes))
    out += zbuf.getvalue()

    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    with open(out_path, "wb") as f:
        f.write(out)
    print(f"wrote {out_path} ({len(out):,} bytes, {len(GLYPHS)} glyphs)")


if __name__ == "__main__":
    target = sys.argv[1] if len(sys.argv) > 1 else os.path.join(
        os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "app/assets/fonts/tsig_demo.gfont"
    )
    main(target)

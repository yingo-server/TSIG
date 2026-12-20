import 'dart:convert';
import 'dart:typed_data';

import '../gfont/gfont_models.dart';

/// TSIG trajectory font (`.tfont`) — plaintext, indexed, random-access font.
///
/// Layout (big-endian):
///   magic "TFONT\x01" | u16 unitsPerEm | u8 flags | u16 nameLen | name
///   u32 glyphCount | index[glyphCount] { u32 cp, u32 offset, u32 length }
///   glyph blocks: i16 advance | u16 strokeCount | stroke { u16 n | (i16 x, i16 y)* }
///
/// Unlike gfont it is not encrypted, is not a ZIP, supports only 16-bit coords
/// (font units), and allows seeking directly to one glyph.
class TFont {
  final int unitsPerEm;
  final bool yDown;
  final String name;
  final Map<int, TFontGlyph> glyphs;

  const TFont({
    this.unitsPerEm = 1000,
    this.yDown = true,
    this.name = '',
    required this.glyphs,
  });

  int get length => glyphs.length;

  GGlyph? toGGlyph(int cp) {
    final g = glyphs[cp];
    if (g == null) return null;
    return GGlyph(
      codepoint: cp,
      strokes: [
        for (final s in g.strokes)
          if (s.isNotEmpty) GStroke([for (final p in s) GPoint(p.$1.toDouble(), p.$2.toDouble())]),
      ],
    );
  }
}

class TFontGlyph {
  final int advance;
  final List<List<(int, int)>> strokes;
  const TFontGlyph({this.advance = 0, required this.strokes});
}

class TFontCodec {
  const TFontCodec._();

  static const List<int> _magic = [0x54, 0x46, 0x4f, 0x4e, 0x54, 0x01];

  static TFont parse(Uint8List data) {
    final bd = ByteData.sublistView(data);
    if (data.length < 20) throw const FormatException('tfont 文件过短');
    for (var i = 0; i < _magic.length; i++) {
      if (data[i] != _magic[i]) throw const FormatException('不是 tfont 文件（magic 不符）');
    }
    var pos = 6;
    final unitsPerEm = bd.getUint16(pos, Endian.big);
    pos += 2;
    final flags = bd.getUint8(pos);
    pos += 1;
    final nameLen = bd.getUint16(pos, Endian.big);
    pos += 2;
    final name = utf8.decode(data.sublist(pos, pos + nameLen), allowMalformed: true);
    pos += nameLen;
    final glyphCount = bd.getUint32(pos, Endian.big);
    pos += 4;
    if (pos + glyphCount * 12 > data.length) throw const FormatException('tfont 索引越界');
    final glyphs = <int, TFontGlyph>{};
    for (var i = 0; i < glyphCount; i++) {
      final cp = bd.getUint32(pos, Endian.big);
      final off = bd.getUint32(pos + 4, Endian.big);
      final len = bd.getUint32(pos + 8, Endian.big);
      pos += 12;
      if (off + len > data.length) continue;
      var p = off;
      final advance = bd.getInt16(p, Endian.big);
      p += 2;
      final strokeCount = bd.getUint16(p, Endian.big);
      p += 2;
      final strokes = <List<(int, int)>>[];
      for (var s = 0; s < strokeCount; s++) {
        if (p + 2 > off + len) break;
        final n = bd.getUint16(p, Endian.big);
        p += 2;
        final pts = <(int, int)>[];
        for (var k = 0; k < n; k++) {
          if (p + 4 > off + len) break;
          pts.add((bd.getInt16(p, Endian.big), bd.getInt16(p + 2, Endian.big)));
          p += 4;
        }
        strokes.add(pts);
      }
      glyphs[cp] = TFontGlyph(advance: advance, strokes: strokes);
    }
    return TFont(unitsPerEm: unitsPerEm, yDown: flags & 1 == 1, name: name, glyphs: glyphs);
  }

  static Uint8List encode(TFont font) {
    final nameBytes = utf8.encode(font.name);
    final header = BytesBuilder();
    void u16(int v) => header.add([(v >> 8) & 0xff, v & 0xff]);
    void u32(int v) => header.add([(v >> 24) & 0xff, (v >> 16) & 0xff, (v >> 8) & 0xff, v & 0xff]);
    header.add(_magic);
    u16(font.unitsPerEm);
    header.add([font.yDown ? 1 : 0]);
    u16(nameBytes.length);
    header.add(nameBytes);
    final codes = font.glyphs.keys.toList()..sort();
    u32(codes.length);

    final blocks = <int, Uint8List>{};
    for (final cp in codes) {
      final g = font.glyphs[cp]!;
      final b = BytesBuilder();
      void s16(num n) { final v = n.toInt(); b.add([(v >> 8) & 0xff, v & 0xff]); }
      void s32(int v) => b.add([(v >> 24) & 0xff, (v >> 16) & 0xff, (v >> 8) & 0xff, v & 0xff]);
      s16(g.advance.clamp(-32768, 32767));
      s16(g.strokes.length);
      for (final st in g.strokes) {
        s16(st.length);
        for (final p in st) {
          s16(p.$1.clamp(-32768, 32767));
          s16(p.$2.clamp(-32768, 32767));
        }
      }
      blocks[cp] = b.takeBytes();
    }
    final head = header.takeBytes();
    var offset = head.length + codes.length * 12;
    final index = BytesBuilder();
    for (final cp in codes) {
      index.add([(cp >> 24) & 0xff, (cp >> 16) & 0xff, (cp >> 8) & 0xff, cp & 0xff]);
      index.add([
        (offset >> 24) & 0xff,
        (offset >> 16) & 0xff,
        (offset >> 8) & 0xff,
        offset & 0xff,
      ]);
      final len = blocks[cp]!.length;
      index.add([(len >> 24) & 0xff, (len >> 16) & 0xff, (len >> 8) & 0xff, len & 0xff]);
      offset += len;
    }
    final out = BytesBuilder();
    out.add(head);
    out.add(index.takeBytes());
    for (final cp in codes) {
      out.add(blocks[cp]!);
    }
    return out.takeBytes();
  }

  static TFont fromGFont(GFont font) {
    final glyphs = <int, TFontGlyph>{};
    for (final e in font.glyphs.entries) {
      final strokes = <List<(int, int)>>[];
      for (final st in e.value.strokes) {
        if (st.points.isEmpty) continue;
        strokes.add([for (final p in st.points) (p.x.round(), p.y.round())]);
      }
      glyphs[e.key] = TFontGlyph(advance: font.meta.boundary, strokes: strokes);
    }
    return TFont(
      unitsPerEm: font.meta.boundary,
      yDown: true,
      name: font.meta.name,
      glyphs: glyphs,
    );
  }

  static GFont toGFont(TFont font) {
    final glyphs = <int, GGlyph>{};
    for (final e in font.glyphs.entries) {
      glyphs[e.key] = GGlyph(
        codepoint: e.key,
        strokes: [
          for (final st in e.value.strokes)
            if (st.isNotEmpty)
              GStroke([for (final p in st) GPoint(p.$1.toDouble(), p.$2.toDouble())]),
        ],
      );
    }
    return GFont(
      meta: GFontMeta(
        version: 6,
        vendor: 'tsig',
        fontType: 4,
        name: font.name,
        boundary: font.unitsPerEm,
        declaredGlyphs: glyphs.length,
      ),
      glyphs: glyphs,
    );
  }
}

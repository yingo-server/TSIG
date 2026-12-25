import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'gfont_models.dart';
import 'tea_cipher.dart';

/// Binary reader for the big-endian gfont layout.
class _Reader {
  final Uint8List data;
  int pos;

  _Reader(this.data, [this.pos = 0]);

  int get remaining => data.length - pos;

  int u8() {
    if (pos >= data.length) throw const FormatException('gfont: unexpected EOF');
    return data[pos++];
  }

  int u16() {
    _need(2);
    final v = (data[pos] << 8) | data[pos + 1];
    pos += 2;
    return v;
  }

  int u32() {
    _need(4);
    final v = (data[pos] << 24) |
        (data[pos + 1] << 16) |
        (data[pos + 2] << 8) |
        data[pos + 3];
    pos += 4;
    return v;
  }

  double f32() {
    _need(4);
    final bd = ByteData.sublistView(data, pos, pos + 4);
    pos += 4;
    return bd.getFloat32(0, Endian.big);
  }

  Uint8List bytes(int n) {
    _need(n);
    final out = Uint8List.sublistView(data, pos, pos + n);
    pos += n;
    return out;
  }

  String utf() {
    final n = u16();
    return utf8.decode(bytes(n), allowMalformed: true);
  }

  Uint8List rawString() {
    final n = u16();
    return bytes(n);
  }

  void _need(int n) {
    if (pos + n > data.length) {
      throw const FormatException('gfont: unexpected EOF');
    }
  }
}

class _Writer {
  final BytesBuilder _b = BytesBuilder(copy: false);

  void u16(int v) => _b.add([(v >> 8) & 0xff, v & 0xff]);

  void u32(int v) =>
      _b.add([(v >> 24) & 0xff, (v >> 16) & 0xff, (v >> 8) & 0xff, v & 0xff]);

  void f32(double v) {
    final bd = ByteData(4)..setFloat32(0, v, Endian.big);
    _b.add(bd.buffer.asUint8List());
  }

  void utf(String s) {
    final b = Uint8List.fromList(utf8.encode(s));
    if (b.length > 0xFFFF) throw const FormatException('gfont: string too long');
    u16(b.length);
    _b.add(b);
  }

  void rawString(List<int> b) {
    u16(b.length);
    _b.add(b);
  }

  void raw(List<int> b) => _b.add(b);

  Uint8List take() => _b.takeBytes();
}

class GFontParseException implements Exception {
  final String message;
  const GFontParseException(this.message);
  @override
  String toString() => 'GFontParseException: $message';
}

class GFontCodec {
  const GFontCodec._();

  static const int versionPlain = 3;
  static const List<int> _zipMagic = [0x50, 0x4b, 0x03, 0x04];

  /// Parse a `.gfont` file. Tries legacy (plain v3 / TEA v5-v8) first, then
  /// falls back to the newer plaintext `enjoy` container.
  static GFont parse(Uint8List data) {
    if (data.length < 12) {
      throw const GFontParseException('文件过短，不是有效的 gfont');
    }
    final r = _Reader(data);
    final version = r.u32();
    if (const [3, 5, 6, 7, 8].contains(version)) {
      try {
        return _parseLegacy(data, r, version);
      } catch (e) {
        final enjoy = _tryEnjoy(data);
        if (enjoy != null) return enjoy;
        if (e is GFontParseException) rethrow;
        throw GFontParseException('解析失败：$e');
      }
    }
    final enjoy = _tryEnjoy(data);
    if (enjoy != null) return enjoy;
    throw GFontParseException('未知 gfont 版本：$version');
  }

  static GFont _parseLegacy(Uint8List data, _Reader r, int version) {
    late _Reader hr;
    if (version >= 5) {
      final headerLen = r.u32();
      if (headerLen == 0 || headerLen > r.remaining) {
        throw const GFontParseException('加密头长度无效');
      }
      final cipher = r.bytes(headerLen);
      final plain = teaCbcDecrypt(cipher);
      if (plain.isEmpty) throw const GFontParseException('TEA 头解密失败');
      hr = _Reader(plain);
    } else {
      hr = r;
    }

    final vendor = hr.utf();
    final fontType = hr.u32();
    final name = hr.utf();
    final author = hr.utf();
    final description = hr.utf();
    final boundary = hr.u32();
    final declared = hr.u32();
    String password = '';
    if (version >= 2) password = hr.utf();
    if (version >= 4) hr.rawString(); // unknown
    String uuid = '';
    if (version >= 7) uuid = hr.utf();
    if (version < 5) r.pos = hr.pos;

    final warnings = <String>[];
    final glyphs = <int, GGlyph>{};
    final nonZipped = r.u32();
    if (nonZipped > 4096) {
      throw GFontParseException('非压缩字形数量异常：$nonZipped');
    }
    for (var i = 0; i < nonZipped; i++) {
      final g = _parseGlyph(r, readPriority: false);
      glyphs[g.codepoint] = g;
    }

    var remaining = Uint8List.sublistView(data, r.pos);
    if (!_startsWith(remaining, _zipMagic)) {
      final idx = _indexOf(remaining, _zipMagic);
      if (idx < 0) {
        throw const GFontParseException('找不到 ZIP 字形区');
      }
      if (idx > 0) warnings.add('ZIP 区前有 $idx 字节填充');
      remaining = Uint8List.sublistView(remaining, idx);
    }

    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(remaining, verify: false);
    } catch (e) {
      throw GFontParseException('ZIP 解码失败：$e');
    }
    var zipCount = 0;
    var duplicates = 0;
    for (final f in archive) {
      if (!f.isFile) continue;
      final base = f.name.split('/').last;
      if (!RegExp(r'^\d+$').hasMatch(base)) {
        warnings.add('忽略非码点条目 ${f.name}');
        continue;
      }
      final cp = int.tryParse(base);
      if (cp == null || cp > 0xFFFF) {
        warnings.add('忽略越界条目 ${f.name}');
        continue;
      }
      final Uint8List content;
      final raw = f.content;
      if (raw is Uint8List) {
        content = raw;
      } else if (raw is List<int>) {
        content = Uint8List.fromList(raw);
      } else {
        warnings.add('条目 ${f.name} 内容不可读');
        continue;
      }
      try {
        final g = _parseGlyph(_Reader(content), readPriority: true, forcedCode: cp);
        if (glyphs.containsKey(cp)) duplicates++;
        glyphs[cp] = g;
        zipCount++;
      } catch (e) {
        warnings.add('条目 ${f.name} 解析失败：$e');
      }
    }
    if (duplicates > 0) warnings.add('$duplicates 个重复码点（后写覆盖）');
    if (zipCount != declared && zipCount + nonZipped != declared) {
      warnings.add('声明 $declared 字，实际 ZIP $zipCount + 非压缩 $nonZipped');
    }

    return GFont(
      meta: GFontMeta(
        version: version,
        container: 'legacy',
        vendor: vendor,
        fontType: fontType,
        name: name,
        author: author,
        description: description,
        boundary: boundary,
        declaredGlyphs: declared,
        password: password,
        uuid: uuid,
      ),
      glyphs: glyphs,
      nonZipped: nonZipped,
      warnings: warnings,
    );
  }

  static GFont? _tryEnjoy(Uint8List data) {
    final marker = utf8.encode('enjoy');
    final pos = _indexOf(data, marker);
    if (pos < 0) return null;
    try {
      final r = _Reader(data, pos + marker.length);
      final stringCount = r.u32();
      if (stringCount > 8) return null;
      final strings = [for (var i = 0; i < stringCount; i++) r.utf()];
      final boundary = r.u16();
      r.u16();
      final declared = r.u16();
      r.u16();
      final previewCount = r.u32();
      if (previewCount > 4096) return null;
      for (var i = 0; i < previewCount; i++) {
        r.u16();
        final floats = r.u32();
        if (floats > 100000) return null;
        r.bytes(floats * 4);
        final points = r.u32();
        if (points > 100000) return null;
        r.bytes(points);
      }
      var blob = Uint8List.sublistView(data, r.pos);
      final zipIdx = _indexOf(blob, _zipMagic);
      if (zipIdx < 0) return null;
      blob = Uint8List.sublistView(blob, zipIdx);
      final archive = ZipDecoder().decodeBytes(blob, verify: false);
      final glyphs = <int, GGlyph>{};
      final warnings = <String>['enjoy 容器（宽松解析）'];
      for (final f in archive) {
        if (!f.isFile) continue;
        final base = f.name.split('/').last;
        if (!RegExp(r'^\d+$').hasMatch(base)) continue;
        final cp = int.tryParse(base);
        if (cp == null || cp > 0xFFFF) continue;
        final raw = f.content;
        if (raw is! List<int>) continue;
        try {
          glyphs[cp] = _parseGlyph(_Reader(Uint8List.fromList(raw)), readPriority: true, forcedCode: cp);
        } catch (e) {
          warnings.add('条目 ${f.name} 解析失败：$e');
        }
      }
      return GFont(
        meta: GFontMeta(
          version: 3,
          container: 'enjoy',
          vendor: strings.length > 3 ? strings[3] : 'kvenjoy',
          fontType: boundary >= 700 ? 4 : 3,
          name: strings.isNotEmpty ? strings[0] : '',
          author: strings.length > 1 ? strings[1] : '',
          description: strings.length > 2 ? strings[2] : '',
          boundary: boundary,
          declaredGlyphs: declared,
        ),
        glyphs: glyphs,
        warnings: warnings,
      );
    } catch (_) {
      return null;
    }
  }

  static GGlyph _parseGlyph(_Reader r, {bool readPriority = false, int? forcedCode}) {
    final code = r.u16();
    final floatCount = r.u32();
    if (floatCount > 2000000) {
      throw FormatException('字形 U+${code.toRadixString(16)} 坐标数异常：$floatCount');
    }
    final floats = Float64List(floatCount);
    for (var i = 0; i < floatCount; i++) {
      floats[i] = r.f32();
    }
    final cmdCount = r.u32();
    if (cmdCount > 2000000) {
      throw FormatException('字形 U+${code.toRadixString(16)} 命令数异常：$cmdCount');
    }
    final cmds = r.bytes(cmdCount);
    var priority = 0;
    if (readPriority && r.remaining >= 4) {
      priority = r.u32();
    }

    final strokes = <GStroke>[];
    var current = <GPoint>[];
    var pi = 0;
    var bezier = 0;
    var bezierForStroke = 0;

    void flush() {
      if (current.isNotEmpty) {
        strokes.add(GStroke(current, bezierCount: bezierForStroke));
        current = <GPoint>[];
        bezierForStroke = 0;
      }
    }

    for (final cmd in cmds) {
      if (cmd == 0) {
        flush();
        if (pi + 2 > floats.length) break;
        current.add(GPoint(floats[pi], floats[pi + 1]));
        pi += 2;
      } else if (cmd == 1) {
        if (pi + 2 > floats.length) break;
        current.add(GPoint(floats[pi], floats[pi + 1]));
        pi += 2;
      } else if (cmd == 2) {
        if (pi + 6 > floats.length) break;
        final p0 = current.isNotEmpty ? current.last : GPoint(floats[pi], floats[pi + 1]);
        final c1 = GPoint(floats[pi], floats[pi + 1]);
        final c2 = GPoint(floats[pi + 2], floats[pi + 3]);
        final p3 = GPoint(floats[pi + 4], floats[pi + 5]);
        pi += 6;
        bezier++;
        bezierForStroke++;
        // Flatten the cubic bezier into 10 line segments.
        for (var s = 1; s <= 10; s++) {
          final t = s / 10.0;
          final mt = 1 - t;
          final x = mt * mt * mt * p0.x +
              3 * mt * mt * t * c1.x +
              3 * mt * t * t * c2.x +
              t * t * t * p3.x;
          final y = mt * mt * mt * p0.y +
              3 * mt * mt * t * c1.y +
              3 * mt * t * t * c2.y +
              t * t * t * p3.y;
          current.add(GPoint(x, y));
        }
      } else {
        throw FormatException('字形 U+${code.toRadixString(16)} 未知命令 0x${cmd.toRadixString(16)}');
      }
    }
    flush();

    return GGlyph(
      codepoint: forcedCode ?? code,
      strokes: strokes,
      priority: priority,
      rawPointCount: pi ~/ 2,
      bezierCount: bezier,
    );
  }

  /// Serialize a font back to `.gfont` (default version 6: TEA-CBC header + ZIP).
  ///
  /// The output is always a fresh archive with one entry per glyph, named by
  /// decimal codepoint. Non-zipped glyphs are not written.
  static Uint8List encode(GFont font, {int? version}) {
    final v = version ?? (font.meta.version >= 5 ? font.meta.version : 6);
    final w = _Writer();
    w.raw([
      (v >> 24) & 0xff,
      (v >> 16) & 0xff,
      (v >> 8) & 0xff,
      v & 0xff,
    ]);
    final hw = _Writer();
    hw.utf(font.meta.vendor);
    hw.u32(font.meta.fontType);
    hw.utf(font.meta.name);
    hw.utf(font.meta.author);
    hw.utf(font.meta.description);
    hw.u32(font.meta.boundary);
    hw.u32(font.glyphs.length);
    if (v >= 2) hw.utf(font.meta.password);
    if (v >= 4) hw.rawString(const []);
    if (v >= 7) hw.utf(font.meta.uuid);
    final header = hw.take();
    if (v >= 5) {
      final enc = teaCbcEncrypt(header, seed: 20261220);
      w.u32(enc.length);
      w.raw(enc);
    } else {
      w.raw(header);
    }
    w.u32(0); // non-zipped glyphs

    final archive = Archive();
    final codes = font.glyphs.keys.toList()..sort();
    for (final cp in codes) {
      final g = font.glyphs[cp]!;
      archive.add(ArchiveFile.bytes('$cp', _encodeGlyph(g)));
    }
    final zip = ZipEncoder().encodeBytes(archive);
    w.raw(zip);
    return w.take();
  }

  static Uint8List _encodeGlyph(GGlyph g) {
    final floats = <double>[];
    final cmds = <int>[];
    for (final s in g.strokes) {
      if (s.points.isEmpty) continue;
      cmds.add(0);
      floats..add(s.points.first.x)..add(s.points.first.y);
      for (var i = 1; i < s.points.length; i++) {
        cmds.add(1);
        floats..add(s.points[i].x)..add(s.points[i].y);
      }
    }
    final w = _Writer();
    w.u16(g.codepoint & 0xFFFF);
    w.u32(floats.length);
    for (final f in floats) {
      w.f32(f);
    }
    w.u32(cmds.length);
    w.raw(cmds);
    if (g.priority != 0) w.u32(g.priority);
    return w.take();
  }

  static bool _startsWith(Uint8List data, List<int> prefix) {
    if (data.length < prefix.length) return false;
    for (var i = 0; i < prefix.length; i++) {
      if (data[i] != prefix[i]) return false;
    }
    return true;
  }

  static int _indexOf(Uint8List data, List<int> needle) {
    if (needle.isEmpty) return 0;
    outer:
    for (var i = 0; i <= data.length - needle.length; i++) {
      for (var j = 0; j < needle.length; j++) {
        if (data[i + j] != needle[j]) continue outer;
      }
      return i;
    }
    return -1;
  }
}

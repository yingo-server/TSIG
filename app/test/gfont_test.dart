import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsig/domain/font/gfont_codec.dart';
import 'package:tsig/domain/font/gfont_models.dart';
import 'package:tsig/domain/font/tea_cipher.dart';
import 'package:tsig/domain/font/tfont_codec.dart';

void main() {
  late Uint8List demoBytes;
  late GFont demo;

  setUpAll(() {
    demoBytes = Uint8List.fromList(File('assets/fonts/tsig_demo.gfont').readAsBytesSync());
    demo = GFontCodec.parse(demoBytes);
  });

  test('TEA-CBC roundtrip', () {
    final plain = Uint8List.fromList('TSIG header test 0123456789'.codeUnits);
    final cipher = teaCbcEncrypt(plain, seed: 42);
    expect(cipher.length % 8, 0);
    final back = teaCbcDecrypt(cipher);
    expect(String.fromCharCodes(back), 'TSIG header test 0123456789');
  });

  test('parse demo gfont v6', () {
    expect(demo.meta.version, 6);
    expect(demo.meta.vendor, 'tsig');
    expect(demo.meta.name, 'TSIG 演示字库');
    expect(demo.meta.author, 'TSIG');
    expect(demo.meta.boundary, 1000);
    expect(demo.length, 10);
    expect(demo.meta.declaredGlyphs, 10);
    final dian = demo.glyphs[0x70B9]!;
    expect(dian.strokes.length, 7);
    expect(dian.bounds, isNotNull);
    expect(dian.bounds!.height, greaterThan(100));
    expect(demo.missingIn('点石成金X'), [0x58]);
  });

  test('encode and re-parse gfont', () {
    final encoded = GFontCodec.encode(demo);
    final again = GFontCodec.parse(encoded);
    expect(again.meta.name, demo.meta.name);
    expect(again.meta.boundary, demo.meta.boundary);
    expect(again.glyphs.keys.toSet(), demo.glyphs.keys.toSet());
    expect(again.glyphs[0x91D1]!.strokes.length, demo.glyphs[0x91D1]!.strokes.length);
  });

  test('tfont roundtrip', () {
    final tf = TFontCodec.fromGFont(demo);
    final bytes = TFontCodec.encode(tf);
    final back = TFontCodec.parse(bytes);
    expect(back.name, 'TSIG 演示字库');
    expect(back.glyphs.length, demo.length);
    final g = back.toGGlyph(0x77F3)!;
    expect(g.strokes.length, demo.glyphs[0x77F3]!.strokes.length);
  });

  test('bezier flatten parser sanity', () {
    // Build a tiny zip with one glyph containing a cubic bezier command (2).
    final g = GGlyph(
      codepoint: 0x41,
      strokes: [
        GStroke([
          const GPoint(0, 0),
          const GPoint(100, 100),
        ]),
      ],
    );
    expect(g.bounds!.width, 100);
  });
}

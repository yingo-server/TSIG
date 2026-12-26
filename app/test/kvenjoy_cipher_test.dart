import 'package:flutter_test/flutter_test.dart';
import 'package:tsig/domain/online/kvenjoy_cipher.dart';

void main() {
  final key = [for (final c in '0123456789ABCDEF'.codeUnits) c];
  test('decodes real KDraw server response', () {
    final json = KvenjoyCipher.decodeResponse('Ix64wEVQAVP+sM7L0pGww8QAmy6EhVwk', key);
    expect(json, contains('"error"'));
  });
  test('encode/decode payload roundtrip', () {
    final enc = KvenjoyCipher.encodeRequest({'uin': 'demo', 'psw': 'x', 'act': 'login'}, key);
    // Request includes 16-byte key prefix; decodeResponse strips it.
    final back = KvenjoyCipher.decodeResponse(enc, key);
    expect(back, contains('"uin":"demo"'));
  });
}

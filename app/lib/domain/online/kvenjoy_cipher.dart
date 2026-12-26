/// Kvenjoy / KDraw HTTP request cipher (port of KDraw 1.9.2 `NetUtils.encode/decode`).
///
/// Wire format (request): Base64( 16 ASCII key bytes + TEA-CBC custom payload ).
/// Response: Base64( TEA-CBC custom payload ), decrypted with the same random key.
library;

import 'dart:convert';
import 'dart:math' as math;

class KvenjoyCipher {
  static const int _delta = 0x9E3779B9;
  static const int _mask = 0xFFFFFFFF;
  static const String _seedText = 'lindkkulovelliby';

  static int _u(int x) => x & _mask;
  static List<int> _pack(List<int> bytes) {
    final len = bytes.length;
    final copy = [...bytes, 0, 0, 0];
    final words = <int>[];
    for (var i = 0; i < len; i += 4) {
      words.add(_u(copy[i] << 24 | copy[i + 1] << 16 | copy[i + 2] << 8 | copy[i + 3]));
    }
    return words;
  }

  static List<int> _xteaKey(List<int> key) => [
        for (var i = 0; i < 16; i++) (key[i] ^ _seedText.codeUnitAt(i)) & 0xFF,
      ];

  static List<int> _teaEncryptBytes(List<int> block8, List<int> key) {
    final f = _pack(block8);
    final k = _pack(_xteaKey(key));
    var i6 = f[0];
    var i7 = f[1];
    var sum = 0;
    for (var i = 0; i < 16; i++) {
      sum = _u(sum + _delta);
      i6 = _u(i6 + ((((i7 << 4) + k[0]) ^ (i7 + sum) ^ ((i7 >>> 5) + k[1]))));
      i7 = _u(i7 + ((((i6 << 4) + k[2]) ^ (i6 + sum) ^ ((i6 >>> 5) + k[3]))));
    }
    return [
      (i6 >>> 24) & 0xFF, (i6 >>> 16) & 0xFF, (i6 >>> 8) & 0xFF, i6 & 0xFF,
      (i7 >>> 24) & 0xFF, (i7 >>> 16) & 0xFF, (i7 >>> 8) & 0xFF, i7 & 0xFF,
    ];
  }

  static List<int> _teaDecryptBytes(List<int> block8, List<int> key) {
    final f = _pack(block8);
    final k = _pack(_xteaKey(key));
    var i6 = f[0];
    var i7 = f[1];
    var sum = _u(_delta * 16);
    for (var i = 0; i < 16; i++) {
      i7 = _u(i7 - ((((i6 << 4) + k[2]) ^ (i6 + sum) ^ ((i6 >>> 5) + k[3]))));
      i6 = _u(i6 - ((((i7 << 4) + k[0]) ^ (i7 + sum) ^ ((i7 >>> 5) + k[1]))));
      sum = _u(sum - _delta);
    }
    return [
      (i6 >>> 24) & 0xFF, (i6 >>> 16) & 0xFF, (i6 >>> 8) & 0xFF, i6 & 0xFF,
      (i7 >>> 24) & 0xFF, (i7 >>> 16) & 0xFF, (i7 >>> 8) & 0xFF, i7 & 0xFF,
    ];
  }

  static List<int> _xor8(List<int> a, List<int> b) => [for (var i = 0; i < 8; i++) a[i] ^ b[i]];

  static List<int> _slice8(List<int> data, int start) {
    if (start >= data.length) return List<int>.filled(8, 0);
    final end = math.min(start + 8, data.length);
    return [...data.sublist(start, end), ...List<int>.filled(8 - (end - start), 0)];
  }

  static void _appendBlock(List<int> out, List<int> block, List<int> iv, int offset) {
    final enc = _teaEncryptBytes(block, _lastKey!);
    if (out.length < offset + 8) {
      out.addAll(List.filled(offset + 8 - out.length, 0));
    }
    for (var i = 0; i < 8; i++) {
      out[offset + i] = enc[i] ^ iv[i];
    }
  }

  static List<int>? _lastKey;

  /// Encrypts UTF-8 JSON bytes (custom KDraw stream cipher).
  static List<int> _encryptPayload(List<int> data, List<int> key) {
    _lastKey = key;
    final len = data.length;
    final block = List<int>.filled(8, 0);
    var pad = (len + 10) % 8;
    if (pad != 0) pad = 8 - pad;
    block[0] = pad | 32;
    var i6 = 1;
    while (pad > 0) {
      block[i6] = 50 + _rng.nextInt(78);
      i6++;
      pad--;
    }
    var iv = List<int>.filled(8, 0);
    var prev = List<int>.filled(8, 0);
    final out = <int>[];
    var i10 = 0;
    var i9 = 1;

    void processBlock() {
      for (var i = 0; i < 8; i++) {
        block[i] = block[i] ^ prev[i];
      }
      _appendBlock(out, block, iv, i10);
      // Java sets feedback iArr4 = block (XORed plaintext), then prev = out[i10..].
      iv = List<int>.of(block);
      prev = List<int>.of(out.sublist(i10, i10 + 8));
      i10 += 8;
    }

    while (i9 <= 2) {
      if (i6 < 8) {
        block[i6] = 50 + _rng.nextInt(78);
        i9++;
        i6++;
      }
      if (i6 == 8) {
        processBlock();
        i6 = 0;
      }
    }
    var idx = 0;
    var rem = len;
    while (rem > 0) {
      if (i6 < 8) {
        block[i6] = data[idx++];
        rem--;
        i6++;
      }
      if (i6 == 8) {
        processBlock();
        i6 = 0;
      }
    }
    var p = 1;
    while (p <= 7) {
      if (i6 < 8) {
        block[i6] = 0;
        p++;
        i6++;
      }
      if (i6 == 8) {
        processBlock();
        i6 = 0;
      }
    }
    return out;
  }

  static final math.Random _rng = math.Random();

  /// Decrypts a KDraw response body (without key prefix).
  static List<int> _decryptPayload(List<int> data, List<int> key) {
    _lastKey = key;
    final len = data.length;
    var arr4 = _teaDecryptBytes(data.length >= 8 ? data.sublist(0, 8) : [...data, ...List.filled(8 - data.length, 0)], key);
    final firstPadByte = arr4[0] & 7;
    var i11 = firstPadByte + 1;
    final i7 = 2;
    final i8 = 7;
    var i9 = (((len - 1) - firstPadByte) - i7) - i8;
    var arr3 = List<int>.filled(8, 0);
    var arr5 = List<int>.of(data);
    var i12 = 1;
    var i13 = 8;
    final out = <int>[];
    while (i12 <= i7) {
      if (i11 < 8) {
        i11++;
        i12++;
      } else if (i11 == 8) {
        final copy = List<int>.of(arr5);
        final next = (i13 + 8 <= data.length) ? data.sublist(i13, i13 + 8) : List<int>.filled(8, 0);
        arr4 = _teaDecryptBytes(_xor8(arr4, _slice8(data, i13)), key);
        i13 += 8;
        arr5 = next;
        arr3 = copy;
        i11 = 0;
      }
    }
    while (i9 > 0) {
      if (i11 < 8) {
        out.add(arr4[i11] ^ arr3[i11]);
        i11++;
        i9--;
      } else if (i11 == 8) {
        final copy = List<int>.of(arr5);
        final next = (i13 + 8 <= data.length) ? data.sublist(i13, i13 + 8) : List<int>.filled(8, 0);
        arr4 = _teaDecryptBytes(_xor8(arr4, _slice8(data, i13)), key);
        i13 += 8;
        arr3 = copy;
        arr5 = next;
        i11 = 0;
      }
    }
    var i6 = 1;
    while (i6 <= i8) {
      if (i11 < 8) {
        i11++;
        i6++;
      } else if (i11 == 8) {
        final next = (i13 + 8 <= data.length) ? data.sublist(i13, i13 + 8) : List<int>.filled(8, 0);
        arr4 = _teaDecryptBytes(_xor8(arr4, _slice8(data, i13)), key);
        i13 += 8;
        arr5 = next;
        i11 = 0;
      }
    }
    return out;
  }

  static List<int> randomKey() => [for (var i = 0; i < 16; i++) 33 + _rng.nextInt(94)];

  /// Encodes a JSON request body exactly like KDraw `NetUtils.encode`.
  static String encodeRequest(Map<String, dynamic> body, List<int> key) {
    final jsonBytes = utf8.encode(jsonEncode(body));
    final encrypted = _encryptPayload(jsonBytes, key);
    final prefix = <int>[];
    for (var i = 8; i < 16; i++) {
      prefix.addAll(utf8.encode(String.fromCharCode(key[i])));
    }
    for (var i = 0; i < 8; i++) {
      prefix.addAll(utf8.encode(String.fromCharCode(key[i])));
    }
    return base64Encode([...prefix, ...encrypted]);
  }

  /// Decodes a KDraw response body: tries without/with 16-byte prefix (defensive).
  static String decodeResponse(String body, List<int> key) {
    final raw = base64Decode(body.trim());
    for (final candidate in [raw, if (raw.length > 16) raw.sublist(16)]) {
      try {
        final plain = _decryptPayload(candidate, key);
        if (plain.isEmpty) continue;
        final text = utf8.decode(plain, allowMalformed: true);
        if (text.trimLeft().startsWith('{')) return text;
      } catch (_) {}
    }
    throw const FormatException('Kvenjoy response decode failed');
  }
}

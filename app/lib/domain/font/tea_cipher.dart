import 'dart:typed_data';

/// Kvenjoy TEA-CBC header cipher (16-round TEA, big-endian, CBC + salt padding).
///
/// Verified against `yingyinbuzz/kvenjoy_utils` and `jiangmuran/CNCDraw`; the
/// 16-byte key below is the one both projects use and it decrypts all KDraw
/// sample fonts we tested.
const List<int> kKvenjoyTeaKey = [1, 9, 8, 9, 0, 8, 2, 6, 1, 9, 9, 2, 0, 8, 2, 8];
const int _delta = 0x9E3779B9;
const int _mask = 0xFFFFFFFF;

int _u32(int v) => v & _mask;

Uint8List _teaEncryptBlock(Uint8List block, List<int> key) {
  final bd = ByteData.sublistView(block);
  var x0 = bd.getUint32(0, Endian.big);
  var x1 = bd.getUint32(4, Endian.big);
  final kb = Uint8List.fromList(key);
  final kd = ByteData.sublistView(kb);
  final k0 = kd.getUint32(0, Endian.big);
  final k1 = kd.getUint32(4, Endian.big);
  final k2 = kd.getUint32(8, Endian.big);
  final k3 = kd.getUint32(12, Endian.big);
  var s = 0;
  for (var i = 0; i < 16; i++) {
    s = _u32(s + _delta);
    x0 = _u32(x0 + _u32((_u32(x1 << 4) + k0) ^ _u32(x1 + s) ^ (_u32(x1 >> 5) + k1)));
    x1 = _u32(x1 + _u32((_u32(x0 << 4) + k2) ^ _u32(x0 + s) ^ (_u32(x0 >> 5) + k3)));
  }
  final out = Uint8List(8);
  final od = ByteData.sublistView(out);
  od.setUint32(0, x0, Endian.big);
  od.setUint32(4, x1, Endian.big);
  return out;
}

Uint8List _teaDecryptBlock(Uint8List block, List<int> key) {
  final bd = ByteData.sublistView(block);
  var x0 = bd.getUint32(0, Endian.big);
  var x1 = bd.getUint32(4, Endian.big);
  final kb = Uint8List.fromList(key);
  final kd = ByteData.sublistView(kb);
  final k0 = kd.getUint32(0, Endian.big);
  final k1 = kd.getUint32(4, Endian.big);
  final k2 = kd.getUint32(8, Endian.big);
  final k3 = kd.getUint32(12, Endian.big);
  var s = _u32(_delta * 16);
  for (var i = 0; i < 16; i++) {
    x1 = _u32(x1 - _u32((_u32(x0 << 4) + k2) ^ _u32(x0 + s) ^ (_u32(x0 >> 5) + k3)));
    x0 = _u32(x0 - _u32((_u32(x1 << 4) + k0) ^ _u32(x1 + s) ^ (_u32(x1 >> 5) + k1)));
    s = _u32(s - _delta);
  }
  final out = Uint8List(8);
  final od = ByteData.sublistView(out);
  od.setUint32(0, x0, Endian.big);
  od.setUint32(4, x1, Endian.big);
  return out;
}

Uint8List _xor(Uint8List a, Uint8List b) {
  final out = Uint8List(a.length);
  for (var i = 0; i < a.length; i++) {
    out[i] = a[i] ^ b[i];
  }
  return out;
}

/// Decrypt a v5+ header block and strip Kvenjoy's salt padding.
Uint8List teaCbcDecrypt(Uint8List cipher, {List<int> key = kKvenjoyTeaKey}) {
  if (cipher.length % 8 != 0) {
    throw const FormatException('gfont header cipher is not a multiple of 8 bytes');
  }
  var lpb = Uint8List(8);
  var lcb = Uint8List(8);
  final plain = <int>[];
  for (var i = 0; i < cipher.length; i += 8) {
    final cb = Uint8List.sublistView(cipher, i, i + 8);
    final ccb = _xor(cb, lpb);
    lpb = _teaDecryptBlock(ccb, key);
    plain.addAll(_xor(lpb, lcb));
    lcb = cb;
  }
  if (plain.isEmpty) return Uint8List(0);
  final padding = plain[0] & 0x07;
  final plainSize = cipher.length - 10 - padding;
  final start = 3 + padding;
  if (plainSize < 0 || start > plain.length) return Uint8List(0);
  final end = (start + plainSize).clamp(start, plain.length).toInt();
  return Uint8List.fromList(plain.sublist(start, end));
}

/// Encrypt a header block the way Kvenjoy does (salt + zero padding).
Uint8List teaCbcEncrypt(Uint8List plain, {List<int> key = kKvenjoyTeaKey, int seed = 1}) {
  final padding = (8 - ((plain.length + 10) % 8)) % 8;
  final buf = <int>[0x20 | padding];
  var state = seed & 0x7fffffff;
  for (var i = 0; i < padding + 2; i++) {
    state = (state * 1103515245 + 12345) & 0x7fffffff;
    buf.add(50 + (state % 78));
  }
  buf.addAll(plain);
  final target = plain.length + 10 + padding;
  while (buf.length < target) {
    buf.add(0);
  }
  var lpb = Uint8List(8);
  var lcb = Uint8List(8);
  final out = Uint8List(buf.length);
  for (var i = 0; i < buf.length; i += 8) {
    final pb = Uint8List.fromList(buf.sublist(i, i + 8));
    final cpb = _xor(pb, lcb);
    lcb = _xor(_teaEncryptBlock(cpb, key), lpb);
    out.setRange(i, i + 8, lcb);
    lpb = cpb;
  }
  return out;
}

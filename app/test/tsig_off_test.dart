import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsig/domain/protocol/tsig_off.dart';

void main() {
  test('frame roundtrip and header layout', () {
    final payload = Uint8List.fromList(utf8.encode('G1 X50 Y30 F1500'));
    final bytes = TsigOffCodec.encode(
      type: TsigOffType.rawLine,
      seq: 0x1234,
      payload: payload,
      flags: TsigOffFlags.ackReq,
    );
    expect(bytes.length, 16 + payload.length);
    expect(bytes[0], 0x54);
    expect(bytes[1], 0x53);
    expect(bytes[2], 0x01);
    expect(bytes[3], TsigOffType.rawLine);
    expect(bytes[4], 0x00);
    expect(bytes[5], 0x01);
    expect(bytes[6], 0x12);
    expect(bytes[7], 0x34);
    expect(bytes[8], 0);
    expect(bytes[9], 0);
    expect(bytes[10], 0);
    expect(bytes[11], payload.length);
    final f = TsigOffCodec.decode(bytes);
    expect(f.type, TsigOffType.rawLine);
    expect(f.typeName, 'RAW_LINE');
    expect(f.seq, 0x1234);
    expect(f.ackRequested, isTrue);
    expect(f.more, isFalse);
    expect(f.payload, payload);
    expect(f.crc, TsigOffCrc32.compute([...bytes.sublist(3, 12), ...payload]));
  });

  test('CRC corruption is rejected with code 0x01', () {
    final bytes = TsigOffCodec.encode(type: TsigOffType.ping, seq: 1, payload: [1, 2, 3]);
    bytes[18] ^= 0xFF;
    expect(
      () => TsigOffCodec.decode(bytes),
      throwsA(isA<TsigOffException>().having((e) => e.code, 'code', TsigOffNack.crcError)),
    );
    bytes[18] ^= 0xFF;
    bytes[12] ^= 0x01;
    expect(
      () => TsigOffCodec.decode(bytes),
      throwsA(isA<TsigOffException>().having((e) => e.code, 'code', TsigOffNack.crcError)),
    );
  });

  test('length limits and malformed frames', () {
    expect(() => TsigOffCodec.encode(type: 1, seq: 0, payload: List.filled(1401, 1)), throwsA(isA<TsigOffException>()));
    expect(() => TsigOffCodec.encode(type: 1, seq: 0, payload: List.filled(4097, 1), maxPayload: 5000), throwsA(isA<TsigOffException>()));
    expect(() => TsigOffCodec.decode(Uint8List(15)), throwsA(isA<TsigOffException>()));
    final truncated = TsigOffCodec.encode(type: 1, seq: 0, payload: [1, 2, 3]);
    expect(() => TsigOffCodec.decode(Uint8List.sublistView(truncated, 0, 17)), throwsA(isA<TsigOffException>()));
    final badMagic = TsigOffCodec.encode(type: 1, seq: 0);
    badMagic[1] = 0x00;
    expect(() => TsigOffCodec.decode(badMagic), throwsA(isA<TsigOffException>()));
    final badVer = TsigOffCodec.encode(type: 1, seq: 0);
    badVer[2] = 0x02;
    expect(() => TsigOffCodec.decode(badVer), throwsA(isA<TsigOffException>()));
  });

  test('stream decoder handles split, coalesced and corrupted frames', () {
    final a = TsigOffCodec.encode(type: TsigOffType.ping, seq: 1, payload: [1, 2]);
    final b = TsigOffCodec.encode(type: TsigOffType.pong, seq: 2, payload: [3, 4, 5, 6]);
    final bad = TsigOffCodec.encode(type: TsigOffType.statusReq, seq: 3);
    bad[15] ^= 0x55;
    final merged = Uint8List.fromList([...a, ...bad, ...b]);
    final d = TsigOffStreamDecoder();
    final first = d.add(merged.sublist(0, 5));
    expect(first, isEmpty);
    final rest = d.add(merged.sublist(5));
    expect(rest.map((f) => f.type).toList(), [TsigOffType.ping, TsigOffType.pong]);
    expect(d.droppedFrames, 1);
    expect(d.lastError?.code, TsigOffNack.crcError);
    // 垃圾字节后重新同步到魔数。
    final out = d.add([9, 9, 9, ...b]);
    expect(out.single.type, TsigOffType.pong);
  });

  test('JOB_CHUNK payload roundtrip', () {
    final data = Uint8List.fromList(List.generate(32, (i) => i));
    final c = TsigOffJobChunk(
      chunkIndex: 7,
      offset: 0x01020304,
      uncompressedLength: 1024,
      compression: 0,
      crc32Uncompressed: 0xDEADBEEF,
      data: data,
    );
    final p = c.encodePayload();
    expect(p.length, 19 + 32);
    final d = TsigOffJobChunk.decodePayload(p);
    expect(d.chunkIndex, 7);
    expect(d.offset, 0x01020304);
    expect(d.uncompressedLength, 1024);
    expect(d.compression, 0);
    expect(d.crc32Uncompressed, 0xDEADBEEF);
    expect(d.data, data);
    expect(() => TsigOffJobChunk.decodePayload(Uint8List(10)), throwsA(isA<TsigOffException>()));
  });

  test('STATUS payload 32 bytes roundtrip', () {
    const st = TsigOffStatus(
      state: 3,
      flags: 0x05,
      posXUm: -1234567,
      posYUm: 7654321,
      posZUm: 250,
      progressPermille: 550,
      queueDepth: 12,
      lastError: 0,
      jobId: 0x01020304,
      fwStatus: 0x11223344,
      crc: 0xAABBCCDD,
    );
    final p = st.encodePayload();
    expect(p.length, TsigOffStatus.payloadBytes);
    expect(p.length, 32);
    final d = TsigOffStatus.decodePayload(p);
    expect(d.state, 3);
    expect(d.flags, 0x05);
    expect(d.posXUm, -1234567);
    expect(d.posYUm, 7654321);
    expect(d.posZUm, 250);
    expect(d.progressPermille, 550);
    expect(d.queueDepth, 12);
    expect(d.lastError, 0);
    expect(d.jobId, 0x01020304);
    expect(d.fwStatus, 0x11223344);
    expect(d.crc, 0xAABBCCDD);
    expect(() => TsigOffStatus.decodePayload(Uint8List(31)), throwsA(isA<TsigOffException>()));
  });

  test('ACK and NACK payload roundtrip', () {
    final ack = TsigOffAck(peerSeq: 0xBEEF).encodePayload();
    expect(TsigOffAck.decodePayload(ack).peerSeq, 0xBEEF);
    expect(TsigOffAck.decodePayload(ack).code, 0);
    final nack = const TsigOffAck(peerSeq: 0x0102, code: TsigOffNack.busy, retryAfterMs: 500).encodePayload();
    final d = TsigOffAck.decodePayload(nack);
    expect(d.peerSeq, 0x0102);
    expect(d.code, TsigOffNack.busy);
    expect(d.retryAfterMs, 500);
  });

  test('HELLO payload is valid TSIG-OFF/1 JSON', () {
    final hello = TsigOffCodec.helloPayload(firmwareFamily: 'grbl', firmwareVersion: '1.1h', offline: true);
    final j = jsonDecode(utf8.decode(hello)) as Map<String, dynamic>;
    expect(j['proto'], 'TSIG-OFF/1');
    expect(j['impl'], 'tsig-flutter');
    expect(j['maxFrame'], 1400);
    expect((j['firmware'] as Map)['family'], 'grbl');
    expect((j['types'] as List).length, 21);
    final frame = TsigOffCodec.encode(type: TsigOffType.hello, seq: 0, payload: hello);
    expect(TsigOffCodec.decode(frame).type, TsigOffType.hello);
  });
}

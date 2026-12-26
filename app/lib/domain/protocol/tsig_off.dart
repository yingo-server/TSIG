/// L2 领域 · TSIG-OFF/1 二进制帧协议（可选扩展，默认不启用）。
///
/// 帧结构（16 字节头 + 载荷，整数默认大端）：
/// ```
/// 0..1   Magic "TS"       2  Version 0x01      3  Type
/// 4..5   Flags            6..7 Seq (u16)       8..11 Payload Length (u32)
/// 12..15 CRC32 (IEEE) over Type..Payload      16.. Payload
/// ```
/// 可信度：C 级（TSIG 设计）。必须在 HELLO 协商成功后才可使用；否则回退文本行协议。
library;

import 'dart:convert';
import 'dart:typed_data';

abstract final class TsigOff {
  static const int magic0 = 0x54; // 'T'
  static const int magic1 = 0x53; // 'S'
  static const int version = 0x01;
  static const int headerBytes = 16;
  static const int defaultMaxPayload = 1400;
  static const int absoluteMaxPayload = 4096;
  static const int defaultWindow = 4;
  static const int defaultChunkBytes = 1024;
}

abstract final class TsigOffType {
  static const int hello = 0x01;
  static const int helloAck = 0x02;
  static const int ping = 0x03;
  static const int pong = 0x04;
  static const int statusReq = 0x05;
  static const int status = 0x06;
  static const int jobBegin = 0x07;
  static const int jobChunk = 0x08;
  static const int jobEnd = 0x09;
  static const int jobStart = 0x0A;
  static const int jobPause = 0x0B;
  static const int jobResume = 0x0C;
  static const int jobAbort = 0x0D;
  static const int ack = 0x0E;
  static const int nack = 0x0F;
  static const int jobProgress = 0x10;
  static const int jobDone = 0x11;
  static const int listReq = 0x12;
  static const int delete = 0x13;
  static const int rawLine = 0x14;
  static const int notice = 0x15;

  static const Map<int, String> names = {
    hello: 'HELLO',
    helloAck: 'HELLO_ACK',
    ping: 'PING',
    pong: 'PONG',
    statusReq: 'STATUS_REQ',
    status: 'STATUS',
    jobBegin: 'JOB_BEGIN',
    jobChunk: 'JOB_CHUNK',
    jobEnd: 'JOB_END',
    jobStart: 'JOB_START',
    jobPause: 'JOB_PAUSE',
    jobResume: 'JOB_RESUME',
    jobAbort: 'JOB_ABORT',
    ack: 'ACK',
    nack: 'NACK',
    jobProgress: 'JOB_PROGRESS',
    jobDone: 'JOB_DONE',
    listReq: 'LIST_REQ',
    delete: 'DELETE',
    rawLine: 'RAW_LINE',
    notice: 'NOTICE',
  };

  static String nameOf(int type) => names[type] ?? 'UNKNOWN(0x${type.toRadixString(16).padLeft(2, '0')})';
}

abstract final class TsigOffFlags {
  static const int ackReq = 0x01;
  static const int more = 0x02;
  static const int nack = 0x04;
  static const int reservedMask = ~0x07;
}

abstract final class TsigOffNack {
  static const int crcError = 0x01;
  static const int sequenceError = 0x02;
  static const int noSpace = 0x03;
  static const int unsupportedCompression = 0x04;
  static const int unsupportedType = 0x05;
  static const int checksumMismatch = 0x06;
  static const int busy = 0x07;
  static const int unauthenticated = 0x08;

  static const Map<int, String> messages = {
    crcError: 'CRC 错误',
    sequenceError: '序号错误',
    noSpace: '设备空间不足',
    unsupportedCompression: '不支持的压缩方式',
    unsupportedType: '不支持的类型',
    checksumMismatch: '总校验不匹配',
    busy: '设备忙',
    unauthenticated: '未认证',
  };
}

class TsigOffException implements Exception {
  final String message;
  final int? code;
  const TsigOffException(this.message, {this.code});
  @override
  String toString() => code == null ? 'TsigOffException: $message' : 'TsigOffException[$code]: $message';
}

/// 已解码帧。保留原始序号、标志与载荷；[crc] 为帧头中的校验值。
class TsigOffFrame {
  final int type;
  final int flags;
  final int seq;
  final int crc;
  final Uint8List payload;

  const TsigOffFrame({
    required this.type,
    required this.flags,
    required this.seq,
    required this.crc,
    required this.payload,
  });

  bool get ackRequested => flags & TsigOffFlags.ackReq != 0;
  bool get more => flags & TsigOffFlags.more != 0;
  bool get isNack => flags & TsigOffFlags.nack != 0;
  String get typeName => TsigOffType.nameOf(type);

  @override
  String toString() => 'TsigOffFrame($typeName seq=$seq flags=$flags bytes=${payload.length})';
}

class TsigOffJobChunk {
  final int chunkIndex;
  final int offset;
  final int uncompressedLength;
  final int compression; // 0 = none, 1 = zlib
  final int crc32Uncompressed;
  final Uint8List data;

  const TsigOffJobChunk({
    required this.chunkIndex,
    required this.offset,
    required this.uncompressedLength,
    required this.compression,
    required this.crc32Uncompressed,
    required this.data,
  });

  Uint8List encodePayload() {
    final b = BytesBuilder();
    _u16(b, chunkIndex);
    _u32(b, offset);
    _u32(b, uncompressedLength);
    _u32(b, data.length);
    b.addByte(compression & 0xFF);
    _u32(b, crc32Uncompressed);
    b.add(data);
    return b.toBytes();
  }

  static TsigOffJobChunk decodePayload(Uint8List payload) {
    if (payload.length < 19) {
      throw const TsigOffException('JOB_CHUNK 载荷不足 19 字节');
    }
    final d = ByteData.sublistView(payload);
    final index = d.getUint16(0);
    final offset = d.getUint32(2);
    final uncompressed = d.getUint32(6);
    final len = d.getUint32(10);
    final compression = payload[14];
    final crc = d.getUint32(15);
    if (19 + len > payload.length) {
      throw const TsigOffException('JOB_CHUNK 数据长度超出载荷');
    }
    return TsigOffJobChunk(
      chunkIndex: index,
      offset: offset,
      uncompressedLength: uncompressed,
      compression: compression,
      crc32Uncompressed: crc,
      data: Uint8List.sublistView(payload, 19, 19 + len),
    );
  }
}

/// STATUS 固定载荷：实现上字段合计 32 字节（文档 §8.4 写 40 字节，含 8 字节保留）。
class TsigOffStatus {
  final int state;
  final int flags;
  final int posXUm;
  final int posYUm;
  final int posZUm;
  final int progressPermille;
  final int queueDepth;
  final int lastError;
  final int jobId;
  final int fwStatus;
  final int crc;

  const TsigOffStatus({
    required this.state,
    required this.flags,
    required this.posXUm,
    required this.posYUm,
    required this.posZUm,
    required this.progressPermille,
    required this.queueDepth,
    required this.lastError,
    required this.jobId,
    required this.fwStatus,
    required this.crc,
  });

  static const int payloadBytes = 32;

  Uint8List encodePayload() {
    final bytes = Uint8List(payloadBytes);
    final d = ByteData.sublistView(bytes);
    bytes[0] = state & 0xFF;
    bytes[1] = flags & 0xFF;
    d.setInt32(2, posXUm);
    d.setInt32(6, posYUm);
    d.setInt32(10, posZUm);
    d.setUint16(14, progressPermille.clamp(0, 1000));
    d.setUint16(16, queueDepth.clamp(0, 65535));
    d.setUint16(18, lastError.clamp(0, 65535));
    d.setUint32(20, jobId);
    d.setUint32(24, fwStatus);
    d.setUint32(28, crc);
    return bytes;
  }

  static TsigOffStatus decodePayload(Uint8List payload) {
    if (payload.length < payloadBytes) {
      throw const TsigOffException('STATUS 载荷不足 32 字节');
    }
    final d = ByteData.sublistView(payload);
    return TsigOffStatus(
      state: payload[0],
      flags: payload[1],
      posXUm: d.getInt32(2),
      posYUm: d.getInt32(6),
      posZUm: d.getInt32(10),
      progressPermille: d.getUint16(14),
      queueDepth: d.getUint16(16),
      lastError: d.getUint16(18),
      jobId: d.getUint32(20),
      fwStatus: d.getUint32(24),
      crc: d.getUint32(28),
    );
  }
}

/// ACK / NACK 载荷：u16 对端 Seq + u8 状态码（+ 可选重试建议）。
class TsigOffAck {
  final int peerSeq;
  final int code;
  final int? retryAfterMs;

  const TsigOffAck({required this.peerSeq, this.code = 0, this.retryAfterMs});

  Uint8List encodePayload() {
    final b = BytesBuilder();
    _u16(b, peerSeq);
    b.addByte(code & 0xFF);
    if (retryAfterMs != null) _u32(b, retryAfterMs!);
    return b.toBytes();
  }

  static TsigOffAck decodePayload(Uint8List payload) {
    if (payload.length < 3) throw const TsigOffException('ACK/NACK 载荷不足 3 字节');
    final d = ByteData.sublistView(payload);
    final retry = payload.length >= 7 ? d.getUint32(3) : null;
    return TsigOffAck(peerSeq: d.getUint16(0), code: payload[2], retryAfterMs: retry);
  }
}

abstract final class TsigOffCrc32 {
  static int compute(List<int> data) {
    var crc = 0xFFFFFFFF;
    for (final b in data) {
      crc ^= b & 0xFF;
      for (var i = 0; i < 8; i++) {
        crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
      }
    }
    return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
  }
}

abstract final class TsigOffCodec {
  /// 编码一帧。`payload` 长度必须 ≤ [maxPayload]（默认 1400，硬上限 4096）。
  static Uint8List encode({
    required int type,
    required int seq,
    List<int> payload = const [],
    int flags = 0,
    int maxPayload = TsigOff.defaultMaxPayload,
  }) {
    if (payload.length > maxPayload || payload.length > TsigOff.absoluteMaxPayload) {
      throw TsigOffException('载荷过长：${payload.length} > $maxPayload');
    }
    final len = payload.length;
    final body = Uint8List(9 + len);
    body[0] = type & 0xFF;
    body[1] = (flags >> 8) & 0xFF;
    body[2] = flags & 0xFF;
    body[3] = (seq >> 8) & 0xFF;
    body[4] = seq & 0xFF;
    body[5] = (len >> 24) & 0xFF;
    body[6] = (len >> 16) & 0xFF;
    body[7] = (len >> 8) & 0xFF;
    body[8] = len & 0xFF;
    body.setRange(9, 9 + len, payload);
    final crc = TsigOffCrc32.compute(body);
    final out = Uint8List(TsigOff.headerBytes + len);
    out[0] = TsigOff.magic0;
    out[1] = TsigOff.magic1;
    out[2] = TsigOff.version;
    out[3] = body[0];
    out[4] = body[1];
    out[5] = body[2];
    out[6] = body[3];
    out[7] = body[4];
    out[8] = body[5];
    out[9] = body[6];
    out[10] = body[7];
    out[11] = body[8];
    out[12] = (crc >> 24) & 0xFF;
    out[13] = (crc >> 16) & 0xFF;
    out[14] = (crc >> 8) & 0xFF;
    out[15] = crc & 0xFF;
    out.setRange(16, 16 + len, payload);
    return out;
  }

  /// 解码完整帧；长度、魔数、版本、载荷上限与 CRC 均校验。
  static TsigOffFrame decode(Uint8List bytes) {
    if (bytes.length < TsigOff.headerBytes) {
      throw const TsigOffException('帧不足 16 字节头部');
    }
    if (bytes[0] != TsigOff.magic0 || bytes[1] != TsigOff.magic1) {
      throw const TsigOffException('魔数不是 "TS"');
    }
    if (bytes[2] != TsigOff.version) {
      throw TsigOffException('不支持的版本：${bytes[2]}');
    }
    final type = bytes[3];
    final flags = (bytes[4] << 8) | bytes[5];
    final seq = (bytes[6] << 8) | bytes[7];
    final len = (bytes[8] << 24) | (bytes[9] << 16) | (bytes[10] << 8) | bytes[11];
    if (len > TsigOff.absoluteMaxPayload) {
      throw TsigOffException('载荷长度超限：$len');
    }
    if (bytes.length < TsigOff.headerBytes + len) {
      throw TsigOffException('帧不完整：需要 ${TsigOff.headerBytes + len}，实际 ${bytes.length}');
    }
    final storedCrc = (bytes[12] << 24) | (bytes[13] << 16) | (bytes[14] << 8) | bytes[15];
    final body = Uint8List(9 + len);
    body.setRange(0, 9, bytes, 3);
    body.setRange(9, 9 + len, bytes, 16);
    final actualCrc = TsigOffCrc32.compute(body);
    if (storedCrc != actualCrc) {
      throw TsigOffException(
        'CRC32 不匹配：帧内 0x${storedCrc.toRadixString(16)}，计算 0x${actualCrc.toRadixString(16)}',
        code: TsigOffNack.crcError,
      );
    }
    return TsigOffFrame(
      type: type,
      flags: flags,
      seq: seq,
      crc: storedCrc,
      payload: Uint8List.sublistView(bytes, TsigOff.headerBytes, TsigOff.headerBytes + len),
    );
  }

  /// HELLO 载荷（JSON UTF-8）。
  static Uint8List helloPayload({
    required String firmwareFamily,
    String firmwareVersion = '',
    int maxFrame = TsigOff.defaultMaxPayload,
    bool offline = false,
  }) {
    final obj = <String, Object?>{
      'proto': 'TSIG-OFF/1',
      'impl': 'tsig-flutter',
      'implVersion': '0.1.0',
      'maxFrame': maxFrame,
      'types': TsigOffType.names.keys.toList()..sort(),
      'firmware': {'family': firmwareFamily, 'version': firmwareVersion},
      if (offline) 'offline': {'push': true},
      'features': {'crc32': true, 'zlib': true, 'push': true},
    };
    return Uint8List.fromList(utf8.encode(jsonEncode(obj)));
  }
}

/// 流式拆帧器：从字节流累积，返回完整帧；错误帧记录在 [lastError] 并丢弃。
class TsigOffStreamDecoder {
  final List<int> _buffer = [];
  TsigOffException? lastError;
  int droppedFrames = 0;

  /// 喂入新字节，返回本次可解出的帧列表。超过 64 KB 未成帧时清空缓冲防止无界增长。
  List<TsigOffFrame> add(List<int> chunk) {
    _buffer.addAll(chunk);
    final frames = <TsigOffFrame>[];
    while (true) {
      if (_buffer.length < TsigOff.headerBytes) break;
      if (_buffer[0] != TsigOff.magic0 || _buffer[1] != TsigOff.magic1) {
        // 重新寻找魔数。
        final next = _findMagic();
        if (next < 0) {
          _buffer.clear();
          break;
        }
        _buffer.removeRange(0, next);
        continue;
      }
      final len = (_buffer[8] << 24) | (_buffer[9] << 16) | (_buffer[10] << 8) | _buffer[11];
      if (len < 0 || len > TsigOff.absoluteMaxPayload) {
        lastError = TsigOffException('载荷长度非法：$len');
        droppedFrames++;
        _buffer.removeRange(0, 1);
        continue;
      }
      final total = TsigOff.headerBytes + len;
      if (_buffer.length < total) break;
      final raw = Uint8List.fromList(_buffer.sublist(0, total));
      _buffer.removeRange(0, total);
      try {
        frames.add(TsigOffCodec.decode(raw));
      } on TsigOffException catch (e) {
        lastError = e;
        droppedFrames++;
      }
    }
    if (_buffer.length > 65536) _buffer.clear();
    return frames;
  }

  int _findMagic() {
    for (var i = 1; i + 1 < _buffer.length; i++) {
      if (_buffer[i] == TsigOff.magic0 && _buffer[i + 1] == TsigOff.magic1) return i;
    }
    return -1;
  }

  void reset() {
    _buffer.clear();
    lastError = null;
    droppedFrames = 0;
  }
}

void _u16(BytesBuilder b, int v) {
  final x = v & 0xFFFF;
  b.add([(x >> 8) & 0xFF, x & 0xFF]);
}

void _u32(BytesBuilder b, int v) {
  final x = v & 0xFFFFFFFF;
  b.add([(x >> 24) & 0xFF, (x >> 16) & 0xFF, (x >> 8) & 0xFF, x & 0xFF]);
}

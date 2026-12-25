/// L0 内核级 · 契约（TSIG 分层架构）。
///
/// 内核只定义“各层认识世界的方式”：键值存储、二进制存储、传输抽象与
/// 模块生命周期。它不 import 任何上层实现；上层只能向下依赖这里。
library;

import 'dart:async';
import 'dart:typed_data';

/// 键值存储契约（base 层实现：本机偏好 / Safari / 内存）。
abstract class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
  Future<Set<String>> keys();
}

/// 二进制存储契约（base 层实现：应用文档目录 / 内存）。
abstract class BlobStore {
  Future<Uint8List?> read(String name);
  Future<void> write(String name, Uint8List bytes);
  Future<void> delete(String name);
  Future<List<String>> list();
}

/// 传输种类（domain 的 MachineProfile 与 base 的实现共用）。
enum TransportKind { mock, tcp, websocket, serial }

extension TransportKindX on TransportKind {
  String get title => switch (this) {
        TransportKind.mock => 'Mock 模拟器',
        TransportKind.tcp => 'TCP（Wi-Fi 模块）',
        TransportKind.websocket => 'WebSocket（桥接）',
        TransportKind.serial => '串口 / USB',
      };
}

/// 传输配置：只含连接所需的最小原语，不携带固件领域枚举。
class TransportConfig {
  final TransportKind kind;
  final String host;
  final int port;
  final String wsPath;
  final String serialPort;
  final int baud;
  final String firmwareId;

  const TransportConfig({
    required this.kind,
    this.host = '192.168.4.1',
    this.port = 8080,
    this.wsPath = '/ws',
    this.serialPort = '',
    this.baud = 115200,
    this.firmwareId = 'grbl',
  });
}

/// 字节流传输抽象。实现必须单订阅 [bytes]，[close] 幂等。
abstract class Transport {
  String get label;
  bool get isOpen;
  Stream<Uint8List> get bytes;

  Future<void> open(TransportConfig config);
  Future<void> write(Uint8List data);
  Future<void> close();
}

class TransportException implements Exception {
  final String message;
  const TransportException(this.message);
  @override
  String toString() => message;
}

typedef TransportFactory = Transport Function(TransportKind kind);

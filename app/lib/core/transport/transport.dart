import 'dart:async';
import 'dart:typed_data';

import '../protocol/machine_models.dart';

class TransportConfig {
  final TransportKind kind;
  final String host;
  final int port;
  final String wsPath;
  final String serialPort;
  final int baud;
  final FirmwareFamily firmware;

  const TransportConfig({
    required this.kind,
    this.host = '192.168.4.1',
    this.port = 8080,
    this.wsPath = '/ws',
    this.serialPort = '',
    this.baud = 115200,
    this.firmware = FirmwareFamily.grbl,
  });

  factory TransportConfig.fromProfile(MachineProfile p) => TransportConfig(
        kind: p.transport,
        host: p.host,
        port: p.port,
        wsPath: p.wsPath,
        serialPort: p.serialPort,
        baud: p.baud,
        firmware: p.firmware,
      );
}

/// Byte-stream transport abstraction. Implementations must be single-subscription
/// on [bytes] and call [close] idempotently.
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

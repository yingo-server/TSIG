import '../../kernel/contracts.dart';
import 'mock_transport.dart';
import 'transport_stub.dart' if (dart.library.io) 'transport_io.dart' as platform;
import 'websocket_transport.dart';

/// 工厂只按种类装配实现；连接参数由调用方在 `open(config)` 时传入。
Transport createTransport(TransportKind kind) {
  switch (kind) {
    case TransportKind.mock:
      return MockTransport();
    case TransportKind.websocket:
      return WebSocketTransport();
    case TransportKind.tcp:
    case TransportKind.serial:
      return platform.createPlatformTransport(kind);
  }
}

Future<List<String>> listSerialPorts() => platform.listSerialPorts();

import '../protocol/machine_models.dart';
import 'mock_transport.dart';
import 'transport.dart';
import 'transport_stub.dart' if (dart.library.io) 'transport_io.dart' as platform;
import 'websocket_transport.dart';

Transport createTransport(TransportConfig config) {
  switch (config.kind) {
    case TransportKind.mock:
      return MockTransport();
    case TransportKind.websocket:
      return WebSocketTransport();
    case TransportKind.tcp:
    case TransportKind.serial:
      return platform.createPlatformTransport(config);
  }
}

Future<List<String>> listSerialPorts() => platform.listSerialPorts();

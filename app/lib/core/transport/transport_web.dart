import 'transport.dart';

Transport createPlatformTransport(TransportConfig config) {
  throw TransportException(
    'Web 版不支持 ${config.kind.name} 直连；请使用 Mock 模拟器、WebSocket 桥接，或使用桌面 / Android 客户端。',
  );
}

Future<List<String>> listSerialPorts() async => const [];

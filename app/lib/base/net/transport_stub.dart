import '../../kernel/contracts.dart';

Transport createPlatformTransport(TransportKind kind) {
  throw TransportException(
    '当前平台不支持 ${kind.name} 直连；请使用 Mock 模拟器或 WebSocket 桥接。',
  );
}

Future<List<String>> listSerialPorts() async => const [];

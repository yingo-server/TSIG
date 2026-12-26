import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsig/domain/machine/device_service.dart';
import 'package:tsig/domain/protocol/machine_models.dart';
import 'package:tsig/kernel/contracts.dart';

class _FailingTransport implements Transport {
  final String message;
  int openCalls = 0;
  final StreamController<Uint8List> _out = StreamController<Uint8List>.broadcast();

  _FailingTransport(this.message);

  @override
  String get label => 'failing';
  @override
  bool get isOpen => false;
  @override
  Stream<Uint8List> get bytes => _out.stream;

  @override
  Future<void> open(TransportConfig config) async {
    openCalls++;
    throw TransportException(message);
  }

  @override
  Future<void> write(Uint8List data) async {}
  @override
  Future<void> close() async {}
}

void main() {
  test('transport failure schedules exponential reconnect (attempt 2 reached)', () async {
    final transport = _FailingTransport('连接被拒绝');
    var factoryCalls = 0;
    final service = DeviceService(transportFactory: (kind) {
      factoryCalls++;
      return transport;
    });
    const profile = MachineProfile(name: 'reconnect-test', transport: TransportKind.tcp, host: '127.0.0.1', port: 9);
    service.profile = profile;
    await service.connect(profile);
    expect(service.phase, DevicePhase.error);
    expect(factoryCalls, 1);
    expect(service.statusLine, contains('重连'));
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    expect(factoryCalls, greaterThanOrEqualTo(2));
    expect(transport.openCalls, greaterThanOrEqualTo(2));
    service.dispose();
  });

  test('USB permission denial does not auto-retry', () async {
    final transport = _FailingTransport('打开 USB 串口失败：可能用户拒绝了 USB 权限');
    var factoryCalls = 0;
    final service = DeviceService(transportFactory: (kind) {
      factoryCalls++;
      return transport;
    });
    const profile = MachineProfile(name: 'usb-test', transport: TransportKind.serial, serialPort: '1|demo');
    service.profile = profile;
    await service.connect(profile);
    expect(service.phase, DevicePhase.error);
    expect(service.lastError, contains('USB 权限'));
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    expect(factoryCalls, 1);
    service.dispose();
  });
}

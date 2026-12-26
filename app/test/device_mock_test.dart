
import 'package:flutter_test/flutter_test.dart';
import 'package:tsig/base/net/mock_transport.dart';
import 'package:tsig/domain/layout/path_planner.dart';
import 'package:tsig/domain/machine/device_service.dart';
import 'package:tsig/domain/protocol/machine_models.dart';

Future<void> _waitFor(bool Function() cond, {Duration timeout = const Duration(seconds: 4)}) async {
  final sw = Stopwatch()..start();
  while (!cond()) {
    if (sw.elapsed > timeout) fail('timed out waiting for condition');
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  test('mock GRBL: connect, handshake, stream a toolpath to completion', () async {
    final service = DeviceService(transportFactory: (kind) => MockTransport());
    const profile = MachineProfile(name: 'Mock GRBL', transport: TransportKind.mock, firmware: FirmwareFamily.grbl);
    service.profile = profile;
    await service.connect(profile);
    await _waitFor(() => service.isReady);
    expect(service.phase, DevicePhase.ready);
    expect(service.capabilities?.characterCounting, isTrue);

    final path = Toolpath(
      strokes: [
        [const PathPoint(0, 0), const PathPoint(10, 0)],
        [const PathPoint(10, 0), const PathPoint(10, 10)],
      ],
      drawLengthMm: 20,
      travelLengthMm: 0,
    );
    service.startJob(path);
    expect(service.phase, DevicePhase.running);
    expect(service.jobTotal, greaterThan(0));
    await _waitFor(() => service.jobFinished);
    expect(service.jobAcked, service.jobTotal);
    expect(service.phase, DevicePhase.ready);
    expect(service.lastError, isNull);
    expect(service.lastRttMs, greaterThanOrEqualTo(0));
    service.dispose();
  });

  test('mock GRBL: firmware alarm moves device to error state', () async {
    final service = DeviceService(transportFactory: (kind) => MockTransport());
    const profile = MachineProfile(name: 'Mock GRBL', transport: TransportKind.mock, firmware: FirmwareFamily.grbl);
    await service.connect(profile);
    await _waitFor(() => service.isReady);
    await service.sendRaw('INJECT_ALARM');
    await _waitFor(() => service.phase == DevicePhase.error);
    expect(service.machineState, 'Alarm');
    expect(service.lastError, contains('ALARM'));
    service.dispose();
  });

  test('mock Marlin: M115 handshake and line-ack ready', () async {
    final service = DeviceService(transportFactory: (kind) => MockTransport());
    const profile = MachineProfile(name: 'Mock Marlin', transport: TransportKind.mock, firmware: FirmwareFamily.marlin);
    await service.connect(profile);
    await _waitFor(() => service.isReady);
    expect(service.phase, DevicePhase.ready);
    service.dispose();
  });
}

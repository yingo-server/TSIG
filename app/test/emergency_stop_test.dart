import 'package:flutter_test/flutter_test.dart';
import 'package:tsig/domain/machine/device_service.dart';
import 'package:tsig/domain/protocol/dialects.dart';
import 'package:tsig/domain/protocol/machine_models.dart';

void main() {
  test('emergency stop commands per firmware', () {
    const p = MachineProfile();
    expect(dialectFor(FirmwareFamily.grbl).emergencyStopLines(p), ['!', '\x18']);
    expect(dialectFor(FirmwareFamily.marlin).emergencyStopLines(p), ['M410', 'M112']);
    expect(dialectFor(FirmwareFamily.kat).emergencyStopLines(p), ['M410', 'M112']);
    expect(dialectFor(FirmwareFamily.ebb).emergencyStopLines(p), ['ES']);
    expect(dialectFor(FirmwareFamily.raw).emergencyStopLines(p), ['!']);
  });

  test('device emergency stop aborts and enters error state', () async {
    final device = DeviceService();
    const profile = MachineProfile(name: 'e-stop', firmware: FirmwareFamily.grbl, transport: TransportKind.mock);
    device.profile = profile;
    await device.connect(profile);
    await device.emergencyStop();
    expect(device.phase, DevicePhase.error);
    expect(device.statusLine, '已急停');
    expect(device.machineState, '急停');
    device.dispose();
  });
}

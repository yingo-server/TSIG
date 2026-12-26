import '../layout/path_planner.dart';
import 'machine_models.dart';

/// Formats a coordinate with 3 decimals and no negative zero.
String fmt3(double v) {
  if (v.abs() < 0.0005) v = 0;
  return v.toStringAsFixed(3);
}

class _LineSink {
  final List<CommandLine> lines;
  _LineSink() : lines = [];
  void add(String text, {double? x, double? y, bool penDown = false}) {
    final t = text.trim();
    if (t.isEmpty) return;
    lines.add(CommandLine(lines.length, t, x: x, y: y, penDown: penDown));
  }

  void block(String text) {
    for (final l in text.split(RegExp(r'\r?\n'))) {
      if (l.trim().isNotEmpty) add(l);
    }
  }
}

/// Dialect contract: compiles geometry into concrete firmware lines and parses
/// response lines into neutral [DeviceEvent]s. Pure functions, no I/O.
abstract class FirmwareDialect {
  FirmwareFamily get family;
  String get lineEnding;
  MachineCapabilities get capabilities;

  List<String> handshakeLines(MachineProfile profile);

  DeviceEvent parseLine(String line);

  List<CommandLine> compileToolpath(Toolpath path, MachineProfile profile);

  List<String> applySettings(MachineProfile profile) => const [];

  String? errorHint(int code) => null;

  List<String> realtimeQuery() => const ['?'];

  /// 急停指令：单字节为实时字符（原样发送），其余按行发送。
  List<String> emergencyStopLines(MachineProfile profile) => const ['!'];
}

class GrblDialect implements FirmwareDialect {
  final bool characterCounting;

  GrblDialect({this.characterCounting = true});

  @override
  FirmwareFamily get family => FirmwareFamily.grbl;

  @override
  String get lineEnding => '\r\n';

  @override
  MachineCapabilities get capabilities => MachineCapabilities(
        family: family,
        version: '1.1',
        characterCounting: characterCounting,
        rxBufferBytes: 128,
      );

  @override
  List<String> handshakeLines(MachineProfile profile) => ['\r\n', '\$\$'];

  @override
  List<String> applySettings(MachineProfile profile) {
    final p = profile.pen;
    if (p.kind == PenKind.servo || p.kind == PenKind.servoBachin || p.kind == PenKind.laser) {
      return [
        '\$30=${p.upValue.round()}',
        '\$31=${p.downValue.round()}',
        '\$6=${p.kind == PenKind.servo ? 0 : 1}',
      ];
    }
    return const [];
  }

  @override
  List<String> realtimeQuery() => const ['?'];

  @override
  List<String> emergencyStopLines(MachineProfile profile) => const ['!', '\x18'];

  List<String> _penUp(MachineProfile p) {
    final pen = p.pen;
    switch (pen.kind) {
      case PenKind.servo:
      case PenKind.laser:
        return ['M5'];
      case PenKind.servoBachin:
        return ['M3 S${pen.upValue.round()}'];
      case PenKind.stepper:
      case PenKind.eStepper:
        return ['G1 G90 Z${fmt3(pen.upValue)} F${pen.zSpeed.round()}'];
      case PenKind.fan:
        return ['M107'];
      case PenKind.ebb:
        return ['SP,1,${pen.dwellUpMs.round()}'];
    }
  }

  List<String> _penDown(MachineProfile p) {
    final pen = p.pen;
    switch (pen.kind) {
      case PenKind.servo:
      case PenKind.laser:
        return ['M3 S${p.laserPower}'];
      case PenKind.servoBachin:
        return ['M3 S${pen.downValue.round()}'];
      case PenKind.stepper:
      case PenKind.eStepper:
        return ['G1 G90 Z${fmt3(pen.downValue)} F${pen.zSpeed.round()}'];
      case PenKind.fan:
        return ['M106 S${p.laserPower}'];
      case PenKind.ebb:
        return ['SP,0,${pen.dwellDownMs.round()}'];
    }
  }

  String _dwell(double ms) => 'G4 P${(ms / 1000).toStringAsFixed(3)}';

  @override
  List<CommandLine> compileToolpath(Toolpath path, MachineProfile profile) {
    final s = _LineSink();
    s.add('G21');
    s.add('G90');
    s.add('F${profile.drawFeed.round()}');
    if (profile.autoZero) s.add('G92 X0 Y0');
    s.block(profile.startGcode);
    for (final l in _penUp(profile)) {
      s.add(l);
    }
    if (profile.pen.dwellUpMs > 0) s.add(_dwell(profile.pen.dwellUpMs));

    var penIsDown = false;
    for (final stroke in path.strokes) {
      if (stroke.isEmpty) continue;
      final first = stroke.first;
      if (penIsDown) {
        for (final l in _penUp(profile)) {
          s.add(l);
        }
        penIsDown = false;
      }
      s.add('G0 X${fmt3(first.x)} Y${fmt3(first.y)} F${profile.jogFeed.round()}',
          x: first.x, y: first.y);
      for (final l in _penDown(profile)) {
        s.add(l);
      }
      if (profile.pen.dwellDownMs > 0) s.add(_dwell(profile.pen.dwellDownMs));
      penIsDown = true;
      for (var i = 1; i < stroke.length; i++) {
        final pt = stroke[i];
        s.add('G1 X${fmt3(pt.x)} Y${fmt3(pt.y)} F${profile.drawFeed.round()}',
            x: pt.x, y: pt.y, penDown: true);
      }
    }
    if (penIsDown) {
      for (final l in _penUp(profile)) {
        s.add(l);
      }
      if (profile.pen.dwellUpMs > 0) s.add(_dwell(profile.pen.dwellUpMs));
    }
    if (profile.endHoming) s.add('G0 X0 Y0 F${profile.jogFeed.round()}');
    s.block(profile.endGcode);
    return s.lines;
  }

  @override
  DeviceEvent parseLine(String line) {
    final t = line.trim();
    if (t.isEmpty) return const DeviceEvent(DeviceEventKind.raw);
    final lower = t.toLowerCase();
    if (lower == 'ok') return DeviceEvent(DeviceEventKind.ack, raw: t);
    if (lower.startsWith('error:')) {
      final code = int.tryParse(lower.substring(6).trim());
      return DeviceEvent(DeviceEventKind.error, raw: t, code: code);
    }
    if (lower.startsWith('alarm:')) {
      final code = int.tryParse(lower.substring(6).trim());
      return DeviceEvent(DeviceEventKind.alarm, raw: t, code: code);
    }
    if (t.startsWith('<') && t.endsWith('>')) {
      final fields = t.substring(1, t.length - 1).split('|');
      final state = fields.isNotEmpty ? fields.first : '';
      double? x, y, z;
      for (final f in fields) {
        if (f.startsWith('MPos:') || f.startsWith('WPos:')) {
          final parts = f.substring(5).split(',');
          if (parts.length >= 2) {
            x = double.tryParse(parts[0]);
            y = double.tryParse(parts[1]);
            if (parts.length >= 3) z = double.tryParse(parts[2]);
          }
          break;
        }
      }
      return DeviceEvent(DeviceEventKind.status, raw: t, state: state, x: x, y: y, z: z);
    }
    if (lower.startsWith('resend:')) {
      final n = int.tryParse(t.substring(7).trim());
      return DeviceEvent(DeviceEventKind.resend, raw: t, line: n);
    }
    if (t.startsWith('[') && t.endsWith(']')) {
      return DeviceEvent(DeviceEventKind.info, raw: t);
    }
    if (t.startsWith('Grbl') || lower.startsWith('grbl ')) {
      return DeviceEvent(DeviceEventKind.info, raw: t);
    }
    if (lower == 'paper ready') return DeviceEvent(DeviceEventKind.sensor, raw: t, state: 'ready');
    if (lower.contains('paper empty')) return DeviceEvent(DeviceEventKind.sensor, raw: t, state: 'empty');
    return DeviceEvent(DeviceEventKind.raw, raw: t);
  }

  @override
  String? errorHint(int code) {
    const hints = {
      1: 'G 代码字词格式错误',
      2: '缺少数字或负号',
      3: '系统命令无效（旧版固件）',
      20: '不支持的 G 代码',
      21: '同一行出现多个模态 G 代码',
      22: '未设置进给率（G1 缺少 F）',
      23: '未设置坐标系',
      24: '同一行多个 M 代码',
      25: '重复的字词',
      26: '行号错误',
      27: '未设置进给率',
    };
    return hints[code];
  }
}

class MarlinDialect extends FirmwareDialect {
  @override
  FirmwareFamily get family => FirmwareFamily.marlin;

  @override
  String get lineEnding => '\n';

  @override
  MachineCapabilities get capabilities => MachineCapabilities(
        family: family,
        version: '2.x',
        resendByLine: true,
        rxBufferBytes: 64,
      );

  @override
  List<String> handshakeLines(MachineProfile profile) => ['M115'];

  @override
  List<String> emergencyStopLines(MachineProfile profile) => const ['M410', 'M112'];

  List<String> penUpLines(MachineProfile p) {
    final pen = p.pen;
    switch (pen.kind) {
      case PenKind.servo:
      case PenKind.servoBachin:
      case PenKind.ebb:
        return ['M280 P0 S${pen.upValue.round()}'];
      case PenKind.stepper:
        return ['G1 G90 Z${fmt3(pen.upValue)} F${pen.zSpeed.round()}'];
      case PenKind.eStepper:
        return ['G1 G90 E${fmt3(pen.upValue)} F${pen.zSpeed.round()}'];
      case PenKind.laser:
        return ['M5'];
      case PenKind.fan:
        return ['M107'];
    }
  }

  List<String> penDownLines(MachineProfile p) {
    final pen = p.pen;
    switch (pen.kind) {
      case PenKind.servo:
      case PenKind.servoBachin:
      case PenKind.ebb:
        return ['M280 P0 S${pen.downValue.round()}'];
      case PenKind.stepper:
        return ['G1 G90 Z${fmt3(pen.downValue)} F${pen.zSpeed.round()}'];
      case PenKind.eStepper:
        return ['G1 G90 E${fmt3(pen.downValue)} F${pen.zSpeed.round()}'];
      case PenKind.laser:
        return ['M3 S${p.laserPower}'];
      case PenKind.fan:
        return ['M106 S${p.laserPower}'];
    }
  }

  String dwell(double ms) => 'G4 P${ms.round()}';

  @override
  List<CommandLine> compileToolpath(Toolpath path, MachineProfile profile) {
    final s = _LineSink();
    s.add('G21');
    s.add('G90');
    s.add('G0 X0 Y0 F${profile.jogFeed.round()}');
    if (profile.autoZero) s.add('G92 X0 Y0');
    s.block(profile.startGcode);
    for (final l in penUpLines(profile)) {
      s.add(l);
    }
    if (profile.pen.dwellUpMs > 0) s.add(dwell(profile.pen.dwellUpMs));
    var penDown = false;
    for (final stroke in path.strokes) {
      if (stroke.isEmpty) continue;
      final first = stroke.first;
      if (penDown) {
        for (final l in penUpLines(profile)) {
          s.add(l);
        }
        penDown = false;
      }
      s.add('G0 X${fmt3(first.x)} Y${fmt3(first.y)} F${profile.jogFeed.round()}',
          x: first.x, y: first.y);
      for (final l in penDownLines(profile)) {
        s.add(l);
      }
      if (profile.pen.dwellDownMs > 0) s.add(dwell(profile.pen.dwellDownMs));
      penDown = true;
      for (var i = 1; i < stroke.length; i++) {
        final pt = stroke[i];
        s.add('G1 X${fmt3(pt.x)} Y${fmt3(pt.y)} F${profile.drawFeed.round()}',
            x: pt.x, y: pt.y, penDown: true);
      }
    }
    if (penDown) {
      for (final l in penUpLines(profile)) {
        s.add(l);
      }
      if (profile.pen.dwellUpMs > 0) s.add(dwell(profile.pen.dwellUpMs));
    }
    if (profile.endHoming) s.add('G0 X0 Y0 F${profile.jogFeed.round()}');
    s.block(profile.endGcode);
    return s.lines;
  }

  @override
  DeviceEvent parseLine(String line) {
    final t = line.trim();
    if (t.isEmpty) return const DeviceEvent(DeviceEventKind.raw);
    final lower = t.toLowerCase();
    if (lower == 'ok') return DeviceEvent(DeviceEventKind.ack, raw: t);
    if (lower.startsWith('error:')) {
      return DeviceEvent(DeviceEventKind.error, raw: t);
    }
    if (lower.startsWith('resend:')) {
      return DeviceEvent(DeviceEventKind.resend, raw: t, line: int.tryParse(t.substring(7).trim()));
    }
    if (lower.startsWith('echo:') ||
        lower.startsWith('firmware_name') ||
        lower.startsWith('marlin') ||
        t == 'Start' ||
        lower.startsWith('k_at')) {
      return DeviceEvent(DeviceEventKind.info, raw: t);
    }
    if (lower == 'paper ready') return DeviceEvent(DeviceEventKind.sensor, raw: t, state: 'ready');
    if (lower.startsWith('paper empty')) return DeviceEvent(DeviceEventKind.sensor, raw: t, state: 'empty');
    if (lower.startsWith('alarm')) return DeviceEvent(DeviceEventKind.alarm, raw: t);
    return DeviceEvent(DeviceEventKind.raw, raw: t);
  }
}

/// K_AT (奎享自动换纸主板) — Marlin handshake + fixed E-axis pen control.
class KatDialect extends MarlinDialect {
  @override
  FirmwareFamily get family => FirmwareFamily.kat;

  @override
  MachineCapabilities get capabilities => const MachineCapabilities(
        family: FirmwareFamily.kat,
        version: 'K_AT',
        resendByLine: true,
        paperSensor: true,
        rxBufferBytes: 64,
      );

  @override
  List<String> penUpLines(MachineProfile p) => ['G1G90 E0.2 F4000'];

  @override
  List<String> penDownLines(MachineProfile p) => ['G1G90 E6 F4000'];
}

class EbbDialect extends FirmwareDialect {
  static const int mmToSteps = 100;
  static const int maxStepsPerSec = 25000;

  @override
  FirmwareFamily get family => FirmwareFamily.ebb;

  @override
  String get lineEnding => '\r\n';

  @override
  MachineCapabilities get capabilities => const MachineCapabilities(
        family: FirmwareFamily.ebb,
        version: 'EBB',
        ebbPacing: true,
        rxBufferBytes: 0,
      );

  @override
  List<String> handshakeLines(MachineProfile profile) => ['V', 'QS'];

  @override
  List<String> emergencyStopLines(MachineProfile profile) => const ['ES'];

  @override
  List<String> applySettings(MachineProfile profile) => [
        'SC,4,${profile.pen.upValue.round()}',
        'SC,5,${profile.pen.downValue.round()}',
        'SC,11,${profile.jogFeed.round()}',
        'SC,12,${profile.drawFeed.round()}',
      ];

  @override
  List<CommandLine> compileToolpath(Toolpath path, MachineProfile profile) {
    final s = _LineSink();
    s.add('SP,1,${profile.pen.dwellUpMs.round()}');
    var curX = 0.0;
    var curY = 0.0;
    var fracX = 0.0;
    var fracY = 0.0;
    for (final stroke in path.strokes) {
      if (stroke.isEmpty) continue;
      final first = stroke.first;
      // Travel (relative XM).
      var dxMm = first.x - curX;
      var dyMm = first.y - curY;
      var stepsX = dxMm * mmToSteps;
      var stepsY = dyMm * mmToSteps;
      var ix = (stepsX + fracX).round();
      var iy = (stepsY + fracY).round();
      fracX += stepsX - ix;
      fracY += stepsY - iy;
      final travelSpeed = (profile.jogFeed / 60 * mmToSteps).clamp(1, maxStepsPerSec.toDouble()).toDouble();
      final travelDur = _duration(ix, iy, travelSpeed);
      if (ix != 0 || iy != 0) {
        s.add('XM,$travelDur,$ix,$iy', x: first.x, y: first.y);
      }
      curX = first.x;
      curY = first.y;
      s.add('SP,0,${profile.pen.dwellDownMs.round()}');
      final drawSpeed = (profile.drawFeed / 60 * mmToSteps).clamp(1, maxStepsPerSec.toDouble()).toDouble();
      for (var i = 1; i < stroke.length; i++) {
        final pt = stroke[i];
        stepsX = (pt.x - curX) * mmToSteps;
        stepsY = (pt.y - curY) * mmToSteps;
        ix = (stepsX + fracX).round();
        iy = (stepsY + fracY).round();
        fracX += stepsX - ix;
        fracY += stepsY - iy;
        final dur = _duration(ix, iy, drawSpeed);
        s.add('XM,$dur,$ix,$iy', x: pt.x, y: pt.y, penDown: true);
        curX = pt.x;
        curY = pt.y;
      }
      s.add('SP,1,${profile.pen.dwellUpMs.round()}');
    }
    if (profile.endHoming) {
      final ix = (-curX * mmToSteps).round();
      final iy = (-curY * mmToSteps).round();
      final travelSpeed = (profile.jogFeed / 60 * mmToSteps).clamp(1, maxStepsPerSec.toDouble()).toDouble();
      s.add('XM,${_duration(ix, iy, travelSpeed)},$ix,$iy');
    }
    return s.lines;
  }

  int _duration(int stepsX, int stepsY, double stepsPerSec) {
    final maxSteps = stepsX.abs() > stepsY.abs() ? stepsX.abs() : stepsY.abs();
    return (maxSteps / stepsPerSec * 1000).round().clamp(1, 0x7fffffff).toInt();
  }

  @override
  DeviceEvent parseLine(String line) {
    final t = line.trim();
    if (t.isEmpty) return const DeviceEvent(DeviceEventKind.raw);
    final upper = t.toUpperCase();
    if (upper == 'OK') return DeviceEvent(DeviceEventKind.ack, raw: t);
    if (upper.startsWith('XM,') || upper.startsWith('SP')) {
      return DeviceEvent(DeviceEventKind.ack, raw: t);
    }
    if (upper.startsWith('EBB') || upper.startsWith('VERSION') || upper.startsWith('V,')) {
      return DeviceEvent(DeviceEventKind.info, raw: t);
    }
    if (upper.startsWith('ERROR') || upper.startsWith('!')) {
      return DeviceEvent(DeviceEventKind.error, raw: t);
    }
    return DeviceEvent(DeviceEventKind.raw, raw: t);
  }
}

/// Raw: GRBL-style motion plus user-provided start/end code. Useful for
/// custom boards whose pen templates are not yet modelled.
class RawDialect extends GrblDialect {
  RawDialect() : super(characterCounting: false);

  @override
  FirmwareFamily get family => FirmwareFamily.raw;

  @override
  MachineCapabilities get capabilities => const MachineCapabilities(
        family: FirmwareFamily.raw,
        version: 'raw',
        characterCounting: false,
      );

  @override
  List<String> handshakeLines(MachineProfile profile) => ['\r\n'];

  @override
  List<String> emergencyStopLines(MachineProfile profile) => const ['!'];
}

FirmwareDialect dialectFor(FirmwareFamily family) {
  switch (family) {
    case FirmwareFamily.grbl:
      return GrblDialect();
    case FirmwareFamily.marlin:
      return MarlinDialect();
    case FirmwareFamily.kat:
      return KatDialect();
    case FirmwareFamily.ebb:
      return EbbDialect();
    case FirmwareFamily.raw:
      return RawDialect();
  }
}

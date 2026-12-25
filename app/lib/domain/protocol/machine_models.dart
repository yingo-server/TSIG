/// Machine / protocol domain models. Pure Dart.
library;

import '../../kernel/contracts.dart';
export '../../kernel/contracts.dart' show TransportKind, TransportKindX;

enum FirmwareFamily { grbl, marlin, kat, ebb, raw }

extension FirmwareFamilyX on FirmwareFamily {
  String get id => name;
  String get title => switch (this) {
        FirmwareFamily.grbl => 'GRBL',
        FirmwareFamily.marlin => 'Marlin',
        FirmwareFamily.kat => 'K_AT（奎享自动换纸）',
        FirmwareFamily.ebb => 'EBB / AxiDraw',
        FirmwareFamily.raw => 'Raw 自定义',
      };
}

enum PenKind { servo, servoBachin, laser, stepper, eStepper, fan, ebb }

extension PenKindX on PenKind {
  String get title => switch (this) {
        PenKind.servo => '舵机 Servo',
        PenKind.servoBachin => '舵机（霸擎 Servo_bachin）',
        PenKind.laser => '激光 Laser',
        PenKind.stepper => '步进 Z 轴',
        PenKind.eStepper => '挤出机 E 轴',
        PenKind.fan => '风扇 Fan',
        PenKind.ebb => 'EBB 舵机',
      };
}

class PenConfig {
  final PenKind kind;
  final double upValue;
  final double downValue;
  final double zSpeed;
  final double dwellUpMs;
  final double dwellDownMs;

  const PenConfig({
    this.kind = PenKind.servo,
    this.upValue = 50,
    this.downValue = 0,
    this.zSpeed = 3000,
    this.dwellUpMs = 200,
    this.dwellDownMs = 200,
  });

  PenConfig copyWith({
    PenKind? kind,
    double? upValue,
    double? downValue,
    double? zSpeed,
    double? dwellUpMs,
    double? dwellDownMs,
  }) =>
      PenConfig(
        kind: kind ?? this.kind,
        upValue: upValue ?? this.upValue,
        downValue: downValue ?? this.downValue,
        zSpeed: zSpeed ?? this.zSpeed,
        dwellUpMs: dwellUpMs ?? this.dwellUpMs,
        dwellDownMs: dwellDownMs ?? this.dwellDownMs,
      );

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        'up': upValue,
        'down': downValue,
        'zSpeed': zSpeed,
        'dwellUpMs': dwellUpMs,
        'dwellDownMs': dwellDownMs,
      };

  factory PenConfig.fromJson(Map<String, dynamic> j) => PenConfig(
        kind: PenKind.values.firstWhere(
          (e) => e.name == j['kind'],
          orElse: () => PenKind.servo,
        ),
        upValue: (j['up'] as num?)?.toDouble() ?? 50,
        downValue: (j['down'] as num?)?.toDouble() ?? 0,
        zSpeed: (j['zSpeed'] as num?)?.toDouble() ?? 3000,
        dwellUpMs: (j['dwellUpMs'] as num?)?.toDouble() ?? 200,
        dwellDownMs: (j['dwellDownMs'] as num?)?.toDouble() ?? 200,
      );
}

class MachineProfile {
  final String id;
  final String name;
  final FirmwareFamily firmware;
  final TransportKind transport;
  final String host;
  final int port;
  final String wsPath;
  final String serialPort;
  final int baud;
  final double drawFeed;
  final double jogFeed;
  final PenConfig pen;
  final bool invertX;
  final bool invertY;
  final bool swapXY;
  final double offsetX;
  final double offsetY;
  final bool autoZero;
  final bool endHoming;
  final String startGcode;
  final String endGcode;
  final int laserPower;

  const MachineProfile({
    this.id = 'default',
    this.name = '我的写字机',
    this.firmware = FirmwareFamily.grbl,
    this.transport = TransportKind.mock,
    this.host = '192.168.4.1',
    this.port = 8080,
    this.wsPath = '/ws',
    this.serialPort = '',
    this.baud = 115200,
    this.drawFeed = 1500,
    this.jogFeed = 3000,
    this.pen = const PenConfig(),
    this.invertX = false,
    this.invertY = false,
    this.swapXY = false,
    this.offsetX = 0,
    this.offsetY = 0,
    this.autoZero = true,
    this.endHoming = false,
    this.startGcode = '',
    this.endGcode = '',
    this.laserPower = 1000,
  });

  String get endpoint {
    switch (transport) {
      case TransportKind.tcp:
        return 'tcp://$host:$port';
      case TransportKind.websocket:
        return 'ws://$host:$port$wsPath';
      case TransportKind.serial:
        return 'serial://$serialPort@$baud';
      case TransportKind.mock:
        return 'mock://${firmware.name}';
    }
  }

  MachineProfile copyWith({
    String? id,
    String? name,
    FirmwareFamily? firmware,
    TransportKind? transport,
    String? host,
    int? port,
    String? wsPath,
    String? serialPort,
    int? baud,
    double? drawFeed,
    double? jogFeed,
    PenConfig? pen,
    bool? invertX,
    bool? invertY,
    bool? swapXY,
    double? offsetX,
    double? offsetY,
    bool? autoZero,
    bool? endHoming,
    String? startGcode,
    String? endGcode,
    int? laserPower,
  }) =>
      MachineProfile(
        id: id ?? this.id,
        name: name ?? this.name,
        firmware: firmware ?? this.firmware,
        transport: transport ?? this.transport,
        host: host ?? this.host,
        port: port ?? this.port,
        wsPath: wsPath ?? this.wsPath,
        serialPort: serialPort ?? this.serialPort,
        baud: baud ?? this.baud,
        drawFeed: drawFeed ?? this.drawFeed,
        jogFeed: jogFeed ?? this.jogFeed,
        pen: pen ?? this.pen,
        invertX: invertX ?? this.invertX,
        invertY: invertY ?? this.invertY,
        swapXY: swapXY ?? this.swapXY,
        offsetX: offsetX ?? this.offsetX,
        offsetY: offsetY ?? this.offsetY,
        autoZero: autoZero ?? this.autoZero,
        endHoming: endHoming ?? this.endHoming,
        startGcode: startGcode ?? this.startGcode,
        endGcode: endGcode ?? this.endGcode,
        laserPower: laserPower ?? this.laserPower,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'firmware': firmware.name,
        'transport': transport.name,
        'host': host,
        'port': port,
        'wsPath': wsPath,
        'serialPort': serialPort,
        'baud': baud,
        'drawFeed': drawFeed,
        'jogFeed': jogFeed,
        'pen': pen.toJson(),
        'invertX': invertX,
        'invertY': invertY,
        'swapXY': swapXY,
        'offsetX': offsetX,
        'offsetY': offsetY,
        'autoZero': autoZero,
        'endHoming': endHoming,
        'startGcode': startGcode,
        'endGcode': endGcode,
        'laserPower': laserPower,
      };

  factory MachineProfile.fromJson(Map<String, dynamic> j) => MachineProfile(
        id: j['id'] as String? ?? 'default',
        name: j['name'] as String? ?? '我的写字机',
        firmware: FirmwareFamily.values.firstWhere(
          (e) => e.name == j['firmware'],
          orElse: () => FirmwareFamily.grbl,
        ),
        transport: TransportKind.values.firstWhere(
          (e) => e.name == j['transport'],
          orElse: () => TransportKind.mock,
        ),
        host: j['host'] as String? ?? '192.168.4.1',
        port: (j['port'] as num?)?.toInt() ?? 8080,
        wsPath: j['wsPath'] as String? ?? '/ws',
        serialPort: j['serialPort'] as String? ?? '',
        baud: (j['baud'] as num?)?.toInt() ?? 115200,
        drawFeed: (j['drawFeed'] as num?)?.toDouble() ?? 1500,
        jogFeed: (j['jogFeed'] as num?)?.toDouble() ?? 3000,
        pen: j['pen'] is Map
            ? PenConfig.fromJson((j['pen'] as Map).cast<String, dynamic>())
            : const PenConfig(),
        invertX: j['invertX'] as bool? ?? false,
        invertY: j['invertY'] as bool? ?? false,
        swapXY: j['swapXY'] as bool? ?? false,
        offsetX: (j['offsetX'] as num?)?.toDouble() ?? 0,
        offsetY: (j['offsetY'] as num?)?.toDouble() ?? 0,
        autoZero: j['autoZero'] as bool? ?? true,
        endHoming: j['endHoming'] as bool? ?? false,
        startGcode: j['startGcode'] as String? ?? '',
        endGcode: j['endGcode'] as String? ?? '',
        laserPower: (j['laserPower'] as num?)?.toInt() ?? 1000,
      );
}

class MachineCapabilities {
  final FirmwareFamily family;
  final String? version;
  final bool characterCounting;
  final bool resendByLine;
  final bool ebbPacing;
  final bool paperSensor;
  final bool offlineUpload;
  final int rxBufferBytes;

  const MachineCapabilities({
    required this.family,
    this.version,
    this.characterCounting = false,
    this.resendByLine = false,
    this.ebbPacing = false,
    this.paperSensor = false,
    this.offlineUpload = false,
    this.rxBufferBytes = 128,
  });
}

enum DeviceEventKind { ack, error, alarm, status, info, resend, sensor, raw }

class DeviceEvent {
  final DeviceEventKind kind;
  final String raw;
  final int? code;
  final String? state;
  final double? x;
  final double? y;
  final double? z;
  final int? line;

  const DeviceEvent(
    this.kind, {
    this.raw = '',
    this.code,
    this.state,
    this.x,
    this.y,
    this.z,
    this.line,
  });

  @override
  String toString() => 'DeviceEvent(${kind.name}${code != null ? ':$code' : ''}, "$raw")';
}

class LogEntry {
  final DateTime time;
  final bool fromHost;
  final String text;

  LogEntry(this.fromHost, this.text) : time = DateTime.now();

  String get stamp {
    String p(int v) => v.toString().padLeft(2, '0');
    return '${p(time.hour)}:${p(time.minute)}:${p(time.second)}';
  }
}

/// A line of compiled G-code plus metadata.
class CommandLine {
  final int index;
  final String text;
  final double? x;
  final double? y;
  final bool penDown;

  const CommandLine(this.index, this.text, {this.x, this.y, this.penDown = false});

  int get byteLength => text.length + 1; // include newline in flow-control budget
}


/// Domain → kernel transport config mapping (keeps kernel free of domain types).
extension MachineProfileTransportX on MachineProfile {
  TransportConfig toTransportConfig() => TransportConfig(
        kind: transport,
        host: host,
        port: port,
        wsPath: wsPath,
        serialPort: serialPort,
        baud: baud,
        firmwareId: firmware.name,
      );
}

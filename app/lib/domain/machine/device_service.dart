import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../layout/path_planner.dart';
import '../../kernel/contracts.dart';
import '../protocol/dialects.dart';
import '../protocol/job_streamer.dart';
import '../protocol/machine_models.dart';

enum DevicePhase { disconnected, connecting, handshaking, ready, running, paused, error }

/// Orchestrates transport + dialect + streamer. UI-facing [ChangeNotifier].
class DeviceService extends ChangeNotifier {
  DeviceService({TransportFactory? transportFactory}) : _transportFactory = transportFactory;

  final TransportFactory? _transportFactory;
  MachineProfile profile = const MachineProfile();
  Transport? _transport;
  StreamSubscription<Uint8List>? _sub;
  FirmwareDialect _dialect = GrblDialect();

  DevicePhase phase = DevicePhase.disconnected;
  MachineCapabilities? capabilities;
  String statusLine = '未连接';
  String machineState = '—';
  double posX = 0, posY = 0, posZ = 0;
  String? lastError;
  String? _rxBuffer;

  final List<LogEntry> logs = [];
  static const int maxLogs = 600;

  JobStreamer? _streamer;
  final List<CommandLine> jobLines = [];
  int jobAcked = 0;
  int jobTotal = 0;
  int budget = 127;
  bool jobFinished = false;
  DateTime? _jobStart;
  Duration? lastJobDuration;
  double lastRttMs = 0;
  int retries = 0;
  final List<DateTime> _ackTimestamps = [];
  final List<DateTime> _pendingSends = [];
  bool autoReconnect = true;
  bool _manualDisconnect = false;
  int _reconnectAttempts = 0;
  Timer? _reconnectTimer;

  Timer? _handshakeTimer;
  Timer? _statusTimer;
  bool _polling = false;

  FirmwareDialect get dialect => _dialect;
  bool get isConnected => phase != DevicePhase.disconnected && phase != DevicePhase.connecting;
  bool get isReady => phase == DevicePhase.ready || phase == DevicePhase.running || phase == DevicePhase.paused;
  bool get isRunning => phase == DevicePhase.running;

  List<String> get handshakePreview => _dialect.handshakeLines(profile);

  double get jobProgress => jobTotal == 0 ? 0 : jobAcked / jobTotal;

  /// Acknowledged lines per second over the last ~2 seconds.
  double get ackRate {
    final cutoff = DateTime.now().subtract(const Duration(seconds: 2));
    _ackTimestamps.removeWhere((t) => t.isBefore(cutoff));
    if (_ackTimestamps.length < 2) return 0;
    final span = _ackTimestamps.last.difference(_ackTimestamps.first).inMilliseconds;
    if (span <= 0) return 0;
    return (_ackTimestamps.length - 1) / (span / 1000.0);
  }

  String get phaseLabel => switch (phase) {
        DevicePhase.disconnected => '未连接',
        DevicePhase.connecting => '连接中…',
        DevicePhase.handshaking => '握手中…',
        DevicePhase.ready => '就绪',
        DevicePhase.running => '书写中',
        DevicePhase.paused => '已暂停',
        DevicePhase.error => '错误',
      };

  void _log(bool fromHost, String text) {
    logs.add(LogEntry(fromHost, text));
    if (logs.length > maxLogs) logs.removeRange(0, logs.length - maxLogs);
  }

  void clearLogs() {
    logs.clear();
    notifyListeners();
  }

  Future<void> connect(MachineProfile p) async {
    _manualDisconnect = false;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    await disconnect(keepReconnect: true);
    profile = p;
    _dialect = dialectFor(p.firmware);
    lastError = null;
    jobFinished = false;
    jobLines.clear();
    jobAcked = 0;
    jobTotal = 0;
    _ackTimestamps.clear();
    phase = DevicePhase.connecting;
    statusLine = '连接 ${p.endpoint}';
    _log(false, '连接 ${p.endpoint}');
    notifyListeners();

    try {
      final factory = _transportFactory;
      if (factory == null) {
        throw StateError('传输工厂未注入（应由 BaseBridge 装配）');
      }
      final config = p.toTransportConfig();
      final t = factory(p.transport);
      _transport = t;
      _sub = t.bytes.listen(_onBytes, onError: (Object e) {
        lastError = '传输错误：$e';
        _log(false, lastError!);
        if (phase != DevicePhase.disconnected) {
          phase = DevicePhase.error;
          statusLine = lastError!;
        }
        _scheduleReconnect();
        notifyListeners();
      });
      await t.open(config);
      phase = DevicePhase.handshaking;
      statusLine = '等待固件握手…';
      _log(false, '已连接，开始握手');
      notifyListeners();

      for (final line in _dialect.handshakeLines(p)) {
        await _writeRaw('$line${_dialect.lineEnding}', log: false);
      }
      _handshakeTimer?.cancel();
      _handshakeTimer = Timer(const Duration(milliseconds: 1800), () {
        if (phase == DevicePhase.handshaking) _markReady();
      });
      if (p.transport == TransportKind.mock) {
        // MockTransport responds quickly; fallback timer just in case.
        _handshakeTimer?.cancel();
        _handshakeTimer = Timer(const Duration(milliseconds: 600), () {
          if (phase == DevicePhase.handshaking) _markReady();
        });
      }
    } catch (e) {
      lastError = '$e';
      statusLine = '连接失败';
      phase = DevicePhase.error;
      _log(false, '连接失败：$e');
      final msg = '$e';
      final needsUserAction = msg.contains('USB') && (msg.contains('权限') || msg.contains('拒绝') || msg.contains('未发现'));
      if (!needsUserAction) _scheduleReconnect();
      notifyListeners();
    }
  }

  void _scheduleReconnect() {
    if (!autoReconnect || _manualDisconnect || _reconnectTimer != null) return;
    if (profile.transport == TransportKind.mock) return;
    if (_reconnectAttempts >= 5) {
      lastError = '${lastError ?? '连接失败'}（已达最大重连次数）';
      notifyListeners();
      return;
    }
    _reconnectAttempts++;
    final seconds = (1 << (_reconnectAttempts - 1)).clamp(1, 8);
    statusLine = '连接异常，$seconds 秒后重连（第 $_reconnectAttempts / 5 次）';
    notifyListeners();
    _reconnectTimer = Timer(Duration(seconds: seconds), () async {
      _reconnectTimer = null;
      if (_manualDisconnect || isReady || phase == DevicePhase.connecting) return;
      _log(false, '自动重连：第 $_reconnectAttempts 次');
      await connect(profile);
    });
  }

  void _markReady() {
    _reconnectAttempts = 0;
    if (phase != DevicePhase.handshaking && phase != DevicePhase.connecting) return;
    _handshakeTimer?.cancel();
    _handshakeTimer = null;
    capabilities = _dialect.capabilities;
    phase = DevicePhase.ready;
    statusLine = '${profile.name} · ${profile.firmware.title}';
    machineState = 'Ready';
    _log(false, '握手完成：${profile.firmware.title}${capabilities != null ? ' / 字符计数=${capabilities!.characterCounting}' : ''}');
    _startStatusPolling();
    notifyListeners();
  }

  void _startStatusPolling() {
    _statusTimer?.cancel();
    final family = profile.firmware;
    if (family != FirmwareFamily.grbl && family != FirmwareFamily.raw) return;
    _statusTimer = Timer.periodic(const Duration(milliseconds: 800), (_) async {
      if (_polling || !isReady || _transport == null) return;
      _polling = true;
      try {
        final q = _dialect.realtimeQuery().first;
        await _writeRaw(q, log: false);
      } catch (_) {
      } finally {
        _polling = false;
      }
    });
  }

  Future<void> disconnect({bool keepReconnect = false}) async {
    if (!keepReconnect) {
      _manualDisconnect = true;
      _reconnectTimer?.cancel();
      _reconnectTimer = null;
    }
    _handshakeTimer?.cancel();
    _handshakeTimer = null;
    _statusTimer?.cancel();
    _statusTimer = null;
    _streamer?.abort('连接断开');
    _streamer = null;
    await _sub?.cancel();
    _sub = null;
    try {
      await _transport?.close();
    } catch (_) {}
    _transport = null;
    _rxBuffer = '';
    if (phase != DevicePhase.disconnected) {
      _log(false, '已断开');
    }
    phase = DevicePhase.disconnected;
    statusLine = '未连接';
    machineState = '—';
    notifyListeners();
  }

  void _onBytes(Uint8List data) {
    final text = utf8.decode(data, allowMalformed: true);
    _rxBuffer = (_rxBuffer ?? '') + text;
    while (true) {
      final s = _rxBuffer!;
      var idx = -1;
      for (var i = 0; i < s.length; i++) {
        if (s.codeUnitAt(i) == 10 || s.codeUnitAt(i) == 13) {
          idx = i;
          break;
        }
      }
      if (idx < 0) break;
      final line = s.substring(0, idx);
      var cut = idx + 1;
      if (s.codeUnitAt(idx) == 13 && cut < s.length && s.codeUnitAt(cut) == 10) cut++;
      _rxBuffer = s.substring(cut);
      final trimmed = line.trim();
      if (trimmed.isNotEmpty) _onLine(trimmed);
    }
  }

  void _onLine(String line) {
    _log(false, line);
    final event = _dialect.parseLine(line);
    switch (event.kind) {
      case DeviceEventKind.ack:
        _handleAck();
      case DeviceEventKind.error:
        lastError = event.code != null
            ? '错误 ${event.code}: ${_dialect.errorHint(event.code!) ?? line}'
            : line;
        if (phase == DevicePhase.handshaking) {
          notifyListeners();
          return;
        }
        if (_streamer != null && _streamer!.isRunning) {
          _streamer!.onDeviceError(lastError!);
        }
        phase = DevicePhase.error;
        statusLine = lastError!;
      case DeviceEventKind.alarm:
        lastError = event.code != null ? 'ALARM:${event.code}' : line;
        _streamer?.onDeviceError(lastError!);
        phase = DevicePhase.error;
        machineState = 'Alarm';
        statusLine = lastError!;
      case DeviceEventKind.status:
        machineState = event.state ?? machineState;
        posX = event.x ?? posX;
        posY = event.y ?? posY;
        posZ = event.z ?? posZ;
        statusLine = '${event.state ?? ''} · X ${posX.toStringAsFixed(2)}  Y ${posY.toStringAsFixed(2)}';
        if (phase == DevicePhase.handshaking) {
          _markReady();
        }
      case DeviceEventKind.info:
        if (phase == DevicePhase.handshaking) _markReady();
      case DeviceEventKind.resend:
        retries++;
        _log(false, '固件请求重发：第 ${event.line} 行');
        _streamer?.onDeviceResend(event.line);
      case DeviceEventKind.sensor:
        statusLine = event.state == 'ready' ? '纸张就绪' : '纸张状态：${event.state}';
      case DeviceEventKind.raw:
        if (phase == DevicePhase.handshaking) _markReady();
    }
    notifyListeners();
  }

  void _handleAck() {
    if (_pendingSends.isNotEmpty) {
      lastRttMs = DateTime.now().difference(_pendingSends.removeAt(0)).inMicroseconds / 1000.0;
    } else {
      lastRttMs = 0;
    }
    if (phase == DevicePhase.handshaking) {
      _markReady();
    }
    _ackTimestamps.add(DateTime.now());
    if (_ackTimestamps.length > 80) _ackTimestamps.removeAt(0);
    final s = _streamer;
    if (s != null && s.isRunning) {
      s.onDeviceAck();
    }
  }

  Future<void> _writeRaw(String text, {bool log = true}) async {
    final t = _transport;
    if (t == null || !t.isOpen) throw const TransportException('未连接');
    if (log) _log(true, text.replaceAll('\r', '').replaceAll('\n', '⏎'));
    await t.write(Uint8List.fromList(utf8.encode(text)));
  }

  Future<void> sendRaw(String text) async {
    if (_transport == null || !(_transport?.isOpen ?? false)) {
      _log(false, '未连接，无法发送');
      notifyListeners();
      return;
    }
    final lines = text.split(RegExp(r'\r?\n')).where((e) => e.trim().isNotEmpty);
    for (final l in lines) {
      try {
        await _writeRaw('${l.trim()}${_dialect.lineEnding}');
      } catch (e) {
        lastError = '$e';
        _log(false, '发送失败：$e');
      }
    }
    notifyListeners();
  }

  Future<void> sendRealtime(String byte) async {
    if (_transport == null) return;
    try {
      await _writeRaw(byte, log: false);
    } catch (_) {}
  }

  Future<void> jog(double dx, double dy) async {
    final p = profile;
    switch (p.firmware) {
      case FirmwareFamily.grbl:
        await sendRaw('\$J=G91 G21 X${fmt3(dx)} Y${fmt3(dy)} F${p.jogFeed.round()}');
      case FirmwareFamily.marlin:
      case FirmwareFamily.kat:
      case FirmwareFamily.raw:
        await sendRaw('G91\nG0 X${fmt3(dx)} Y${fmt3(dy)} F${p.jogFeed.round()}\nG90');
      case FirmwareFamily.ebb:
        final stepsX = (dx * 100).round();
        final stepsY = (dy * 100).round();
        final maxSteps = stepsX.abs() > stepsY.abs() ? stepsX.abs() : stepsY.abs();
        final v = (p.jogFeed / 60 * 100).clamp(1, 25000).toDouble();
        final dur = (maxSteps / v * 1000).round().clamp(1, 0x7fffffff).toInt();
        await sendRaw('XM,$dur,$stepsX,$stepsY');
    }
  }

  Future<void> home() async {
    await sendRaw('G90\nG0 X0 Y0 F${profile.jogFeed.round()}');
  }

  Future<void> setOrigin() async {
    await sendRaw('G92 X0 Y0');
  }

  Future<void> applySettings() async {
    final lines = _dialect.applySettings(profile);
    if (lines.isEmpty) {
      _log(false, '当前方言没有需要同步的设置');
      notifyListeners();
      return;
    }
    for (final l in lines) {
      await sendRaw(l);
    }
  }

  Future<void> penTest(bool down) async {
    final p = profile;
    switch (p.firmware) {
      case FirmwareFamily.grbl:
        await sendRaw(down ? 'M3 S${p.laserPower}' : 'M5');
      case FirmwareFamily.marlin:
      case FirmwareFamily.kat:
        await sendRaw('M280 P0 S${(down ? p.pen.downValue : p.pen.upValue).round()}');
      case FirmwareFamily.ebb:
        await sendRaw('SP,${down ? 0 : 1},${(down ? p.pen.dwellDownMs : p.pen.dwellUpMs).round()}');
      case FirmwareFamily.raw:
        await sendRaw(down ? 'M3 S${p.laserPower}' : 'M5');
    }
  }

  void startJob(Toolpath path) {
    if (!isReady) {
      lastError = '设备未就绪';
      notifyListeners();
      return;
    }
    final lines = _dialect.compileToolpath(path, profile);
    jobLines
      ..clear()
      ..addAll(lines);
    jobTotal = lines.length;
    jobAcked = 0;
    jobFinished = false;
    lastError = null;
    retries = 0;
    _pendingSends.clear();
    _reconnectAttempts = 0;
    phase = DevicePhase.running;
    _jobStart = DateTime.now();
    final mode = _dialect.capabilities.characterCounting
        ? StreamMode.characterCounting
        : (profile.firmware == FirmwareFamily.raw
            ? StreamMode.timed
            : StreamMode.lineAck);
    _streamer?.abort('新作业开始');
    final s = JobStreamer(
      lines: lines,
      mode: mode,
      send: (text, line) {
        _pendingSends.add(DateTime.now());
        if (_pendingSends.length > 256) _pendingSends.removeAt(0);
        _writeRaw('$text${_dialect.lineEnding}', log: false).catchError((Object e) {
          _log(false, '发送失败：$e');
          lastError = '$e';
          phase = DevicePhase.error;
          notifyListeners();
        });
      },
      onStats: (stats) {
        jobAcked = stats.acked;
        budget = stats.budget;
        notifyListeners();
      },
      onAck: (_) {
        // Progress updates flow through onStats.
      },
      onError: (reason) {
        lastError = reason;
        if (phase != DevicePhase.error) phase = DevicePhase.error;
        notifyListeners();
      },
      onDone: () {
        jobFinished = true;
        jobAcked = jobTotal;
        lastJobDuration = _jobStart == null ? null : DateTime.now().difference(_jobStart!);
        phase = DevicePhase.ready;
        _log(false, '作业完成：$jobAcked / $jobTotal 行，用时 ${lastJobDuration?.inMilliseconds ?? 0} ms');
        notifyListeners();
      },
    );
    _streamer = s;
    _log(false, '开始作业：$jobTotal 行，流控 ${mode.name}');
    s.start();
    notifyListeners();
  }

  void pauseJob() {
    final s = _streamer;
    if (s == null || !s.isRunning) return;
    s.pause();
    phase = DevicePhase.paused;
    if (profile.firmware == FirmwareFamily.grbl) {
      sendRealtime('!');
    }
    _log(false, '已请求暂停');
    notifyListeners();
  }

  void resumeJob() {
    final s = _streamer;
    if (s == null) return;
    s.resume();
    phase = DevicePhase.running;
    if (profile.firmware == FirmwareFamily.grbl) {
      sendRealtime('~');
    }
    _log(false, '继续作业');
    notifyListeners();
  }

  /// 全局急停：立即中止本地作业队列并向固件发送停机指令；不再自动重连。
  Future<void> emergencyStop() async {
    _manualDisconnect = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _handshakeTimer?.cancel();
    _handshakeTimer = null;
    _streamer?.abort('急停');
    _streamer = null;
    final t = _transport;
    if (t != null && t.isOpen) {
      for (final raw in _dialect.emergencyStopLines(profile)) {
        try {
          final data = raw.length == 1 ? raw : '$raw${_dialect.lineEnding}';
          await t.write(Uint8List.fromList(utf8.encode(data)));
        } catch (_) {}
      }
    }
    lastError = '已急停';
    statusLine = '已急停';
    machineState = '急停';
    phase = DevicePhase.error;
    _log(false, '急停');
    notifyListeners();
  }

  void stopJob() {
    final s = _streamer;
    if (s == null) return;
    s.abort('用户停止作业');
    _streamer = null;
    phase = DevicePhase.ready;
    _log(false, '作业已停止（已确认 $jobAcked / $jobTotal 行）');
    notifyListeners();
  }

  @override
  void dispose() {
    _manualDisconnect = true;
    _reconnectTimer?.cancel();
    _handshakeTimer?.cancel();
    _statusTimer?.cancel();
    _sub?.cancel();
    _transport?.close();
    super.dispose();
  }
}

import 'dart:async';
import 'dart:collection';

import 'machine_models.dart';

enum StreamMode { lineAck, characterCounting, timed }

class JobStats {
  final int total;
  final int sent;
  final int acked;
  final int budget;
  final bool running;
  const JobStats({
    required this.total,
    required this.sent,
    required this.acked,
    required this.budget,
    required this.running,
  });
  double get progress => total == 0 ? 0 : acked / total;
}

/// Streams compiled [CommandLine]s with per-firmware flow control.
///
/// * [StreamMode.lineAck] — one line in flight, wait for `ok` (Marlin / K_AT).
/// * [StreamMode.characterCounting] — GRBL 1.1 RX-budget window (127 bytes).
/// * [StreamMode.timed] — fixed interval, no acks (raw / unknown boards).
class JobStreamer {
  final List<CommandLine> lines;
  final StreamMode mode;
  final void Function(String text, CommandLine line) send;
  final void Function(JobStats stats)? onStats;
  final void Function(int index)? onAck;
  final void Function(String reason)? onError;
  final void Function()? onDone;

  final Queue<CommandLine> _inFlight = Queue<CommandLine>();
  int _next = 0;
  int _acked = 0;
  int _budget = 127;
  bool _running = false;
  bool _paused = false;
  bool _aborted = false;
  Timer? _timer;
  static const int rxBudget = 127;
  static const Duration timedInterval = Duration(milliseconds: 18);

  JobStreamer({
    required this.lines,
    required this.mode,
    required this.send,
    this.onStats,
    this.onAck,
    this.onError,
    this.onDone,
  });

  bool get isRunning => _running;
  bool get isPaused => _paused;
  bool get isDone => _acked >= lines.length;
  int get acked => _acked;
  int get total => lines.length;
  int get budget => _budget;
  int get inFlightBytes => _inFlight.fold(0, (s, l) => s + l.byteLength);

  JobStats get stats => JobStats(
        total: lines.length,
        sent: _next,
        acked: _acked,
        budget: _budget,
        running: _running,
      );

  void start() {
    if (_running) return;
    if (lines.isEmpty) {
      onDone?.call();
      return;
    }
    _running = true;
    _emitStats();
    if (mode == StreamMode.timed) {
      _timer = Timer.periodic(timedInterval, (_) => _tickTimed());
    }
    _pump();
  }

  void pause() {
    _paused = true;
    _emitStats();
  }

  void resume() {
    _paused = false;
    _pump();
    _emitStats();
  }

  void abort([String reason = '用户中止']) {
    _aborted = true;
    _running = false;
    _paused = false;
    _timer?.cancel();
    _timer = null;
    _inFlight.clear();
    _emitStats();
    onError?.call(reason);
  }

  void _pump() {
    if (!_running || _paused || _aborted) return;
    switch (mode) {
      case StreamMode.lineAck:
        if (_inFlight.isEmpty && _next < lines.length) {
          final line = lines[_next++];
          _inFlight.add(line);
          _sendLine(line);
        }
      case StreamMode.characterCounting:
        while (_next < lines.length) {
          final line = lines[_next];
          if (line.byteLength > _budget) break;
          _budget -= line.byteLength;
          _inFlight.add(line);
          _sendLine(lines[_next++]);
        }
      case StreamMode.timed:
        // Timer drives sending.
        break;
    }
    _emitStats();
  }

  void _tickTimed() {
    if (!_running || _paused || _aborted) return;
    if (_next < lines.length) {
      final line = lines[_next++];
      _sendLine(line);
      _acked = line.index + 1;
      onAck?.call(line.index);
      _finishIfDone();
      _emitStats();
    } else {
      _finishIfDone();
    }
  }

  void _sendLine(CommandLine line) {
    try {
      send(line.text, line);
    } catch (e) {
      _running = false;
      onError?.call('发送失败：$e');
    }
  }

  /// Called by the device service when the firmware replies `ok` / `OK`.
  void onDeviceAck() {
    if (!_running || _aborted) return;
    switch (mode) {
      case StreamMode.characterCounting:
        if (_inFlight.isEmpty) return;
        final line = _inFlight.removeFirst();
        _budget += line.byteLength;
        if (_budget > rxBudget) _budget = rxBudget;
        _acked = line.index + 1;
        onAck?.call(line.index);
        _pump();
      case StreamMode.lineAck:
        if (_inFlight.isEmpty) return;
        final line = _inFlight.removeFirst();
        _acked = line.index + 1;
        onAck?.call(line.index);
        _pump();
      case StreamMode.timed:
        // No acks expected.
        break;
    }
    _finishIfDone();
    _emitStats();
  }

  void onDeviceError(String text) {
    if (!_running) return;
    _running = false;
    _timer?.cancel();
    _timer = null;
    onError?.call(text);
    _emitStats();
  }

  /// Marlin `Resend: N` — rewind to line N (1-based in Marlin) and resend.
  void onDeviceResend(int? lineNumber) {
    if (!_running || lineNumber == null) return;
    final target = (lineNumber - 1).clamp(0, lines.length - 1).toInt();
    _inFlight.clear();
    _next = target;
    _acked = target;
    _budget = rxBudget;
    if (mode == StreamMode.characterCounting) {
      _pump();
    } else {
      _pump();
    }
    _emitStats();
  }

  void _finishIfDone() {
    if (_acked >= lines.length && _running) {
      _running = false;
      _timer?.cancel();
      _timer = null;
      _emitStats();
      onDone?.call();
    }
  }

  void _emitStats() => onStats?.call(stats);
}

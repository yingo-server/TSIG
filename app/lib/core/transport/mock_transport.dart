import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import '../protocol/machine_models.dart';
import 'transport.dart';

/// In-memory firmware simulator. Replies to the common GRBL/Marlin/K_AT/EBB
/// commands so the whole app (and tests) can run without hardware.
class MockTransport implements Transport {
  final StreamController<Uint8List> _out = StreamController<Uint8List>.broadcast();
  final List<Timer> _timers = [];
  final StringBuffer _rxLine = StringBuffer();
  int _budgetLines = 0;
  FirmwareFamily _family = FirmwareFamily.grbl;
  bool _open = false;
  bool _bannerSent = false;
  int _statusTicks = 0;
  double _x = 0, _y = 0, _z = 0;

  @override
  String get label => 'Mock ${_family.title}';

  @override
  bool get isOpen => _open;

  @override
  Stream<Uint8List> get bytes => _out.stream;

  @override
  Future<void> open(TransportConfig config) async {
    _family = config.firmware;
    _open = true;
    _x = 0;
    _y = 0;
    _z = 0;
    _bannerSent = false;
    _budgetLines = 0;
    // Send the startup banner shortly after open, like a real board.
    _later(80, () {
      if (!_open || _bannerSent) return;
      _bannerSent = true;
      switch (_family) {
        case FirmwareFamily.grbl:
        case FirmwareFamily.raw:
          _emit("Grbl 1.1h ['\$' for help]");
        case FirmwareFamily.marlin:
          _emit('start');
        case FirmwareFamily.kat:
          _emit('start');
        case FirmwareFamily.ebb:
          _emit('EBB Version 2.5.0');
      }
    });
  }

  @override
  Future<void> write(Uint8List data) async {
    if (!_open) throw const TransportException('Mock transport 未打开');
    final text = utf8.decode(data, allowMalformed: true);
    for (var i = 0; i < text.length; i++) {
      final ch = text[i];
      if (ch == '\n' || ch == '\r') {
        final line = _rxLine.toString();
        _rxLine.clear();
        if (line.isNotEmpty) {
          _handleLine(line);
        }
      } else if (ch == '?') {
        // GRBL realtime status query (not newline-terminated).
        _replyStatus();
      } else if (ch == '!') {
        _emit('<Hold:0|MPos:${_x.toStringAsFixed(3)},${_y.toStringAsFixed(3)},0.000>');
      } else if (ch == '~') {
        _emit('<Run|MPos:${_x.toStringAsFixed(3)},${_y.toStringAsFixed(3)},0.000>');
      } else if (ch == '\x18') {
        _emit('Grbl 1.1h [reset]');
      } else {
        _rxLine.write(ch);
      }
    }
  }

  void _handleLine(String raw) {
    final line = raw.trim();
    if (line.isEmpty) return;
    final lower = line.toLowerCase();
    final delay = 4 + (line.length % 5);

    if (line == '\$\$') {
      _later(delay, () {
        for (final s in const [
          '\$0=10',
          '\$1=25',
          '\$2=0',
          '\$6=0',
          '\$30=1000',
          '\$31=0',
          '\$32=0',
          '\$83=0',
        ]) {
          _emit(s);
        }
        _emit('ok');
      });
      return;
    }
    if (lower == 'm115') {
      _later(delay, () {
        if (_family == FirmwareFamily.kat) {
          _emit('FIRMWARE_NAME:Marlin 2.1.2 K_AT');
        } else {
          _emit('FIRMWARE_NAME:Marlin 2.1.2 (Mock)');
        }
        _emit('echo:Steps per unit: M92 X100.00 Y100.00');
        _emit('ok');
      });
      return;
    }
    if (line == 'V') {
      _later(delay, () {
        _emit('EBB Version 2.5.0 (Mock)');
        _emit('OK');
      });
      return;
    }
    if (line.toUpperCase() == 'QS') {
      _later(delay, () => _emit('QS:25,0,0,0,0,0,0,0'));
      return;
    }
    if (line.startsWith('XM,') || line.startsWith('SP,') || line.startsWith('SC,')) {
      _later(delay, () {
        if (_family == FirmwareFamily.kat && line.startsWith('SC,')) {
          _emit('Error: unsupported');
          return;
        }
        _emit('OK');
      });
      return;
    }
    if (line == 'INJECT_ALARM') {
      _later(delay, () {
        _emit('ALARM:1');
      });
      return;
    }
    if (line == 'ERROR') {
      _later(delay, () => _emit('error:20'));
      return;
    }
    if (line == '?') {
      _replyStatus();
      return;
    }
    // Track coordinates for status reports and EBB/GRBL.
    final m = RegExp(r'(?:X|Y)(-?\d+(?:\.\d+)?)').allMatches(line).toList();
    if (m.length >= 2) {
      _x = double.tryParse(m[0].group(1) ?? '') ?? _x;
      _y = double.tryParse(m[1].group(1) ?? '') ?? _y;
    }
    if (lower.startsWith('g4')) {
      // Dwell — delay the ack a little.
      final p = RegExp(r'P(\d+(?:\.\d+)?)').firstMatch(line);
      final val = double.tryParse(p?.group(1) ?? '0') ?? 0;
      final seconds = _family == FirmwareFamily.grbl ? val : val / 1000.0;
      _later((seconds * 1000).clamp(10, 600).round(), () => _emit('ok'));
      return;
    }
    if (line.startsWith('M3') || line.startsWith('M5')) {
      _later(delay, () => _emit('ok'));
      return;
    }
    _later(delay, () {
      switch (_family) {
        case FirmwareFamily.grbl:
        case FirmwareFamily.raw:
        case FirmwareFamily.marlin:
        case FirmwareFamily.kat:
          _emit('ok');
        case FirmwareFamily.ebb:
          _emit('OK');
      }
    });
  }

  void _replyStatus() {
    _statusTicks++;
    final state = _statusTicks % 7 == 0 ? 'Run' : 'Idle';
    final line =
        '<$state|MPos:${_x.toStringAsFixed(3)},${_y.toStringAsFixed(3)},${_z.toStringAsFixed(3)}|FS:0,0>';
    _later(6, () => _emit(line));
  }

  void _emit(String line) {
    if (!_open) return;
    _out.add(Uint8List.fromList(utf8.encode('$line\n')));
  }

  void _later(int ms, void Function() fn) {
    final t = Timer(Duration(milliseconds: ms), () {
      _timers.removeWhere((x) => !x.isActive);
      if (_open) fn();
    });
    _timers.add(t);
  }

  @override
  Future<void> close() async {
    _open = false;
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
  }
}

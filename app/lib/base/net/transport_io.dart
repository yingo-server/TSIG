import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_libserialport/flutter_libserialport.dart' as lsp;

import '../../kernel/contracts.dart';
import 'transport_android.dart';

class TcpTransport implements Transport {
  Socket? _socket;
  final StreamController<Uint8List> _out = StreamController<Uint8List>.broadcast();
  bool _open = false;
  String _label = 'TCP';

  @override
  String get label => _label;

  @override
  bool get isOpen => _open;

  @override
  Stream<Uint8List> get bytes => _out.stream;

  @override
  Future<void> open(TransportConfig config) async {
    _label = 'tcp://${config.host}:${config.port}';
    try {
      final socket = await Socket.connect(
        config.host,
        config.port,
        timeout: const Duration(seconds: 4),
      );
      try {
        socket.setOption(SocketOption.tcpNoDelay, true);
      } catch (_) {}
      _socket = socket;
      _open = true;
      socket.listen(
        (data) => _out.add(Uint8List.fromList(data)),
        onError: (Object e) => _out.addError(TransportException('TCP 错误：$e')),
        onDone: () {
          _open = false;
        },
        cancelOnError: false,
      );
    } on SocketException catch (e) {
      throw TransportException('TCP 连接失败：${e.message}');
    } catch (e) {
      throw TransportException('TCP 连接失败：$e');
    }
  }

  @override
  Future<void> write(Uint8List data) async {
    final s = _socket;
    if (!_open || s == null) throw const TransportException('TCP 未连接');
    s.add(data);
    await s.flush();
  }

  @override
  Future<void> close() async {
    _open = false;
    try {
      await _socket?.close();
    } catch (_) {}
    _socket = null;
  }
}

class SerialTransport implements Transport {
  lsp.SerialPort? _port;
  lsp.SerialPortReader? _reader;
  final StreamController<Uint8List> _out = StreamController<Uint8List>.broadcast();
  bool _open = false;
  String _label = 'Serial';

  @override
  String get label => _label;

  @override
  bool get isOpen => _open;

  @override
  Stream<Uint8List> get bytes => _out.stream;

  @override
  Future<void> open(TransportConfig config) async {
    final name = config.serialPort;
    if (name.isEmpty) {
      throw const TransportException('请选择串口');
    }
    _label = '$name @ ${config.baud} 8N1';
    try {
      final port = lsp.SerialPort(name);
      final cfg = port.config;
      cfg.baudRate = config.baud;
      cfg.bits = 8;
      cfg.parity = lsp.SerialPortParity.none;
      cfg.stopBits = 1;
      port.config = cfg;
      if (!port.openReadWrite()) {
        throw TransportException('无法打开串口 $name');
      }
      _port = port;
      _open = true;
      final reader = lsp.SerialPortReader(port);
      _reader = reader;
      reader.stream.listen(
        (data) => _out.add(Uint8List.fromList(data)),
        onError: (Object e) => _out.addError(TransportException('串口错误：$e')),
        onDone: () {
          _open = false;
        },
        cancelOnError: false,
      );
    } catch (e) {
      if (e is TransportException) rethrow;
      throw TransportException('串口打开失败：$e');
    }
  }

  @override
  Future<void> write(Uint8List data) async {
    final p = _port;
    if (!_open || p == null) throw const TransportException('串口未连接');
    final n = p.write(data, timeout: 1000);
    if (n < 0) throw const TransportException('串口写入失败');
  }

  @override
  Future<void> close() async {
    _open = false;
    try {
      _reader?.close();
    } catch (_) {}
    try {
      _port?.close();
    } catch (_) {}
    _reader = null;
    _port = null;
  }
}

Transport createPlatformTransport(TransportKind kind) {
  switch (kind) {
    case TransportKind.tcp:
      return TcpTransport();
    case TransportKind.serial:
      if (Platform.isAndroid) return AndroidUsbSerialTransport();
      return SerialTransport();
    case TransportKind.mock:
    case TransportKind.websocket:
      throw TransportException('平台分发错误：${kind.name}');
  }
}

Future<List<String>> listSerialPorts() async {
  if (Platform.isAndroid) return listAndroidUsbSerialPorts();
  try {
    return lsp.SerialPort.availablePorts;
  } catch (_) {
    return const [];
  }
}

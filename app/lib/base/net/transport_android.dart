/// L1 底座 · Android USB 串口传输（usb_serial 插件，含运行时 USB 权限请求）。
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:usb_serial/usb_serial.dart' as usb;

import '../../kernel/contracts.dart';

/// 列出 Android USB 串口设备：`deviceId|productName (vid:pid)`。
Future<List<String>> listAndroidUsbSerialPorts() async {
  try {
    final devices = await usb.UsbSerial.listDevices();
    return [
      for (final d in devices)
        '${d.deviceId}|${_usbLabel(d)}',
    ];
  } catch (_) {
    return const [];
  }
}

String _usbLabel(usb.UsbDevice d) {
  final name = d.productName ?? d.manufacturerName ?? d.deviceName;
  final vid = d.vid?.toRadixString(16).padLeft(4, '0') ?? '----';
  final pid = d.pid?.toRadixString(16).padLeft(4, '0') ?? '----';
  return '$name ($vid:$pid)';
}

/// 传输实现：打开 USB 设备（系统权限弹窗由插件触发）、设置波特率并收发。
class AndroidUsbSerialTransport implements Transport {
  usb.UsbPort? _port;
  StreamSubscription<Uint8List>? _sub;
  final StreamController<Uint8List> _out = StreamController<Uint8List>.broadcast();
  bool _open = false;
  String _label = 'USB Serial (Android)';

  @override
  String get label => _label;

  @override
  bool get isOpen => _open;

  @override
  Stream<Uint8List> get bytes => _out.stream;

  @override
  Future<void> open(TransportConfig config) async {
    final devices = await usb.UsbSerial.listDevices();
    if (devices.isEmpty) {
      throw const TransportException('未发现 USB 串口设备，请检查 OTG 线与设备供电');
    }
    usb.UsbDevice? device;
    final wanted = int.tryParse(config.serialPort.split('|').first);
    for (final d in devices) {
      if (wanted != null && d.deviceId == wanted) {
        device = d;
        break;
      }
    }
    if (device == null) {
      final nameQuery = config.serialPort.split('|').first.trim();
      if (nameQuery.isNotEmpty) {
        for (final d in devices) {
          if ((d.productName ?? '').contains(nameQuery) ||
              (d.manufacturerName ?? '').contains(nameQuery)) {
            device = d;
            break;
          }
        }
      }
    }
    device ??= devices.first;
    _label = _labelOf(device);

    usb.UsbPort? port;
    try {
      port = await device.create();
      if (port == null) {
        throw const TransportException('无法创建 USB 串口实例（设备无匹配驱动或缺少权限）');
      }
      final ok = await port.open();
      if (!ok) {
        throw const TransportException('打开 USB 串口失败：可能用户拒绝了 USB 权限');
      }
      await port.setDTR(true);
      await port.setRTS(true);
      await port.setPortParameters(
        config.baud,
        usb.UsbPort.DATABITS_8,
        usb.UsbPort.STOPBITS_1,
        usb.UsbPort.PARITY_NONE,
      );
      _port = port;
      _open = true;
      final stream = port.inputStream;
      if (stream == null) {
        throw const TransportException('USB 串口输入流不可用');
      }
      _sub = stream.listen(
        (data) => _out.add(data),
        onError: (Object e) => _out.addError(TransportException('USB 读取错误：$e')),
        onDone: () {
          _open = false;
        },
      );
    } catch (e) {
      try {
        await port?.close();
      } catch (_) {}
      _open = false;
      if (e is TransportException) rethrow;
      throw TransportException('USB 串口打开失败：$e');
    }
  }

  String _labelOf(usb.UsbDevice d) => '${_usbLabel(d)} · ${d.deviceId}';

  @override
  Future<void> write(Uint8List data) async {
    final port = _port;
    if (!_open || port == null) {
      throw const TransportException('USB 串口未打开');
    }
    await port.write(data);
  }

  @override
  Future<void> close() async {
    _open = false;
    await _sub?.cancel();
    _sub = null;
    try {
      await _port?.close();
    } catch (_) {}
    _port = null;
  }
}

/// 调试辅助：把 USB 设备信息生成一行描述（不用于协议本身）。
String describeUsbDevice(usb.UsbDevice d) => utf8.decode(utf8.encode(_usbLabel(d)));

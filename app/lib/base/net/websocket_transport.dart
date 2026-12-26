import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../../kernel/contracts.dart';

class WebSocketTransport implements Transport {
  WebSocketChannel? _channel;
  final StreamController<Uint8List> _out = StreamController<Uint8List>.broadcast();
  bool _open = false;
  String _label = 'WebSocket';

  @override
  String get label => _label;

  @override
  bool get isOpen => _open;

  @override
  Stream<Uint8List> get bytes => _out.stream;

  @override
  Future<void> open(TransportConfig config) async {
    final url = 'ws://${config.host}:${config.port}${config.wsPath}';
    _label = url;
    try {
      final ch = WebSocketChannel.connect(Uri.parse(url));
      await ch.ready.timeout(const Duration(seconds: 5));
      _channel = ch;
      _open = true;
      ch.stream.listen(
        (data) {
          if (data is String) {
            _out.add(Uint8List.fromList(utf8.encode(data)));
          } else if (data is List<int>) {
            _out.add(Uint8List.fromList(data));
          }
        },
        onError: (Object e) {
          _out.addError(TransportException('WebSocket 错误：$e'));
        },
        onDone: () {
          _open = false;
        },
      );
    } catch (e) {
      throw TransportException('WebSocket 连接失败：$e');
    }
  }

  @override
  Future<void> write(Uint8List data) async {
    final ch = _channel;
    if (!_open || ch == null) throw const TransportException('WebSocket 未连接');
    // Text line protocols prefer text frames; TSIG-OFF would use binary frames.
    try {
      ch.sink.add(utf8.decode(data, allowMalformed: true));
    } catch (_) {
      ch.sink.add(data);
    }
  }

  @override
  Future<void> close() async {
    _open = false;
    try {
      await _channel?.sink.close();
    } catch (_) {}
    _channel = null;
  }
}

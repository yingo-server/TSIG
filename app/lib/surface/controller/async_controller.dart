/// L3 交互层 · 通用异步控制器（加载 / 刷新 / 重试，并发抑制、世代防撕裂）。
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

class AsyncController<T> extends ChangeNotifier {
  final String label;
  final Future<T> Function() loader;
  final bool Function(T value) isEmpty;

  AsyncController({required this.label, required this.loader, required this.isEmpty});

  T? _data;
  String? _error;
  bool _loading = false;
  bool _loadedOk = false;
  bool _empty = false;
  int _generation = 0;
  bool _disposed = false;

  T? get data => _data;
  String? get error => _error;
  bool get isLoading => _loading;
  bool get hasLoaded => _loadedOk;
  bool get isEmptyResult => _loadedOk && _empty;
  String? get softError => _loadedOk ? _error : null;
  bool get isFirstLoading => _data == null && _error == null && !_empty;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> loadIfNeeded() async {
    if (_disposed || _loading || _loadedOk) return;
    await load();
  }

  Future<void> load() async {
    if (_disposed || _loading) return;
    _loading = true;
    _notify();
    final gen = _generation;
    T? value;
    Object? failure;
    try {
      value = await loader();
    } catch (e) {
      failure = e;
    }
    if (_disposed || gen != _generation) return;
    if (failure == null) {
      final v = value as T;
      _data = v;
      _loadedOk = true;
      _empty = isEmpty(v);
      _error = null;
    } else {
      _error = '$failure';
    }
    _loading = false;
    _notify();
  }

  void reset() {
    _generation++;
    _data = null;
    _error = null;
    _loading = false;
    _loadedOk = false;
    _empty = false;
    _notify();
  }
}

/// L0 内核 · 类型化依赖容器与桥注册表。
library;

import 'module.dart';

class KernelDi {
  final Map<Type, Object> _services = {};

  void register<T extends Object>(T instance) {
    _services[T] = instance;
  }

  T resolve<T extends Object>() {
    final s = _services[T];
    if (s == null) {
      throw StateError('KernelDi: 未注册 $T');
    }
    return s as T;
  }

  bool contains<T extends Object>() => _services.containsKey(T);
}

/// 每层注册且仅注册一座桥。
class KernelBridgeRegistry {
  final Map<String, Object> _bridges = {};

  void register(String layerKey, Object bridge) {
    _bridges[layerKey] = bridge;
  }

  T resolve<T extends Object>(String layerKey) {
    final b = _bridges[layerKey];
    if (b == null) {
      throw StateError('KernelBridgeRegistry: 未注册层桥 $layerKey');
    }
    return b as T;
  }

  bool has(String layerKey) => _bridges.containsKey(layerKey);
  Iterable<String> get keys => _bridges.keys;
}

/// L0 内核 · 模块契约、层级与内核上下文。
library;

import 'di.dart';
export 'di.dart' show KernelDi, KernelBridgeRegistry;

/// 模块层级（依赖只能向下：surface → domain → base → kernel）。
enum ModuleLayer {
  kernel('kernel'),
  base('base'),
  domain('domain'),
  surface('surface');

  const ModuleLayer(this.key);
  final String key;

  static ModuleLayer? fromKey(String? key) {
    for (final l in ModuleLayer.values) {
      if (l.key == key) return l;
    }
    return null;
  }
}

/// 模块生命周期状态。
enum ModuleState { registered, registeredOk, starting, ready, failed, stopped }

/// 模块描述符：ID 必须 `<layer>.<name>`，版本与描述必填。
class ModuleDescriptor {
  final String id;
  final ModuleLayer layer;
  final String version;
  final List<String> requires;
  final List<String> provides;
  final String description;

  const ModuleDescriptor({
    required this.id,
    required this.layer,
    required this.version,
    this.requires = const [],
    this.provides = const [],
    required this.description,
  });

  bool get isWellFormed =>
      id.isNotEmpty &&
      version.isNotEmpty &&
      description.isNotEmpty &&
      id.startsWith('${layer.key}.') &&
      id.length > layer.key.length + 1;

  @override
  String toString() => 'ModuleDescriptor($id@$version, layer=${layer.key}, requires=$requires)';
}

/// 内核上下文：模块注册阶段的唯一接线入口。
class KernelContext {
  final KernelDi di;
  final KernelBridgeRegistry bridges;
  final List<String> warnings;

  const KernelContext({required this.di, required this.bridges, required this.warnings});
}

/// 模块契约。
abstract class TsigModule {
  ModuleDescriptor get descriptor;
  Future<void> onRegister(KernelContext context) async {}
  Future<void> onStart() async {}
  Future<void> onStop() async {}
}

class BootReport {
  final List<String> order;
  final List<String> diagnostics;
  const BootReport({required this.order, required this.diagnostics});

  String get summary => diagnostics.join('\n');
}

/// L0 内核 · 引导（拓扑排序、注册、启动、报告）。
library;

import 'di.dart';
import 'module.dart';

class Kernel {
  final List<TsigModule> modules;

  Kernel(this.modules);

  final KernelDi di = KernelDi();
  final KernelBridgeRegistry bridges = KernelBridgeRegistry();

  Future<BootReport> boot() async {
    final byId = <String, TsigModule>{};
    for (final m in modules) {
      if (!m.descriptor.isWellFormed) {
        throw StateError('模块描述符不合法：${m.descriptor}');
      }
      if (byId.containsKey(m.descriptor.id)) {
        throw StateError('模块 ID 重复：${m.descriptor.id}');
      }
      byId[m.descriptor.id] = m;
    }

    // 拓扑排序（requires 先于本模块）；缺依赖或成环直接失败。
    final ordered = <TsigModule>[];
    final visiting = <String>{};
    final visited = <String>{};
    void visit(TsigModule m) {
      final id = m.descriptor.id;
      if (visited.contains(id)) return;
      if (visiting.contains(id)) throw StateError('模块依赖成环：$id');
      visiting.add(id);
      for (final dep in m.descriptor.requires) {
        final d = byId[dep];
        if (d == null) throw StateError('模块 $id 缺少依赖 $dep');
        visit(d);
      }
      visiting.remove(id);
      visited.add(id);
      ordered.add(m);
    }

    for (final m in modules) {
      visit(m);
    }

    final ctx = KernelContext(di: di, bridges: bridges, warnings: []);
    final diagnostics = <String>[];
    // 注册阶段：禁止耗时 IO 的约定由各模块自己遵守。
    for (final m in ordered) {
      await m.onRegister(ctx);
      diagnostics.add('registered ${m.descriptor.id}@${m.descriptor.version}');
    }
    // 启动阶段：按拓扑顺序；失败时回滚已启动的模块。
    final started = <TsigModule>[];
    try {
      for (final m in ordered) {
        await m.onStart();
        started.add(m);
        diagnostics.add('started ${m.descriptor.id}');
      }
    } catch (e) {
      for (final m in started.reversed) {
        try {
          await m.onStop();
        } catch (_) {}
      }
      rethrow;
    }
    return BootReport(order: ordered.map((m) => m.descriptor.id).toList(), diagnostics: diagnostics);
  }

  Future<void> shutdown() async {
    for (final m in modules.reversed) {
      await m.onStop();
    }
  }
}

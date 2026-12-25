/// L2 领域 · 工程仓储：JSON 数组（每项为 v1 编码串）持久化。
library;

import 'dart:convert';

import '../../kernel/contracts.dart';
import 'project_models.dart';

class ProjectRepository {
  static const String storageKey = 'tsig.projects.v1';

  final KeyValueStore kv;
  ProjectRepository({required this.kv});

  Future<List<TsigProject>> loadAll() async {
    final raw = await kv.read(storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final out = <TsigProject>[];
      for (final e in decoded) {
        if (e is String) {
          final p = TsigProject.decode(e);
          if (p != null) out.add(p);
        }
      }
      return out;
    } catch (_) {
      // 损坏的工程库不阻断启动；保留原始值，等待下次成功写入覆盖。
      return const [];
    }
  }

  Future<void> saveAll(List<TsigProject> projects) async {
    await kv.write(storageKey, jsonEncode(projects.map((p) => p.encode()).toList()));
  }

  Future<List<TsigProject>> upsert(TsigProject project) async {
    final all = (await loadAll()).toList();
    all.removeWhere((p) => p.id == project.id);
    all.add(project);
    await saveAll(all);
    return all;
  }

  Future<List<TsigProject>> delete(String id) async {
    final all = (await loadAll()).toList()..removeWhere((p) => p.id == id);
    await saveAll(all);
    return all;
  }
}

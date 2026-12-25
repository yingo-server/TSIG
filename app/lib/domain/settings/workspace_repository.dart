/// L2 领域 · 创作台工作区仓储（文本 / 页面 / 排版 / 机器 / 选中字体）。
library;

import 'dart:convert';

import '../../kernel/contracts.dart';
import '../layout/layout_engine.dart';
import '../protocol/machine_models.dart';

class WorkspaceSnapshot {
  final String text;
  final PageSpec page;
  final TextSpec textSpec;
  final bool optimizeOrder;
  final MachineProfile profile;
  final String selectedFontFile;
  final double drawFeedOverride;
  final double jogFeedOverride;

  const WorkspaceSnapshot({
    required this.text,
    required this.page,
    required this.textSpec,
    required this.optimizeOrder,
    required this.profile,
    this.selectedFontFile = '',
    this.drawFeedOverride = 0,
    this.jogFeedOverride = 0,
  });
}

class WorkspaceRepository {
  static const String storageKey = 'tsig.workspace.v1';
  final KeyValueStore kv;
  WorkspaceRepository({required this.kv});

  Future<WorkspaceSnapshot?> load() async {
    final raw = await kv.read(storageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final j = jsonDecode(raw);
      if (j is! Map) return null;
      final m = Map<String, dynamic>.from(j);
      final profileRaw = m['profile'];
      return WorkspaceSnapshot(
        text: m['text'] as String? ?? '点石成金\nTransmuting Stone into Gold',
        page: m['page'] is Map ? PageSpec.fromJson(Map<String, dynamic>.from(m['page'] as Map)) : const PageSpec(),
        textSpec: m['textSpec'] is Map ? TextSpec.fromJson(Map<String, dynamic>.from(m['textSpec'] as Map)) : const TextSpec(fontSizeMm: 14, lineSpacingMm: 4),
        optimizeOrder: m['optimizeOrder'] as bool? ?? false,
        profile: profileRaw is Map ? MachineProfile.fromJson(Map<String, dynamic>.from(profileRaw)) : const MachineProfile(),
        selectedFontFile: m['selectedFontFile'] as String? ?? '',
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> save({
    required String text,
    required PageSpec page,
    required TextSpec textSpec,
    required bool optimizeOrder,
    required MachineProfile profile,
    required String selectedFontFile,
  }) async {
    await kv.write(
      storageKey,
      jsonEncode({
        'text': text,
        'page': page.toJson(),
        'textSpec': textSpec.toJson(),
        'optimizeOrder': optimizeOrder,
        'profile': profile.toJson(),
        'selectedFontFile': selectedFontFile,
      }),
    );
  }
}

/// L2 领域 · 设置仓储（KV JSON，坏数据宽容回落默认值）。
library;

import 'dart:convert';

import '../../kernel/contracts.dart';
import 'settings_models.dart';

class SettingsRepository {
  static const String storageKey = 'tsig.settings.v1';
  final KeyValueStore kv;
  SettingsRepository({required this.kv});

  Future<TsigSettings> load() async {
    final raw = await kv.read(storageKey);
    if (raw == null || raw.isEmpty) return const TsigSettings();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return TsigSettings.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      // 坏数据回落默认；下次保存覆盖。
    }
    return const TsigSettings();
  }

  Future<void> save(TsigSettings settings) async {
    await kv.write(storageKey, jsonEncode(settings.toJson()));
  }
}

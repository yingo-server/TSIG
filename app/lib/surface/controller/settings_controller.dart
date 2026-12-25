/// L3 交互层 · 设置控制器（唯一写入口，持久化到 domain 仓储）。
library;

import 'package:flutter/foundation.dart';

import '../../domain/settings/settings_models.dart';
import '../../domain/settings/settings_repository.dart';

class SettingsController extends ChangeNotifier {
  final SettingsRepository _repo;
  TsigSettings _settings;
  bool _loaded = false;
  String? _lastError;

  SettingsController({required SettingsRepository repo, TsigSettings initial = const TsigSettings()})
      : _repo = repo,
        _settings = initial;

  TsigSettings get settings => _settings;
  bool get isLoaded => _loaded;
  String? get lastError => _lastError;

  Future<void> load() async {
    try {
      _settings = await _repo.load();
      _lastError = null;
    } catch (e) {
      _lastError = '设置读取失败：$e';
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> update(TsigSettings next) async {
    _settings = next;
    notifyListeners();
    try {
      await _repo.save(next);
      _lastError = null;
    } catch (e) {
      _lastError = '设置保存失败：$e';
      notifyListeners();
    }
  }

  Future<void> setThemeMode(TsigThemeMode mode) => update(_settings.copyWith(themeMode: mode));
  Future<void> setSeed(String id) => update(_settings.copyWith(seedId: id));
  Future<void> setContrast(double v) => update(_settings.copyWith(contrastLevel: v));
  Future<void> setTextScale(double v) => update(_settings.copyWith(textScale: v));
  Future<void> setReduceMotion(bool v) => update(_settings.copyWith(reduceMotion: v));
  Future<void> setAutoSave(bool v) => update(_settings.copyWith(autoSave: v));
}

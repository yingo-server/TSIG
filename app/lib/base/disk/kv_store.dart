/// L1 底座 · 键值存储实现（SharedPreferences / 内存）。
library;

import 'package:shared_preferences/shared_preferences.dart';

import '../../kernel/contracts.dart';

class SharedPreferencesKv implements KeyValueStore {
  final SharedPreferences _prefs;
  SharedPreferencesKv(this._prefs);

  static Future<SharedPreferencesKv> open() async {
    final p = await SharedPreferences.getInstance();
    return SharedPreferencesKv(p);
  }

  @override
  Future<String?> read(String key) async => _prefs.getString(key);

  @override
  Future<void> write(String key, String value) async {
    await _prefs.setString(key, value);
  }

  @override
  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }

  @override
  Future<Set<String>> keys() async => _prefs.getKeys();
}

/// 测试与降级用内存实现。
class MemoryKv implements KeyValueStore {
  final Map<String, String> _data = {};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async {
    _data[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _data.remove(key);
  }

  @override
  Future<Set<String>> keys() async => _data.keys.toSet();
}

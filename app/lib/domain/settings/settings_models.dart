/// L2 领域 · 用户设置模型（纯数据，带宽容解码）。
library;

enum TsigThemeMode { system, light, dark }

extension TsigThemeModeX on TsigThemeMode {
  String get title => switch (this) {
        TsigThemeMode.system => '跟随系统',
        TsigThemeMode.light => '浅色',
        TsigThemeMode.dark => '深色',
      };
}

class TsigSettings {
  final TsigThemeMode themeMode;
  final String seedId;
  final double contrastLevel; // 0 / 0.5 / 1
  final double textScale; // 0.85 .. 1.4
  final bool reduceMotion;
  final bool autoSave;

  const TsigSettings({
    this.themeMode = TsigThemeMode.system,
    this.seedId = 'gold',
    this.contrastLevel = 0,
    this.textScale = 1.0,
    this.reduceMotion = false,
    this.autoSave = true,
  });

  TsigSettings copyWith({
    TsigThemeMode? themeMode,
    String? seedId,
    double? contrastLevel,
    double? textScale,
    bool? reduceMotion,
    bool? autoSave,
  }) =>
      TsigSettings(
        themeMode: themeMode ?? this.themeMode,
        seedId: seedId ?? this.seedId,
        contrastLevel: contrastLevel ?? this.contrastLevel,
        textScale: textScale ?? this.textScale,
        reduceMotion: reduceMotion ?? this.reduceMotion,
        autoSave: autoSave ?? this.autoSave,
      );

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'seedId': seedId,
        'contrastLevel': contrastLevel,
        'textScale': textScale,
        'reduceMotion': reduceMotion,
        'autoSave': autoSave,
      };

  factory TsigSettings.fromJson(Map<String, dynamic> j) {
    final modeName = j['themeMode'];
    final seedRaw = j['seedId'];
    final contrastRaw = j['contrastLevel'];
    final scaleRaw = j['textScale'];
    final reduceRaw = j['reduceMotion'];
    final autoRaw = j['autoSave'];
    return TsigSettings(
      themeMode: modeName is String
          ? TsigThemeMode.values.firstWhere(
              (e) => e.name == modeName,
              orElse: () => TsigThemeMode.system,
            )
          : TsigThemeMode.system,
      seedId: seedRaw is String && const ['gold', 'ink', 'jade', 'cinnabar'].contains(seedRaw)
          ? seedRaw
          : 'gold',
      contrastLevel: contrastRaw is num ? contrastRaw.toDouble().clamp(0.0, 1.0).toDouble() : 0,
      textScale: scaleRaw is num ? scaleRaw.toDouble().clamp(0.85, 1.4).toDouble() : 1.0,
      reduceMotion: reduceRaw is bool ? reduceRaw : false,
      autoSave: autoRaw is bool ? autoRaw : true,
    );
  }
}

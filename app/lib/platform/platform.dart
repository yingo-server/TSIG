/// 平台层 · 平台判定与能力门面（唯一允许读 defaultTargetPlatform 的位置）。
library;

import 'package:flutter/foundation.dart';

enum TsigPlatform { android, ios, linux, macOS, windows, fuchsia, web, unknown }

TsigPlatform detectTsigPlatform() {
  if (kIsWeb) return TsigPlatform.web;
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return TsigPlatform.android;
    case TargetPlatform.iOS:
      return TsigPlatform.ios;
    case TargetPlatform.linux:
      return TsigPlatform.linux;
    case TargetPlatform.macOS:
      return TsigPlatform.macOS;
    case TargetPlatform.windows:
      return TsigPlatform.windows;
    case TargetPlatform.fuchsia:
      return TsigPlatform.fuchsia;
  }
}

extension TsigPlatformX on TsigPlatform {
  bool get isMobile => this == TsigPlatform.android || this == TsigPlatform.ios;
  bool get isDesktop =>
      this == TsigPlatform.linux || this == TsigPlatform.macOS || this == TsigPlatform.windows;
  String get label => switch (this) {
        TsigPlatform.android => 'Android',
        TsigPlatform.ios => 'iOS',
        TsigPlatform.linux => 'Linux',
        TsigPlatform.macOS => 'macOS',
        TsigPlatform.windows => 'Windows',
        TsigPlatform.fuchsia => 'Fuchsia',
        TsigPlatform.web => 'Web',
        TsigPlatform.unknown => '未知平台',
      };
}

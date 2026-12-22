/// Tone roles built exclusively from MD3E [ColorScheme] roles.
///
/// Material 3 exposes primary / secondary / tertiary / error. TSIG maps its
/// semantic tones onto those roles so every surface, badge and state colour
/// follows the MD3E dynamic colour scheme (and its light/dark contrast pair).
library;

import 'package:material_ui/material_ui.dart';

enum TsigTone { neutral, primary, secondary, tertiary, success, warning, info, danger }

class TsigToneRoles {
  final Color accent;
  final Color onAccent;
  final Color container;
  final Color onContainer;
  final Color surfaceTint;

  const TsigToneRoles({
    required this.accent,
    required this.onAccent,
    required this.container,
    required this.onContainer,
    required this.surfaceTint,
  });
}

abstract final class TsigTones {
  static TsigToneRoles of(BuildContext context, TsigTone tone) {
    final scheme = Theme.of(context).colorScheme;
    switch (tone) {
      case TsigTone.primary:
        return TsigToneRoles(
          accent: scheme.primary,
          onAccent: scheme.onPrimary,
          container: scheme.primaryContainer,
          onContainer: scheme.onPrimaryContainer,
          surfaceTint: scheme.primary,
        );
      case TsigTone.secondary:
        return TsigToneRoles(
          accent: scheme.secondary,
          onAccent: scheme.onSecondary,
          container: scheme.secondaryContainer,
          onContainer: scheme.onSecondaryContainer,
          surfaceTint: scheme.secondary,
        );
      case TsigTone.tertiary:
        return TsigToneRoles(
          accent: scheme.tertiary,
          onAccent: scheme.onTertiary,
          container: scheme.tertiaryContainer,
          onContainer: scheme.onTertiaryContainer,
          surfaceTint: scheme.tertiary,
        );
      case TsigTone.success:
        return TsigToneRoles(
          accent: scheme.tertiary,
          onAccent: scheme.onTertiary,
          container: scheme.tertiaryContainer,
          onContainer: scheme.onTertiaryContainer,
          surfaceTint: scheme.tertiary,
        );
      case TsigTone.warning:
        return TsigToneRoles(
          accent: scheme.secondary,
          onAccent: scheme.onSecondary,
          container: scheme.secondaryContainer,
          onContainer: scheme.onSecondaryContainer,
          surfaceTint: scheme.secondary,
        );
      case TsigTone.info:
        return TsigToneRoles(
          accent: scheme.primary,
          onAccent: scheme.onPrimary,
          container: scheme.primaryContainer,
          onContainer: scheme.onPrimaryContainer,
          surfaceTint: scheme.primary,
        );
      case TsigTone.danger:
        return TsigToneRoles(
          accent: scheme.error,
          onAccent: scheme.onError,
          container: scheme.errorContainer,
          onContainer: scheme.onErrorContainer,
          surfaceTint: scheme.error,
        );
      case TsigTone.neutral:
        return TsigToneRoles(
          accent: scheme.onSurfaceVariant,
          onAccent: scheme.surface,
          container: scheme.surfaceContainerHighest,
          onContainer: scheme.onSurface,
          surfaceTint: scheme.surfaceTint,
        );
    }
  }

  static Color container(BuildContext context, TsigTone tone) => of(context, tone).container;
  static Color onContainer(BuildContext context, TsigTone tone) => of(context, tone).onContainer;
  static Color accent(BuildContext context, TsigTone tone) => of(context, tone).accent;
  static Color onAccent(BuildContext context, TsigTone tone) => of(context, tone).onAccent;
}

/// Elevation-style surface levels expressed through MD3E surface containers.
enum TsigSurfaceLevel { lowest, low, base, high, highest }

extension TsigSurfaceLevelX on TsigSurfaceLevel {
  Color color(ColorScheme scheme) {
    switch (this) {
      case TsigSurfaceLevel.lowest:
        return scheme.surfaceContainerLowest;
      case TsigSurfaceLevel.low:
        return scheme.surfaceContainerLow;
      case TsigSurfaceLevel.base:
        return scheme.surfaceContainer;
      case TsigSurfaceLevel.high:
        return scheme.surfaceContainerHigh;
      case TsigSurfaceLevel.highest:
        return scheme.surfaceContainerHighest;
    }
  }

  Color onColor(ColorScheme scheme) => scheme.onSurface;
}

/// Semantic state label derived from the same tones.
enum TsigState { idle, running, success, warning, error, offline }

extension TsigStateX on TsigState {
  TsigTone get tone {
    switch (this) {
      case TsigState.idle:
      case TsigState.offline:
        return TsigTone.neutral;
      case TsigState.running:
        return TsigTone.info;
      case TsigState.success:
        return TsigTone.success;
      case TsigState.warning:
        return TsigTone.warning;
      case TsigState.error:
        return TsigTone.danger;
    }
  }

  String get labelZh {
    switch (this) {
      case TsigState.idle:
        return '空闲';
      case TsigState.running:
        return '运行中';
      case TsigState.success:
        return '已完成';
      case TsigState.warning:
        return '需注意';
      case TsigState.error:
        return '错误';
      case TsigState.offline:
        return '离线';
    }
  }
}

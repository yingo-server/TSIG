/// TSIG design tokens — aligned with the Material Design 3 / MD3E scale.
///
/// Every spacing, shape, duration and window size in the UI comes from here.
/// No page or component should invent its own literal values.
library;

import 'package:flutter/widgets.dart';

/// MD3 spacing scale (4 dp grid).
abstract final class TsigSpace {
  static const double none = 0;
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double huge = 56;

  static const EdgeInsets gapXxs = EdgeInsets.all(xxs);
  static const EdgeInsets gapXs = EdgeInsets.all(xs);
  static const EdgeInsets gapSm = EdgeInsets.all(sm);
  static const EdgeInsets gapMd = EdgeInsets.all(md);
  static const EdgeInsets gapLg = EdgeInsets.all(lg);
  static const EdgeInsets gapXl = EdgeInsets.all(xl);
  static const EdgeInsets page = EdgeInsets.all(lg);
  static const EdgeInsets pageWide = EdgeInsets.symmetric(horizontal: xl, vertical: xl);
  static const EdgeInsets card = EdgeInsets.all(lg);
  static const EdgeInsets cardCompact = EdgeInsets.all(md);
  static const EdgeInsets listRow = EdgeInsets.symmetric(horizontal: lg, vertical: md);

  static const SizedBox vXxs = SizedBox(height: xxs);
  static const SizedBox vXs = SizedBox(height: xs);
  static const SizedBox vSm = SizedBox(height: sm);
  static const SizedBox vMd = SizedBox(height: md);
  static const SizedBox vLg = SizedBox(height: lg);
  static const SizedBox vXl = SizedBox(height: xl);
  static const SizedBox vXxl = SizedBox(height: xxl);
  static const SizedBox hXxs = SizedBox(width: xxs);
  static const SizedBox hXs = SizedBox(width: xs);
  static const SizedBox hSm = SizedBox(width: sm);
  static const SizedBox hMd = SizedBox(width: md);
  static const SizedBox hLg = SizedBox(width: lg);
  static const SizedBox hXl = SizedBox(width: xl);
}

/// MD3 shape scale: extra-small 4, small 8, medium 12, large 16, extra-large 28.
abstract final class TsigShapes {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 28;
  static const double pill = 999;

  static const BorderRadius rXs = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius rSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius rMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius rLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius rXl = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius rPill = BorderRadius.all(Radius.circular(pill));

  static const RoundedRectangleBorder bXs = RoundedRectangleBorder(borderRadius: rXs);
  static const RoundedRectangleBorder bSm = RoundedRectangleBorder(borderRadius: rSm);
  static const RoundedRectangleBorder bMd = RoundedRectangleBorder(borderRadius: rMd);
  static const RoundedRectangleBorder bLg = RoundedRectangleBorder(borderRadius: rLg);
  static const RoundedRectangleBorder bXl = RoundedRectangleBorder(borderRadius: rXl);
  static const RoundedRectangleBorder bPill = RoundedRectangleBorder(borderRadius: rPill);

  /// MD3E continuous "cookie" shapes for hero/feature surfaces.
  static RoundedRectangleBorder cookie(double radius) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
}

/// MD3E motion durations. Components use these through [TsigMotion].
abstract final class TsigDurations {
  static const Duration instant = Duration(milliseconds: 60);
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration medium = Duration(milliseconds: 220);
  static const Duration long = Duration(milliseconds: 360);
  static const Duration extraLong = Duration(milliseconds: 520);
  static const Duration ambient = Duration(milliseconds: 900);
}

/// Window size classes, matching Material 3 adaptive guidance.
enum TsigWindowSize { compact, medium, expanded, large, extraLarge }

abstract final class TsigBreakpoints {
  static const double medium = 600;
  static const double expanded = 840;
  static const double large = 1200;
  static const double extraLarge = 1600;

  static TsigWindowSize of(double width) {
    if (width >= extraLarge) return TsigWindowSize.extraLarge;
    if (width >= large) return TsigWindowSize.large;
    if (width >= expanded) return TsigWindowSize.expanded;
    if (width >= medium) return TsigWindowSize.medium;
    return TsigWindowSize.compact;
  }

  static bool isCompact(double width) => width < medium;
  static bool isMedium(double width) => width >= medium && width < expanded;
  static bool isExpanded(double width) => width >= expanded;
}

/// Standard component sizes so screens stay rhythmically consistent.
abstract final class TsigSizes {
  static const double iconXs = 14;
  static const double iconSm = 18;
  static const double iconMd = 22;
  static const double iconLg = 28;
  static const double iconXl = 40;

  static const double badge = 18;
  static const double avatarSm = 32;
  static const double avatarMd = 40;
  static const double avatarLg = 56;
  static const double avatarXl = 72;

  static const double buttonSm = 36;
  static const double buttonMd = 44;
  static const double buttonLg = 52;

  static const double field = 52;
  static const double listRow = 64;
  static const double navRail = 80;
  static const double navRailExtended = 220;
  static const double sidePanel = 360;
  static const double sidePanelWide = 420;
  static const double inspector = 400;
  static const double contentMax = 1440;
  static const double readingMax = 760;
  static const double previewMax = 720;
  static const double consoleHeight = 360;
}

/// Shared page padding helper that adapts to the window class.
abstract final class TsigInsets {
  static EdgeInsets page(TsigWindowSize size) {
    switch (size) {
      case TsigWindowSize.compact:
        return const EdgeInsets.all(TsigSpace.md);
      case TsigWindowSize.medium:
        return const EdgeInsets.all(TsigSpace.lg);
      case TsigWindowSize.expanded:
      case TsigWindowSize.large:
      case TsigWindowSize.extraLarge:
        return const EdgeInsets.symmetric(horizontal: TsigSpace.xl, vertical: TsigSpace.xl);
    }
  }

  static EdgeInsets card(TsigWindowSize size) =>
      size == TsigWindowSize.compact ? TsigSpace.cardCompact : TsigSpace.card;
}

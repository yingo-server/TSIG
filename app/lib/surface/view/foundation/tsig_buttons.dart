/// MD3E button family — expressive size/shape variants on every button type.
library;

import 'package:material_ui/material_ui.dart';

import '../tokens/tsig_tokens.dart';
import '../tokens/tsig_tones.dart';

enum TsigButtonSize { xSmall, small, medium, large, xLarge }

extension TsigButtonSizeX on TsigButtonSize {
  ButtonSizeVariant get variant {
    switch (this) {
      case TsigButtonSize.xSmall:
        return ButtonSizeVariant.xSmall;
      case TsigButtonSize.small:
        return ButtonSizeVariant.small;
      case TsigButtonSize.medium:
        return ButtonSizeVariant.medium;
      case TsigButtonSize.large:
        return ButtonSizeVariant.large;
      case TsigButtonSize.xLarge:
        return ButtonSizeVariant.xLarge;
    }
  }

  double get minHeight {
    switch (this) {
      case TsigButtonSize.xSmall:
        return 32;
      case TsigButtonSize.small:
        return 36;
      case TsigButtonSize.medium:
        return TsigSizes.buttonMd;
      case TsigButtonSize.large:
        return TsigSizes.buttonLg;
      case TsigButtonSize.xLarge:
        return 60;
    }
  }
}

class TsigFilledButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;
  final TsigButtonSize size;
  final ButtonShapeVariant shapeVariant;
  final bool tonal;
  final bool expanded;
  final TsigTone? tone;

  const TsigFilledButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.loading = false,
    this.size = TsigButtonSize.medium,
    this.shapeVariant = ButtonShapeVariant.round,
    this.tonal = false,
    this.expanded = false,
    this.tone,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final roles = tone == null ? null : TsigTones.of(context, tone!);
    final style = FilledButton.styleFrom(
      sizeVariant: size.variant,
      shapeVariant: shapeVariant,
      backgroundColor: roles?.accent,
      foregroundColor: roles?.onAccent,
      minimumSize: Size(0, size.minHeight),
    );
    final child = _ButtonContent(label: label, icon: icon, loading: loading);
    final button = tonal
        ? FilledButton.tonal(style: style, onPressed: loading ? null : onPressed, child: child)
        : FilledButton(style: style, onPressed: loading ? null : onPressed, child: child);
    if (!expanded) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}

class TsigOutlinedButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;
  final TsigButtonSize size;
  final ButtonShapeVariant shapeVariant;
  final bool expanded;

  const TsigOutlinedButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.loading = false,
    this.size = TsigButtonSize.medium,
    this.shapeVariant = ButtonShapeVariant.round,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final button = OutlinedButton(
      style: OutlinedButton.styleFrom(
        sizeVariant: size.variant,
        shapeVariant: shapeVariant,
        minimumSize: Size(0, size.minHeight),
        side: BorderSide(color: scheme.outline),
      ),
      onPressed: loading ? null : onPressed,
      child: _ButtonContent(label: label, icon: icon, loading: loading),
    );
    if (!expanded) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}

class TsigTextButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final TsigButtonSize size;
  final bool expanded;

  const TsigTextButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.size = TsigButtonSize.medium,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final button = TextButton(
      style: TextButton.styleFrom(
        sizeVariant: size.variant,
        minimumSize: Size(0, size.minHeight),
      ),
      onPressed: onPressed,
      child: _ButtonContent(label: label, icon: icon, loading: false),
    );
    if (!expanded) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}

class TsigElevatedButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final TsigButtonSize size;
  final bool expanded;

  const TsigElevatedButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.size = TsigButtonSize.medium,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final button = ElevatedButton(
      style: ElevatedButton.styleFrom(
        sizeVariant: size.variant,
        minimumSize: Size(0, size.minHeight),
      ),
      onPressed: onPressed,
      child: _ButtonContent(label: label, icon: icon, loading: false),
    );
    if (!expanded) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}

class _ButtonContent extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool loading;

  const _ButtonContent({required this.label, this.icon, this.loading = false});

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: 18, height: 18, child: LoadingIndicator()),
          TsigSpace.hSm,
          Text(label),
        ],
      );
    }
    if (icon == null) return Text(label);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [Icon(icon, size: TsigSizes.iconSm), TsigSpace.hSm, Text(label)],
    );
  }
}

/// MD3E icon action with size and container-shape variants.
class TsigIconAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool filled;
  final bool tonal;
  final bool outlined;
  final TsigButtonSize size;
  final ButtonShapeVariant shapeVariant;
  final Color? foregroundColor;
  final Color? backgroundColor;

  const TsigIconAction({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.filled = false,
    this.tonal = false,
    this.outlined = false,
    this.size = TsigButtonSize.medium,
    this.shapeVariant = ButtonShapeVariant.round,
    this.foregroundColor,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = IconButton.styleFrom(
      sizeVariant: size.variant,
      shapeVariant: shapeVariant,
      foregroundColor: foregroundColor,
      backgroundColor: backgroundColor ?? (tonal ? scheme.secondaryContainer : null),
    );
    if (filled) {
      return IconButton.filled(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon),
        style: style,
      );
    }
    if (tonal) {
      return IconButton.filledTonal(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon),
        style: style,
      );
    }
    if (outlined) {
      return IconButton.outlined(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon),
        style: style,
      );
    }
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      style: style,
    );
  }
}

/// MD3E FAB with expressive shape variant (square or round) and optional label.
class TsigFab extends StatelessWidget {
  final IconData icon;
  final String? label;
  final VoidCallback? onPressed;
  final bool square;

  const TsigFab({super.key, required this.icon, this.label, this.onPressed, this.square = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(square ? TsigShapes.lg : TsigShapes.xl),
    );
    if (label == null) {
      return FloatingActionButton(
        onPressed: onPressed,
        shape: shape,
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        child: Icon(icon),
      );
    }
    return FloatingActionButton.extended(
      onPressed: onPressed,
      shape: shape,
      backgroundColor: scheme.primaryContainer,
      foregroundColor: scheme.onPrimaryContainer,
      icon: Icon(icon),
      label: Text(label!),
    );
  }
}

/// Wrap-aligned button bar with consistent gaps.
class TsigButtonBar extends StatelessWidget {
  final List<Widget> children;
  final AlignmentGeometry alignment;
  final double spacing;

  const TsigButtonBar({
    super.key,
    required this.children,
    this.alignment = AlignmentGeometry.centerLeft,
    this.spacing = TsigSpace.sm,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.start,
      spacing: spacing,
      runSpacing: spacing,
      children: children,
    );
  }
}

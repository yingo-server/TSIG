/// MD3E foundation components: surfaces, section cards, states and status.
library;

import 'package:material_ui/material_ui.dart';

import '../motion/tsig_motion.dart';
import '../tokens/tsig_tokens.dart';
import '../tokens/tsig_tones.dart';

enum TsigCardVariant { filled, outlined, elevated, tonal }

/// A Material 3 Expressive card with a tone and a tappable state layer.
class TsigCard extends StatelessWidget {
  final Widget child;
  final TsigCardVariant variant;
  final TsigTone tone;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool selected;
  final Clip clipBehavior;

  const TsigCard({
    super.key,
    required this.child,
    this.variant = TsigCardVariant.filled,
    this.tone = TsigTone.neutral,
    this.padding = TsigSpace.card,
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.clipBehavior = Clip.antiAlias,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final roles = TsigTones.of(context, tone);
    final Color? fill = switch (variant) {
      TsigCardVariant.filled => Tones.surface(scheme, tone),
      TsigCardVariant.tonal => roles.container,
      TsigCardVariant.outlined => scheme.surface,
      TsigCardVariant.elevated => scheme.surfaceContainerLow,
    };
    final BorderSide side = variant == TsigCardVariant.outlined || selected
        ? BorderSide(color: selected ? scheme.primary : scheme.outlineVariant)
        : BorderSide.none;
    final shape = RoundedRectangleBorder(borderRadius: TsigShapes.rLg, side: side);
    final content = Padding(padding: padding, child: child);
    final body = Material(
      color: fill,
      elevation: variant == TsigCardVariant.elevated ? 1 : 0,
      shadowColor: scheme.shadow,
      surfaceTintColor: scheme.surfaceTint,
      shape: shape,
      clipBehavior: clipBehavior,
      child: onTap == null && onLongPress == null
          ? content
          : InkWell(
              onTap: onTap,
              onLongPress: onLongPress,
              customBorder: shape,
              child: content,
            ),
    );
    return body;
  }
}

/// Maps a semantic tone to a surface-container background for filled cards.
abstract final class Tones {
  static Color surface(ColorScheme scheme, TsigTone tone) {
    switch (tone) {
      case TsigTone.primary:
      case TsigTone.info:
        return scheme.surfaceContainerLow;
      case TsigTone.secondary:
      case TsigTone.warning:
        return scheme.surfaceContainerLow;
      case TsigTone.tertiary:
      case TsigTone.success:
        return scheme.surfaceContainerLow;
      case TsigTone.danger:
        return scheme.errorContainer.withValues(alpha: 0.35);
      case TsigTone.neutral:
        return scheme.surfaceContainerLow;
    }
  }
}

/// Section card: an MD3E card with a title row, optional subtitle/action.
class TsigSectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final Widget child;
  final TsigCardVariant variant;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? headerPadding;

  const TsigSectionCard({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    required this.child,
    this.variant = TsigCardVariant.filled,
    this.padding = TsigSpace.card,
    this.headerPadding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return TsigCard(
      variant: variant,
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: headerPadding ?? EdgeInsets.zero,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (leading != null) ...[leading!, TsigSpace.hMd],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: theme.textTheme.titleMediumEmphasized),
                      if (subtitle != null) ...[
                        TsigSpace.vXxs,
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[TsigSpace.hSm, trailing!],
              ],
            ),
          ),
          TsigSpace.vMd,
          child,
        ],
      ),
    );
  }
}

/// Small rounded status pill built from MD3E tone containers.
class TsigPill extends StatelessWidget {
  final String label;
  final TsigTone tone;
  final IconData? icon;
  final bool dot;
  final bool emphasized;

  const TsigPill(
    this.label, {
    super.key,
    this.tone = TsigTone.neutral,
    this.icon,
    this.dot = false,
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final roles = TsigTones.of(context, tone);
    final fg = emphasized ? roles.onAccent : roles.onContainer;
    final bg = emphasized ? roles.accent : roles.container;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: TsigSpace.md, vertical: TsigSpace.xs),
      decoration: BoxDecoration(color: bg, borderRadius: TsigShapes.rPill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(width: 8, height: 8, decoration: BoxDecoration(color: fg, shape: BoxShape.circle)),
            TsigSpace.hSm,
          ],
          if (icon != null) ...[Icon(icon, size: TsigSizes.iconXs, color: fg), TsigSpace.hXs],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// Status pill for [TsigState].
class TsigStatePill extends StatelessWidget {
  final TsigState state;
  final String? label;
  const TsigStatePill(this.state, {super.key, this.label});

  @override
  Widget build(BuildContext context) {
    return TsigPill(
      label ?? state.labelZh,
      tone: state.tone,
      dot: true,
    );
  }
}

/// Big metric tile used on dashboards and telemetry panels.
class TsigStatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? unit;
  final String? helper;
  final IconData? icon;
  final TsigTone tone;
  final Widget? trailing;
  final VoidCallback? onTap;

  const TsigStatCard({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.helper,
    this.icon,
    this.tone = TsigTone.neutral,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final roles = TsigTones.of(context, tone);
    return TsigCard(
      onTap: onTap,
      padding: const EdgeInsets.all(TsigSpace.cardCompact),
      variant: TsigCardVariant.filled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(color: roles.container, borderRadius: TsigShapes.rMd),
                  alignment: Alignment.center,
                  child: Icon(icon, size: TsigSizes.iconSm, color: roles.onContainer),
                ),
                TsigSpace.hSm,
              ],
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          TsigSpace.vSm,
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineMediumEmphasized?.copyWith(color: scheme.onSurface),
                ),
              ),
              if (unit != null) ...[
                TsigSpace.hXs,
                Text(unit!, style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ],
          ),
          if (helper != null) ...[
            TsigSpace.vXxs,
            Text(
              helper!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

/// Responsive metric grid.
class TsigMetricGrid extends StatelessWidget {
  final List<Widget> children;
  final double minItemWidth;
  final double spacing;
  final double aspectRatio;

  const TsigMetricGrid({
    super.key,
    required this.children,
    this.minItemWidth = 180,
    this.spacing = TsigSpace.md,
    this.aspectRatio = 1.75,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final count = ((width + spacing) / (minItemWidth + spacing)).floor().clamp(1, 6);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: children.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: count,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            childAspectRatio: aspectRatio,
          ),
          itemBuilder: (context, index) => children[index],
        );
      },
    );
  }
}

/// Empty state: icon, headline, body and optional action (MD3E components only).
class TsigEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Widget? action;
  final bool compact;

  const TsigEmptyState({
    super.key,
    this.icon = Icons.inbox_outlined,
    required this.title,
    required this.body,
    this.action,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(compact ? TsigSpace.lg : TsigSpace.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: compact ? 56 : 72,
              height: compact ? 56 : 72,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: compact ? TsigSizes.iconLg : TsigSizes.iconXl, color: scheme.onSecondaryContainer),
            ),
            TsigSpace.vLg,
            Text(title, textAlign: TextAlign.center, style: theme.textTheme.titleLargeEmphasized),
            TsigSpace.vSm,
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Text(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
            if (action != null) ...[TsigSpace.vLg, action!],
          ],
        ),
      ),
    );
  }
}

/// Error state with error tone and a retry action.
class TsigErrorState extends StatelessWidget {
  final String message;
  final String? title;
  final VoidCallback? onRetry;
  final String retryLabel;

  const TsigErrorState({
    super.key,
    required this.message,
    this.title = '出了点问题',
    this.onRetry,
    this.retryLabel = '重试',
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TsigEmptyState(
      icon: Icons.error_outline,
      title: title!,
      body: message,
      action: onRetry == null
          ? null
          : FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(retryLabel),
              style: FilledButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError),
            ),
    );
  }
}

/// MD3E loading state using [LoadingIndicator.contained].
class TsigLoadingState extends StatelessWidget {
  final String? label;
  final bool contained;
  final double size;

  const TsigLoadingState({super.key, this.label, this.contained = true, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final indicator = SizedBox(
      width: size,
      height: size,
      child: contained
          ? const LoadingIndicator.contained()
          : const LoadingIndicator(),
    );
    if (label == null) return indicator;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        indicator,
        TsigSpace.hMd,
        Text(label!, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

/// Labeled progress row with MD3 progress indicator.
class TsigProgressRow extends StatelessWidget {
  final String label;
  final double? value;
  final String? trailing;
  final bool indeterminate;

  const TsigProgressRow({
    super.key,
    required this.label,
    this.value,
    this.trailing,
    this.indeterminate = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final v = value?.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
            if (trailing != null)
              Text(trailing!, style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
          ],
        ),
        TsigSpace.vSm,
        ClipRRect(
          borderRadius: TsigShapes.rPill,
          child: indeterminate || v == null
              ? const LinearProgressIndicator()
              : LinearProgressIndicator(value: v),
        ),
      ],
    );
  }
}

/// Small key-value row used in metadata panels.
class TsigKeyValueList extends StatelessWidget {
  final List<(String, String)> items;
  final double labelWidth;

  const TsigKeyValueList({super.key, required this.items, this.labelWidth = 104});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) Divider(height: TsigSpace.lg, color: scheme.outlineVariant.withValues(alpha: 0.6)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: labelWidth,
                child: Text(items[i].$1, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              ),
              Expanded(
                child: SelectableText(items[i].$2, style: theme.textTheme.bodyMedium),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Divider with a centered label (MD3 list section rhythm).
class TsigDividerLabel extends StatelessWidget {
  final String label;
  const TsigDividerLabel(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: TsigSpace.md),
          child: Text(label, style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

/// Info banner built from MD3E surface containers.
class TsigBanner extends StatelessWidget {
  final String message;
  final String? title;
  final TsigTone tone;
  final IconData? icon;
  final Widget? action;

  const TsigBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = TsigTone.info,
    this.icon,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final roles = TsigTones.of(context, tone);
    final iconData = icon ??
        switch (tone) {
          TsigTone.danger => Icons.error_outline,
          TsigTone.warning => Icons.warning_amber_rounded,
          TsigTone.success => Icons.check_circle_outline,
          _ => Icons.info_outline,
        };
    return Container(
      padding: const EdgeInsets.all(TsigSpace.md),
      decoration: BoxDecoration(
        color: roles.container,
        borderRadius: TsigShapes.rMd,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(iconData, size: TsigSizes.iconMd, color: roles.onContainer),
          TsigSpace.hMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null) ...[
                  Text(title!, style: theme.textTheme.titleSmallEmphasized?.copyWith(color: roles.onContainer)),
                  TsigSpace.vXxs,
                ],
                Text(message, style: theme.textTheme.bodySmall?.copyWith(color: roles.onContainer)),
              ],
            ),
          ),
          if (action != null) ...[TsigSpace.hSm, action!],
        ],
      ),
    );
  }
}

/// Press-animated tappable tile with icon, title, subtitle and trailing.
class TsigActionTile extends StatelessWidget {
  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final TsigTone tone;

  const TsigActionTile({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.tone = TsigTone.neutral,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return TsigPressable(
      onTap: onTap,
      borderRadius: TsigShapes.rMd,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: TsigSpace.sm, vertical: TsigSpace.sm),
        child: Row(
          children: [
            if (leading != null) ...[leading!, TsigSpace.hMd],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: theme.textTheme.bodyLargeEmphasized?.copyWith(color: scheme.onSurface)),
                  if (subtitle != null) ...[
                    TsigSpace.vXxs,
                    Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[TsigSpace.hSm, trailing!],
            if (onTap != null) Icon(Icons.chevron_right, color: scheme.onSurfaceVariant, size: TsigSizes.iconMd),
          ],
        ),
      ),
    );
  }
}

/// Wraps a list of rows in a single MD3E card with dividers between them.
class TsigListCard extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  const TsigListCard({super.key, required this.children, this.padding = const EdgeInsets.symmetric(vertical: TsigSpace.xs)});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TsigCard(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, indent: TsigSpace.lg, endIndent: TsigSpace.lg, color: scheme.outlineVariant.withValues(alpha: 0.6)),
            children[i],
          ],
        ],
      ),
    );
  }
}

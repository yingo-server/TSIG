/// MD3E advanced interactive components used across TSIG feature pages.
library;

import 'package:material_ui/material_ui.dart';

import '../motion/tsig_motion.dart';
import '../tokens/tsig_tokens.dart';
import '../tokens/tsig_tones.dart';
import '../foundation/tsig_buttons.dart';
import '../foundation/tsig_surface.dart';

/// A pill-style filter selector with an optional "all" entry.
class TsigChoiceFilter<T> extends StatelessWidget {
  final String label;
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final IconData? icon;
  final bool showAll;
  final String allLabel;

  const TsigChoiceFilter({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.icon,
    this.showAll = false,
    this.allLabel = '全部',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: TsigSizes.iconXs, color: scheme.onSurfaceVariant),
              TsigSpace.hXs,
            ],
            Text(label, style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
          ],
        ),
        TsigSpace.vXs,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              if (showAll) ...[
                ChoiceChip(label: Text(allLabel), selected: options.every((o) => o.$1 != selected) || options.isEmpty, onSelected: (_) => onChanged(selected)),
                TsigSpace.hSm,
              ],
              for (final option in options) ...[
                ChoiceChip(
                  label: Text(option.$2),
                  selected: option.$1 == selected,
                  onSelected: (_) => onChanged(option.$1),
                ),
                TsigSpace.hSm,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// A labeled property row with an interactive value chip.
class TsigPropertyRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final TsigTone tone;

  const TsigPropertyRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.trailing,
    this.onTap,
    this.tone = TsigTone.neutral,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final roles = TsigTones.of(context, tone);
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: TsigSpace.sm, vertical: TsigSpace.sm),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: TsigSizes.iconSm, color: scheme.onSurfaceVariant),
            TsigSpace.hSm,
          ],
          Expanded(child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant))),
          TsigSpace.hMd,
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(color: roles.accent == scheme.onSurfaceVariant ? scheme.onSurface : roles.accent, fontWeight: FontWeight.w600),
            ),
          ),
          if (trailing != null) ...[TsigSpace.hSm, trailing!],
        ],
      ),
    );
    if (onTap == null) return row;
    return InkWell(borderRadius: TsigShapes.rMd, onTap: onTap, child: row);
  }
}

/// Section header with a "more" text action.
class TsigSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? icon;

  const TsigSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: TsigSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: TsigSizes.iconMd, color: scheme.primary),
            TsigSpace.hSm,
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: theme.textTheme.titleMediumEmphasized),
                if (subtitle != null)
                  Text(subtitle!, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

/// A compact numeric stepper with minus / plus MD3E icon buttons.
class TsigStepperField extends StatelessWidget {
  final String label;
  final double value;
  final double step;
  final double min;
  final double max;
  final String Function(double) format;
  final ValueChanged<double> onChanged;
  final IconData? icon;

  const TsigStepperField({
    super.key,
    required this.label,
    required this.value,
    required this.step,
    required this.min,
    required this.max,
    required this.format,
    required this.onChanged,
    this.icon,
  });

  void _set(double next) => onChanged(next.clamp(min, max).toDouble());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: TsigSizes.iconSm, color: scheme.onSurfaceVariant),
          TsigSpace.hSm,
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: theme.textTheme.bodyMedium),
              Text(format(value), style: theme.textTheme.labelMedium?.copyWith(color: scheme.primary)),
            ],
          ),
        ),
        IconButton.outlined(
          tooltip: '减少',
          onPressed: value <= min ? null : () => _set(value - step),
          icon: const Icon(Icons.remove),
        ),
        TsigSpace.hXs,
        IconButton.filledTonal(
          tooltip: '增加',
          onPressed: value >= max ? null : () => _set(value + step),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

/// A banner-style message card with tone, icon, title and body.
class TsigNotice extends StatelessWidget {
  final String title;
  final String message;
  final TsigTone tone;
  final IconData? icon;
  final Widget? action;
  final bool dense;

  const TsigNotice({
    super.key,
    required this.title,
    required this.message,
    this.tone = TsigTone.info,
    this.icon,
    this.action,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final roles = TsigTones.of(context, tone);
    final iconData = icon ??
        switch (tone) {
          TsigTone.success => Icons.check_circle_outline,
          TsigTone.warning => Icons.warning_amber_rounded,
          TsigTone.danger => Icons.error_outline,
          _ => Icons.info_outline,
        };
    return Container(
      padding: EdgeInsets.all(dense ? TsigSpace.sm : TsigSpace.md),
      decoration: BoxDecoration(
        color: roles.container,
        borderRadius: TsigShapes.rMd,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(iconData, size: dense ? TsigSizes.iconSm : TsigSizes.iconMd, color: roles.onContainer),
          TsigSpace.hMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: theme.textTheme.titleSmallEmphasized?.copyWith(color: roles.onContainer)),
                TsigSpace.vXxs,
                Text(message, style: theme.textTheme.bodySmall?.copyWith(color: roles.onContainer, height: 1.4)),
              ],
            ),
          ),
          if (action != null) ...[TsigSpace.hSm, action!],
        ],
      ),
    );
  }
}

/// A switch tile styled as a standalone card.
class TsigToggleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final IconData? icon;
  final TsigTone tone;

  const TsigToggleCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    this.onChanged,
    this.icon,
    this.tone = TsigTone.neutral,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final roles = TsigTones.of(context, tone);
    return TsigPressable(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: AnimatedContainer(
        duration: TsigDurations.fast,
        padding: const EdgeInsets.all(TsigSpace.md),
        decoration: BoxDecoration(
          color: value ? roles.container : scheme.surfaceContainerLow,
          borderRadius: TsigShapes.rLg,
          border: Border.all(color: value ? roles.accent.withValues(alpha: 0.45) : scheme.outlineVariant),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: value ? roles.accent : scheme.surfaceContainerHighest,
                  borderRadius: TsigShapes.rMd,
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: TsigSizes.iconSm, color: value ? roles.onAccent : scheme.onSurfaceVariant),
              ),
              TsigSpace.hMd,
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyLargeEmphasized?.copyWith(color: value ? roles.onContainer : scheme.onSurface),
                  ),
                  TsigSpace.vXxs,
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(color: value ? roles.onContainer.withValues(alpha: 0.8) : scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

/// A horizontal segmented progress ribbon (for multi-step tools).
class TsigProgressRibbon extends StatelessWidget {
  final List<(String, bool)> steps;
  final TsigTone tone;

  const TsigProgressRibbon({super.key, required this.steps, this.tone = TsigTone.primary});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final roles = TsigTones.of(context, tone);
    return Wrap(
      spacing: TsigSpace.sm,
      runSpacing: TsigSpace.sm,
      children: [
        for (var i = 0; i < steps.length; i++)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: steps[i].$2 ? roles.accent : scheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                  border: Border.all(color: steps[i].$2 ? roles.accent : scheme.outlineVariant),
                ),
                alignment: Alignment.center,
                child: steps[i].$2
                    ? Icon(Icons.check, size: 14, color: roles.onAccent)
                    : Text('${i + 1}', style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
              ),
              TsigSpace.hXs,
              Text(
                steps[i].$1,
                style: theme.textTheme.labelMedium?.copyWith(color: steps[i].$2 ? scheme.onSurface : scheme.onSurfaceVariant),
              ),
            ],
          ),
      ],
    );
  }
}

/// MD3E date-like display chip used by schedule and history tools.
class TsigDateChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const TsigDateChip({super.key, required this.label, required this.value, this.icon = Icons.event_outlined});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: TsigSpace.md, vertical: TsigSpace.sm),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: TsigShapes.rMd,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: TsigSizes.iconSm, color: scheme.primary),
          TsigSpace.hSm,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
              Text(value, style: theme.textTheme.titleSmallEmphasized),
            ],
          ),
        ],
      ),
    );
  }
}

/// A paginated toolbar for lists and galleries.
class TsigPagerBar extends StatelessWidget {
  final int page;
  final int pageCount;
  final ValueChanged<int> onChanged;
  final int total;

  const TsigPagerBar({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onChanged,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final safeCount = pageCount.clamp(1, 1 << 30);
    return Row(
      children: [
        Expanded(
          child: Text(
            '共 $total 项 · 第 ${page + 1} / $safeCount 页',
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
        IconButton.outlined(
          tooltip: '首页',
          onPressed: page > 0 ? () => onChanged(0) : null,
          icon: const Icon(Icons.first_page),
        ),
        TsigSpace.hXs,
        IconButton.outlined(
          tooltip: '上一页',
          onPressed: page > 0 ? () => onChanged(page - 1) : null,
          icon: const Icon(Icons.chevron_left),
        ),
        TsigSpace.hXs,
        IconButton.filledTonal(
          tooltip: '下一页',
          onPressed: page < safeCount - 1 ? () => onChanged(page + 1) : null,
          icon: const Icon(Icons.chevron_right),
        ),
        TsigSpace.hXs,
        IconButton.outlined(
          tooltip: '末页',
          onPressed: page < safeCount - 1 ? () => onChanged(safeCount - 1) : null,
          icon: const Icon(Icons.last_page),
        ),
      ],
    );
  }
}

/// A compact horizontal tag input used for keyword lists.
class TsigTagChips extends StatelessWidget {
  final List<String> tags;
  final String Function(String)? labelOf;
  final TsigTone tone;
  final bool selectable;
  final ValueChanged<String>? onTap;

  const TsigTagChips({
    super.key,
    required this.tags,
    this.labelOf,
    this.tone = TsigTone.neutral,
    this.selectable = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: TsigSpace.sm,
      runSpacing: TsigSpace.sm,
      children: [
        for (final tag in tags)
          selectable
              ? InkWell(
                  borderRadius: TsigShapes.rPill,
                  onTap: onTap == null ? null : () => onTap!(tag),
                  child: TsigPill(labelOf?.call(tag) ?? tag, tone: tone),
                )
              : TsigPill(labelOf?.call(tag) ?? tag, tone: tone),
      ],
    );
  }
}

/// A list of key / value rows with tap affordances (used by summaries).
class TsigPropertyList extends StatelessWidget {
  final List<(String, String)> items;
  final IconData? icon;
  final ValueChanged<int>? onTap;

  const TsigPropertyList({super.key, required this.items, this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const Divider(height: 1),
          TsigPropertyRow(
            label: items[i].$1,
            value: items[i].$2,
            icon: icon,
            onTap: onTap == null ? null : () => onTap!(i),
          ),
        ],
      ],
    );
  }
}

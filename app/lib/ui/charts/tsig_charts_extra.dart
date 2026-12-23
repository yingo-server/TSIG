/// Additional MD3E visual helpers used by dashboards and reports.
library;

import 'package:material_ui/material_ui.dart';

import '../tokens/tsig_tokens.dart';
import '../tokens/tsig_tones.dart';

/// A comparison row: title, optional baseline and target values with bars.
class TsigComparisonRow extends StatelessWidget {
  final String label;
  final double baseline;
  final double value;
  final String unit;
  final TsigTone tone;
  final bool lowerIsBetter;

  const TsigComparisonRow({
    super.key,
    required this.label,
    required this.baseline,
    required this.value,
    this.unit = '',
    this.tone = TsigTone.primary,
    this.lowerIsBetter = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final roles = TsigTones.of(context, tone);
    final maxValue = baseline > value ? baseline : value;
    final safeMax = maxValue <= 0 ? 1.0 : maxValue;
    final improved = lowerIsBetter ? value < baseline : value > baseline;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: TsigSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: TsigSpace.sm, vertical: 2),
                decoration: BoxDecoration(
                  color: improved ? scheme.tertiaryContainer : scheme.surfaceContainerHighest,
                  borderRadius: TsigShapes.rPill,
                ),
                child: Text(
                  improved ? '更优' : '持平/较差',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: improved ? scheme.onTertiaryContainer : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          TsigSpace.vSm,
          _bar(context, '基线', baseline, safeMax, scheme.outlineVariant),
          TsigSpace.vXs,
          _bar(context, '当前', value, safeMax, roles.accent),
        ],
      ),
    );
  }

  Widget _bar(BuildContext context, String tag, double v, double max, Color color) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(
          width: 32,
          child: Text(tag, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: TsigShapes.rPill,
            child: LinearProgressIndicator(
              value: (v / max).clamp(0.0, 1.0).toDouble(),
              minHeight: 10,
              color: color,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ),
        TsigSpace.hSm,
        SizedBox(
          width: 72,
          child: Text(
            '${v.toStringAsFixed(1)}$unit',
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall,
          ),
        ),
      ],
    );
  }
}

/// A compact breakdown list: dot, label, value, optional trailing share.
class TsigBreakdownList extends StatelessWidget {
  final List<(String, String, TsigTone)> items;
  final String? title;

  const TsigBreakdownList({super.key, required this.items, this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null) ...[
          Text(title!, style: theme.textTheme.titleSmallEmphasized),
          TsigSpace.vSm,
        ],
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: TsigSpace.sm),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: TsigTones.of(context, items[i].$3).accent, shape: BoxShape.circle),
                ),
                TsigSpace.hSm,
                Expanded(
                  child: Text(
                    items[i].$1,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurface),
                  ),
                ),
                TsigSpace.hMd,
                Text(
                  items[i].$2,
                  style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// A list of label/value pairs rendered as MD3E chips for inline metadata.
class TsigMetaChips extends StatelessWidget {
  final List<(String, String)> items;
  final TsigTone tone;

  const TsigMetaChips({super.key, required this.items, this.tone = TsigTone.neutral});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: TsigSpace.sm,
      runSpacing: TsigSpace.sm,
      children: [
        for (final item in items) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: TsigSpace.sm, vertical: TsigSpace.xs),
            decoration: BoxDecoration(
              color: TsigTones.of(context, tone).container,
              borderRadius: TsigShapes.rSm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.$1,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: TsigTones.of(context, tone).onContainer.withValues(alpha: 0.7)),
                ),
                TsigSpace.hXs,
                Text(
                  item.$2,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(color: TsigTones.of(context, tone).onContainer),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// A summary card with a title, a list of key metrics and a footer.
class TsigMetricsCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final List<(String, String)> metrics;
  final Widget? footer;
  final TsigTone tone;

  const TsigMetricsCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.metrics,
    this.footer,
    this.tone = TsigTone.primary,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final roles = TsigTones.of(context, tone);
    return Container(
      padding: const EdgeInsets.all(TsigSpace.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: TsigShapes.rLg,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: roles.container, borderRadius: TsigShapes.rMd),
                alignment: Alignment.center,
                child: Icon(icon, size: TsigSizes.iconSm, color: roles.onContainer),
              ),
              TsigSpace.hMd,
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
            ],
          ),
          TsigSpace.vMd,
          for (final m in metrics)
            Padding(
              padding: const EdgeInsets.only(bottom: TsigSpace.xs),
              child: Row(
                children: [
                  Expanded(child: Text(m.$1, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant))),
                  Text(m.$2, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          if (footer != null) ...[TsigSpace.vSm, footer!],
        ],
      ),
    );
  }
}

/// Tiny indicator that shows state as a colored dot plus label.
class TsigStateDot extends StatelessWidget {
  final String label;
  final TsigState state;

  const TsigStateDot(this.state, {super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final roles = TsigTones.of(context, state.tone);
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: roles.accent, shape: BoxShape.circle),
        ),
        TsigSpace.hXs,
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

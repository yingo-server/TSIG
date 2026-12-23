/// MD3E data visualisations built from material widgets (no custom painting).
///
/// Every chart uses [Container]s, [LinearProgressIndicator]s or MD3E
/// [LoadingIndicator]s so it inherits the active ColorScheme and shape scale.
library;

import 'package:material_ui/material_ui.dart';

import '../tokens/tsig_tokens.dart';
import '../tokens/tsig_tones.dart';

/// Horizontal bar list: label, track, value and tone.
class TsigHorizontalBars extends StatelessWidget {
  final List<(String, double)> data;
  final double maxValue;
  final TsigTone tone;
  final String Function(double)? format;
  final bool showRank;

  const TsigHorizontalBars({
    super.key,
    required this.data,
    this.maxValue = 0,
    this.tone = TsigTone.primary,
    this.format,
    this.showRank = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final computedMax = maxValue > 0 ? maxValue : data.fold<double>(0, (m, d) => d.$2 > m ? d.$2 : m);
    final safeMax = computedMax <= 0 ? 1.0 : computedMax;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < data.length; i++) ...[
          if (i > 0) TsigSpace.vSm,
          Row(
            children: [
              if (showRank)
                SizedBox(
                  width: 24,
                  child: Text('${i + 1}', style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
                ),
              SizedBox(
                width: 96,
                child: Text(
                  data[i].$1,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ),
              TsigSpace.hSm,
              Expanded(
                child: ClipRRect(
                  borderRadius: TsigShapes.rPill,
                  child: LinearProgressIndicator(
                    value: (data[i].$2 / safeMax).clamp(0.0, 1.0).toDouble(),
                    minHeight: 12,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: TsigTones.of(context, tone).accent,
                  ),
                ),
              ),
              TsigSpace.hSm,
              SizedBox(
                width: 60,
                child: Text(
                  format?.call(data[i].$2) ?? data[i].$2.toStringAsFixed(1),
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurface),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// A compact donut-like ratio meter built with MD3 shapes and progress bars.
class TsigRatioMeter extends StatelessWidget {
  final String label;
  final String valueLabel;
  final double value;
  final TsigTone tone;
  final String? caption;

  const TsigRatioMeter({
    super.key,
    required this.label,
    required this.valueLabel,
    required this.value,
    this.tone = TsigTone.primary,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final roles = TsigTones.of(context, tone);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
            Text(valueLabel, style: theme.textTheme.headlineSmallEmphasized?.copyWith(color: roles.accent)),
          ],
        ),
        TsigSpace.vSm,
        ClipRRect(
          borderRadius: TsigShapes.rPill,
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0).toDouble(),
            minHeight: 14,
            backgroundColor: scheme.surfaceContainerHighest,
            color: roles.accent,
          ),
        ),
        if (caption != null) ...[
          TsigSpace.vXs,
          Text(caption!, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
        ],
      ],
    );
  }
}

/// A histogram-like bar chart built from Containers (MD3 surface tones).
class TsigHistogram extends StatelessWidget {
  final List<(String, double)> bins;
  final double height;
  final TsigTone tone;
  final String Function(double)? tooltipFormat;

  const TsigHistogram({
    super.key,
    required this.bins,
    this.height = 140,
    this.tone = TsigTone.secondary,
    this.tooltipFormat,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final roles = TsigTones.of(context, tone);
    final maxValue = bins.fold<double>(0, (m, b) => b.$2 > m ? b.$2 : m);
    final safeMax = maxValue <= 0 ? 1.0 : maxValue;
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final bin in bins)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Tooltip(
                  message: '${bin.$1} · ${tooltipFormat?.call(bin.$2) ?? bin.$2.toStringAsFixed(1)}',
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AnimatedContainer(
                        duration: TsigDurations.medium,
                        curve: Curves.easeOutCubic,
                        height: (height - 26) * (bin.$2 / safeMax).clamp(0.04, 1.0),
                        decoration: BoxDecoration(
                          color: bin.$2 >= safeMax ? roles.accent : roles.container,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(TsigShapes.xs)),
                        ),
                      ),
                      TsigSpace.vXs,
                      Text(
                        bin.$1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A stacked composition bar (e.g. fast travel vs draw time).
class TsigStackedBar extends StatelessWidget {
  final List<(String, double, TsigTone)> segments;
  final double height;
  final String? caption;

  const TsigStackedBar({
    super.key,
    required this.segments,
    this.height = 16,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = segments.fold<double>(0, (s, e) => s + (e.$2 < 0 ? 0 : e.$2));
    final safe = total <= 0 ? 1.0 : total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: TsigShapes.rPill,
          child: SizedBox(
            height: height,
            child: Row(
              children: [
                for (final seg in segments)
                  if (seg.$2 > 0)
                    Expanded(
                      flex: ((seg.$2 / safe) * 1000).round().clamp(1, 1000),
                      child: Container(color: TsigTones.of(context, seg.$3).accent),
                    ),
              ],
            ),
          ),
        ),
        if (caption != null) ...[
          TsigSpace.vXs,
          Text(caption!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
        TsigSpace.vSm,
        Wrap(
          spacing: TsigSpace.md,
          runSpacing: TsigSpace.xs,
          children: [
            for (final seg in segments)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: TsigTones.of(context, seg.$3).accent, shape: BoxShape.circle),
                  ),
                  TsigSpace.hXs,
                  Text('${seg.$1} ${(seg.$2 / safe * 100).toStringAsFixed(0)}%', style: theme.textTheme.labelSmall),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// A compact sparkline built from thin MD3 containers.
class TsigSparkline extends StatelessWidget {
  final List<double> values;
  final TsigTone tone;
  final String? label;

  const TsigSparkline({super.key, required this.values, this.tone = TsigTone.primary, this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final roles = TsigTones.of(context, tone);
    final maxValue = values.fold<double>(0, (m, v) => v > m ? v : m);
    final safeMax = maxValue <= 0 ? 1.0 : maxValue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null)
          Text(label!, style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
        if (label != null) TsigSpace.vXs,
        SizedBox(
          height: 44,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final v in values)
                Expanded(
                  child: Center(
                    child: Container(
                      width: 6,
                      height: 44 * (v / safeMax).clamp(0.08, 1.0),
                      decoration: BoxDecoration(
                        color: roles.accent.withValues(alpha: 0.55 + 0.45 * (v / safeMax)),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A grid of small status tiles used in telemetry summaries.
class TsigStatusMatrix extends StatelessWidget {
  final List<(String, TsigState)> cells;
  final int columns;

  const TsigStatusMatrix({super.key, required this.cells, this.columns = 4});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cells.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns.clamp(1, 12),
        mainAxisSpacing: TsigSpace.sm,
        crossAxisSpacing: TsigSpace.sm,
        childAspectRatio: 1.7,
      ),
      itemBuilder: (context, i) {
        final cell = cells[i];
        final roles = TsigTones.of(context, cell.$2.tone);
        return Container(
          padding: const EdgeInsets.all(TsigSpace.sm),
          decoration: BoxDecoration(
            color: roles.container,
            borderRadius: TsigShapes.rMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                switch (cell.$2) {
                  TsigState.running => Icons.sync,
                  TsigState.success => Icons.check_circle_outline,
                  TsigState.warning => Icons.warning_amber_rounded,
                  TsigState.error => Icons.error_outline,
                  _ => Icons.radio_button_unchecked,
                },
                size: TsigSizes.iconSm,
                color: roles.onContainer,
              ),
              const Spacer(),
              Text(
                cell.$1,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(color: roles.onContainer),
              ),
              Text(
                cell.$2.labelZh,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(color: roles.onContainer),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A KPI row with leading icon, label, value and delta chip.
class TsigKpiRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? delta;
  final bool positive;
  final TsigTone tone;

  const TsigKpiRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.delta,
    this.positive = true,
    this.tone = TsigTone.primary,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final roles = TsigTones.of(context, tone);
    return Row(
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
              Text(label, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              Text(value, style: theme.textTheme.titleMediumEmphasized),
            ],
          ),
        ),
        if (delta != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: TsigSpace.sm, vertical: TsigSpace.xxs),
            decoration: BoxDecoration(
              color: positive ? scheme.tertiaryContainer : scheme.errorContainer,
              borderRadius: TsigShapes.rPill,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(positive ? Icons.trending_up : Icons.trending_down, size: TsigSizes.iconXs, color: positive ? scheme.onTertiaryContainer : scheme.onErrorContainer),
                TsigSpace.hXxs,
                Text(
                  delta!,
                  style: theme.textTheme.labelSmall?.copyWith(color: positive ? scheme.onTertiaryContainer : scheme.onErrorContainer),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

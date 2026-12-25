/// MD3E data display: logs, code, tables, meters, timelines and steps.
library;

import 'package:material_ui/material_ui.dart';

import '../foundation/tsig_surface.dart';
import '../tokens/tsig_tokens.dart';
import '../tokens/tsig_tones.dart';

/// Monospace code block with optional title and copy affordance.
class TsigCodeBlock extends StatelessWidget {
  final String code;
  final String? title;
  final double? maxHeight;
  final bool showLineNumbers;

  const TsigCodeBlock({
    super.key,
    required this.code,
    this.title,
    this.maxHeight,
    this.showLineNumbers = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lines = code.split('\n');
    final body = SelectableText(
      showLineNumbers
          ? [for (var i = 0; i < lines.length; i++) '${(i + 1).toString().padLeft(3, ' ')}  ${lines[i]}'].join('\n')
          : code,
      style: theme.textTheme.bodySmall?.copyWith(
        fontFamily: 'monospace',
        fontFamilyFallback: const ['Menlo', 'Consolas', 'monospace'],
        color: scheme.onSurface,
        height: 1.55,
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: TsigShapes.rMd,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: TsigSpace.md, vertical: TsigSpace.sm),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(TsigShapes.md)),
              ),
              child: Row(
                children: [
                  Icon(Icons.code, size: TsigSizes.iconSm, color: scheme.primary),
                  TsigSpace.hSm,
                  Expanded(
                    child: Text(title!, style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant)),
                  ),
                ],
              ),
            ),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight ?? 320),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(TsigSpace.md),
              child: body,
            ),
          ),
        ],
      ),
    );
  }
}

/// Scrollable log view with level tones and optional line numbers.
class TsigLogView extends StatelessWidget {
  final List<TsigLogLine> lines;
  final double height;
  final bool selectable;

  const TsigLogView({
    super.key,
    required this.lines,
    this.height = TsigSizes.consoleHeight,
    this.selectable = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: TsigShapes.rMd,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: lines.isEmpty
          ? Center(
              child: Text('暂无日志', style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(TsigSpace.md),
              itemCount: lines.length,
              itemBuilder: (context, i) {
                final line = lines[i];
                final tone = line.tone;
                final color = tone == TsigTone.neutral
                    ? scheme.onSurface
                    : TsigTones.of(context, tone).accent;
                final text = '${line.timestamp}  ${line.prefix}${line.text}';
                final style = theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  fontFamilyFallback: const ['Menlo', 'Consolas', 'monospace'],
                  color: color,
                  height: 1.45,
                );
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 1),
                  child: selectable ? SelectableText(text, style: style) : Text(text, style: style),
                );
              },
            ),
    );
  }
}

class TsigLogLine {
  final String timestamp;
  final String text;
  final String prefix;
  final TsigTone tone;

  const TsigLogLine({
    required this.timestamp,
    required this.text,
    this.prefix = '',
    this.tone = TsigTone.neutral,
  });
}

/// Horizontal meter row (label, track, value) using MD3 progress indicators.
class TsigMeterRow extends StatelessWidget {
  final String label;
  final String valueLabel;
  final double value;
  final TsigTone tone;

  const TsigMeterRow({
    super.key,
    required this.label,
    required this.valueLabel,
    required this.value,
    this.tone = TsigTone.primary,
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
            Expanded(child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant))),
            Text(valueLabel, style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurface)),
          ],
        ),
        TsigSpace.vXs,
        ClipRRect(
          borderRadius: TsigShapes.rPill,
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0).toDouble(),
            minHeight: 6,
            color: roles.accent,
            backgroundColor: scheme.surfaceContainerHighest,
          ),
        ),
      ],
    );
  }
}

/// Row of vertical bars built from MD3 surfaces (no custom painting).
class TsigBarMeter extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final double height;
  final TsigTone tone;

  const TsigBarMeter({
    super.key,
    required this.values,
    this.labels = const [],
    this.height = 96,
    this.tone = TsigTone.primary,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final roles = TsigTones.of(context, tone);
    final maxValue = values.fold<double>(0, (m, v) => v > m ? v : m);
    final safeMax = maxValue <= 0 ? 1.0 : maxValue;
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Tooltip(
                      message: labels.length > i ? '${labels[i]} · ${values[i].toStringAsFixed(2)}' : values[i].toStringAsFixed(2),
                      child: Container(
                        height: (height - 24) * (values[i] / safeMax).clamp(0.04, 1.0),
                        decoration: BoxDecoration(
                          color: i == values.length - 1 ? roles.accent : scheme.secondaryContainer,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(TsigShapes.xs)),
                        ),
                      ),
                    ),
                    if (labels.length > i) ...[
                      TsigSpace.vXs,
                      Text(
                        labels[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Simple horizontal step indicator using MD3 shapes and icons.
class TsigStepBar extends StatelessWidget {
  final List<String> steps;
  final int current;
  final ValueChanged<int>? onStepTap;

  const TsigStepBar({super.key, required this.steps, required this.current, this.onStepTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0)
              Container(
                width: 28,
                height: 2,
                color: i <= current ? scheme.primary : scheme.outlineVariant,
              ),
            InkWell(
              borderRadius: TsigShapes.rPill,
              onTap: onStepTap == null ? null : () => onStepTap!(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: TsigSpace.sm, vertical: TsigSpace.xs),
                child: Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: i < current
                            ? scheme.primary
                            : i == current
                                ? scheme.primaryContainer
                                : scheme.surfaceContainerHighest,
                        shape: BoxShape.circle,
                        border: Border.all(color: i <= current ? scheme.primary : scheme.outlineVariant),
                      ),
                      alignment: Alignment.center,
                      child: i < current
                          ? Icon(Icons.check, size: 16, color: scheme.onPrimary)
                          : Text(
                              '${i + 1}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: i == current ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
                              ),
                            ),
                    ),
                    TsigSpace.hSm,
                    Text(
                      steps[i],
                      style: (i == current ? theme.textTheme.labelLargeEmphasized : theme.textTheme.labelLarge)?.copyWith(
                        color: i == current ? scheme.onSurface : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Timeline row built from MD3 surfaces.
class TsigTimeline extends StatelessWidget {
  final List<TsigTimelineItem> items;
  final bool dense;

  const TsigTimeline({super.key, required this.items, this.dense = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 32,
                  child: Column(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          color: TsigTones.of(context, items[i].tone).accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      if (i < items.length - 1)
                        Expanded(child: Container(width: 2, color: scheme.outlineVariant)),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: dense ? TsigSpace.sm : TsigSpace.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(items[i].title, style: theme.textTheme.titleSmallEmphasized),
                        if (items[i].subtitle != null)
                          Text(
                            items[i].subtitle!,
                            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        if (items[i].time != null) ...[
                          TsigSpace.vXxs,
                          Text(
                            items[i].time!,
                            style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ],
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

class TsigTimelineItem {
  final String title;
  final String? subtitle;
  final String? time;
  final TsigTone tone;

  const TsigTimelineItem({
    required this.title,
    this.subtitle,
    this.time,
    this.tone = TsigTone.primary,
  });
}

/// Data table wrapper with MD3 styling and horizontal scrolling.
class TsigDataTable extends StatelessWidget {
  final List<String> columns;
  final List<List<String>> rows;
  final bool numericTail;
  final double? minWidth;

  const TsigDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.numericTail = false,
    this.minWidth,
  });

  @override
  Widget build(BuildContext context) {
    final table = DataTable(
      headingRowHeight: 44,
      dataRowMinHeight: 40,
      dataRowMaxHeight: 56,
      horizontalMargin: TsigSpace.lg,
      columnSpacing: TsigSpace.xl,
      showCheckboxColumn: false,
      columns: [for (final c in columns) DataColumn(label: Text(c))],
      rows: [
        for (final r in rows)
          DataRow(
            cells: [
              for (var i = 0; i < r.length; i++)
                DataCell(
                  Align(
                    alignment: numericTail && i == r.length - 1 ? Alignment.centerRight : Alignment.centerLeft,
                    child: Text(r[i], maxLines: 2, overflow: TextOverflow.ellipsis),
                  ),
                ),
            ],
          ),
      ],
    );
    final wrapped = Scrollbar(
      thumbVisibility: false,
      child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: table),
    );
    if (minWidth == null) return wrapped;
    return ConstrainedBox(constraints: BoxConstraints(minWidth: minWidth!), child: wrapped);
  }
}

/// Info chip list used for metadata summaries.
class TsigTagList extends StatelessWidget {
  final List<(String, TsigTone)> tags;
  final WrapAlignment alignment;

  const TsigTagList({super.key, required this.tags, this.alignment = WrapAlignment.start});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: alignment,
      spacing: TsigSpace.sm,
      runSpacing: TsigSpace.sm,
      children: [
        for (final t in tags) TsigPill(t.$1, tone: t.$2),
      ],
    );
  }
}

/// Read-only labeled progress statistic (e.g. throughput / latency).
class TsigTelemetryTile extends StatelessWidget {
  final String label;
  final String value;
  final String? detail;
  final IconData? icon;
  final TsigTone tone;

  const TsigTelemetryTile({
    super.key,
    required this.label,
    required this.value,
    this.detail,
    this.icon,
    this.tone = TsigTone.neutral,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final roles = TsigTones.of(context, tone);
    return Container(
      padding: const EdgeInsets.all(TsigSpace.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: TsigShapes.rMd,
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: TsigSizes.iconSm, color: roles.accent),
                TsigSpace.hXs,
              ],
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          TsigSpace.vSm,
          Text(value, style: theme.textTheme.titleMediumEmphasized),
          if (detail != null) ...[
            TsigSpace.vXxs,
            Text(
              detail!,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

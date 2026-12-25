/// Text statistics and character frequency tools.
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../controller/workspace_controller.dart';
import '../../../view/data/tsig_data.dart';
import '../../../view/foundation/tsig_surface.dart';
import '../../../view/tokens/tsig_tokens.dart';
import '../../../view/tokens/tsig_tones.dart';
import '../tool_registry.dart';

class TextStatsToolPage extends StatelessWidget {
  const TextStatsToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final text = state.text;
    final runes = text.runes.toList();
    final content = runes.where((c) => c != 0x20 && c != 0x0A && c != 0x0D).toList();
    final unique = content.toSet();
    final cjk = content.where((c) => c >= 0x4E00 && c <= 0x9FFF).length;
    final lines = text.isEmpty ? 0 : text.split('\n').length;
    final missing = state.layout?.missing ?? const <int>[];
    final coverage = unique.isEmpty ? 1.0 : (unique.length - missing.length) / unique.length;
    return TsigToolScaffold(
      title: '文本统计',
      subtitle: '针对创作台当前文本的字符、行数与缺字分析',
      icon: Icons.text_fields,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(label: '总字符', value: '${runes.length}', icon: Icons.text_fields, tone: TsigTone.primary),
              TsigStatCard(label: '去空白字符', value: '${content.length}', icon: Icons.space_bar, tone: TsigTone.secondary),
              TsigStatCard(label: '唯一字符', value: '${unique.length}', icon: Icons.category_outlined, tone: TsigTone.tertiary),
              TsigStatCard(label: '汉字数', value: '$cjk', icon: Icons.translate, tone: TsigTone.primary),
              TsigStatCard(label: '行数', value: '$lines', icon: Icons.format_list_numbered, tone: TsigTone.secondary),
              TsigStatCard(
                label: '缺字',
                value: '${missing.length}',
                icon: Icons.warning_amber_rounded,
                tone: missing.isEmpty ? TsigTone.tertiary : TsigTone.danger,
                helper: missing.isEmpty ? '当前字体覆盖完整' : '到字库工坊查看缺字',
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '当前字体覆盖率',
            subtitle: '去重后的字符中，有多少能被当前字库绘制',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TsigProgressRow(
                  label: '覆盖 ${unique.length - missing.length} / ${unique.length} 个唯一字符',
                  value: coverage,
                  trailing: '${(coverage * 100).toStringAsFixed(1)}%',
                ),
                TsigSpace.vMd,
                Wrap(
                  spacing: TsigSpace.sm,
                  runSpacing: TsigSpace.sm,
                  children: [
                    TsigPill('字体 ${state.selectedFont?.displayName ?? '—'}', tone: TsigTone.neutral),
                    TsigPill('字形 ${state.selectedFont?.font.length ?? 0}', tone: TsigTone.neutral),
                    if (missing.isNotEmpty) TsigPill('缺 ${missing.length} 字', tone: TsigTone.danger),
                  ],
                ),
                if (missing.isNotEmpty) ...[
                  TsigSpace.vMd,
                  Wrap(
                    spacing: TsigSpace.xs,
                    runSpacing: TsigSpace.xs,
                    children: [
                      for (final cp in missing.take(80))
                        Chip(label: Text(String.fromCharCode(cp)), visualDensity: VisualDensity.compact),
                    ],
                  ),
                ],
              ],
            ),
          ),
          TsigSpace.vLg,
          _CharacterFrequencySection(text: text),
          TsigSpace.vLg,
          const TsigToolIntro(
            text: '统计基于 Unicode 码点（runes），空格与换行在「去空白字符」中剔除；缺字只针对当前选中的主字体，实际排版会按加载顺序自动回退。',
            chips: [('只读', TsigTone.neutral), ('按当前文本', TsigTone.primary)],
          ),
        ],
      ),
    );
  }
}

class CharacterFrequencyToolPage extends StatelessWidget {
  const CharacterFrequencyToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    return TsigToolScaffold(
      title: '字符频率',
      subtitle: '统计当前文本中出现最多的字符，辅助检查重复与排版',
      icon: Icons.bar_chart,
      tone: TsigTone.secondary,
      child: _CharacterFrequencySection(text: state.text, expanded: true),
    );
  }
}

class _CharacterFrequencySection extends StatelessWidget {
  final String text;
  final bool expanded;

  const _CharacterFrequencySection({required this.text, this.expanded = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final counts = <int, int>{};
    for (final cp in text.runes) {
      if (cp == 0x20 || cp == 0x0A || cp == 0x0D) continue;
      counts[cp] = (counts[cp] ?? 0) + 1;
    }
    final entries = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final top = entries.take(14).toList();
    return TsigSectionCard(
      title: '高频字符',
      subtitle: entries.isEmpty ? '当前没有可统计的字符' : '共 ${entries.length} 种字符 · 显示前 ${top.length} 种',
      trailing: TsigPill('${text.runes.length} 字符', tone: TsigTone.neutral),
      child: top.isEmpty
          ? Text('在创作台输入文字后，这里会显示频率柱状图。', style: theme.textTheme.bodySmall)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TsigBarMeter(
                  values: [for (final e in top) e.value.toDouble()],
                  labels: [for (final e in top) String.fromCharCode(e.key)],
                  height: expanded ? 180 : 130,
                  tone: TsigTone.primary,
                ),
                TsigSpace.vMd,
                Wrap(
                  spacing: TsigSpace.sm,
                  runSpacing: TsigSpace.sm,
                  children: [
                    for (final e in top.take(8)) TsigPill('${String.fromCharCode(e.key)} × ${e.value}', tone: TsigTone.neutral),
                  ],
                ),
              ],
            ),
    );
  }
}

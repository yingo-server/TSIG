/// Font specimen — MD3E typographic specimen sheet for the selected gfont.
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../controller/workspace_controller.dart';
import '../../../domain/font/gfont_models.dart';
import '../../view/charts/tsig_charts.dart';
import '../../view/components/tsig_advanced.dart';
import '../../view/data/tsig_data.dart';
import '../../view/domain/glyph_view.dart';
import '../../view/foundation/tsig_buttons.dart';
import '../../view/foundation/tsig_surface.dart';
import '../../view/inputs/tsig_inputs.dart';
import '../../view/layout/tsig_layout.dart';
import '../../view/tokens/tsig_tokens.dart';
import '../../view/tokens/tsig_tones.dart';
import '../toolbox/tool_catalog.dart';
import '../toolbox/tool_registry.dart';

class FontSpecimenPage extends StatefulWidget {
  const FontSpecimenPage({super.key});

  @override
  State<FontSpecimenPage> createState() => _FontSpecimenPageState();
}

class _FontSpecimenPageState extends State<FontSpecimenPage> {
  final TextEditingController _phrase = TextEditingController(text: '永和九年，岁在癸丑，暮春之初');
  final TextEditingController _single = TextEditingController(text: '永');
  bool _showBoxes = true;

  @override
  void dispose() {
    _phrase.dispose();
    _single.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final selected = state.selectedFont;
    if (selected == null) {
      return const TsigToolScaffold(
        title: '字体样张',
        subtitle: '生成字体样张：单字、常用字、笔画密度与结构',
        icon: Icons.article_outlined,
        child: TsigEmptyState(title: '还没有字库', body: '先到字库工坊导入 .gfont 或 .tfont。'),
      );
    }
    final font = selected.font;
    final glyphs = font.glyphs;
    final stats = _FontStats.from(font);
    final phrase = _phrase.text.isEmpty ? '永和九年' : _phrase.text;
    final missing = phrase.runes.where((c) => glyphs[c] == null).toList();
    return TsigToolScaffold(
      title: '字体样张',
      subtitle: '${selected.displayName} · ${font.length} 字形 · ${selected.format.toUpperCase()}',
      icon: Icons.article_outlined,
      tone: TsigTone.secondary,
      maxWidth: 1160,
      actions: [
        TsigOutlinedButton(
          label: '打开字库体检',
          icon: Icons.monitor_heart_outlined,
          size: TsigButtonSize.small,
          onPressed: () {
            final tools = buildTsigTools();
            final entry = tools.firstWhere((t) => t.id == 'font-health');
            Navigator.of(context).push(MaterialPageRoute<void>(builder: entry.builder));
          },
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigCard(
            variant: TsigCardVariant.tonal,
            tone: TsigTone.secondary,
            padding: const EdgeInsets.all(TsigSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('字体样张', style: Theme.of(context).textTheme.labelLargeEmphasized?.copyWith(color: Theme.of(context).colorScheme.onSecondaryContainer, letterSpacing: 1.4)),
                          TsigSpace.vSm,
                          Text(selected.displayName, style: Theme.of(context).textTheme.displaySmallEmphasized?.copyWith(color: Theme.of(context).colorScheme.onSecondaryContainer)),
                          TsigSpace.vXs,
                          Text(
                            '${font.meta.author.isEmpty ? '未知作者' : font.meta.author} · v${font.meta.version} · ${font.meta.typeName}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSecondaryContainer),
                          ),
                        ],
                      ),
                    ),
                    TsigPill('${font.length} 字形', tone: TsigTone.primary, emphasized: true),
                  ],
                ),
                TsigSpace.vMd,
                Wrap(
                  spacing: TsigSpace.sm,
                  runSpacing: TsigSpace.sm,
                  children: [
                    TsigPill('boundary ${font.meta.boundary}', tone: TsigTone.neutral),
                    TsigPill('中位字高 ${stats.medianHeight.toStringAsFixed(0)}', tone: TsigTone.tertiary),
                    TsigPill('中位字宽 ${stats.medianWidth.toStringAsFixed(0)}', tone: TsigTone.tertiary),
                    TsigPill('平均笔画 ${stats.averageStrokes.toStringAsFixed(1)}', tone: TsigTone.neutral),
                    TsigPill('贝塞尔 ${stats.bezierGlyphs}', tone: TsigTone.secondary),
                  ],
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '单字样张',
            subtitle: '输入一个或多个字，观察笔画、结构与比例',
            trailing: FilterChip(
              label: const Text('参考框'),
              selected: _showBoxes,
              onSelected: (v) => setState(() => _showBoxes = v),
            ),
            child: Column(
              children: [
                TsigTextField(
                  label: '单字',
                  controller: _single,
                  prefixIcon: Icons.text_fields,
                  onChanged: (_) => setState(() {}),
                ),
                TsigSpace.vMd,
                Wrap(
                  spacing: TsigSpace.lg,
                  runSpacing: TsigSpace.lg,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final cp in _single.text.runes.take(12))
                      Column(
                        children: [
                          if (glyphs[cp] != null)
                            GlyphView(glyph: glyphs[cp], size: 148, showGuides: _showBoxes)
                          else
                            MissingGlyphBox(cp, size: 148),
                          TsigSpace.vSm,
                          Text(String.fromCharCode(cp), style: Theme.of(context).textTheme.titleMediumEmphasized),
                          Text(
                            glyphs[cp] == null
                                ? '缺字 · U+${cp.toRadixString(16).toUpperCase()}'
                                : '${glyphs[cp]!.strokes.length} 笔 · ${glyphs[cp]!.rawPointCount} 点',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    if (_single.text.isEmpty)
                      Text('输入字符查看单字放大样张', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  ],
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '短句样张',
            subtitle: '按当前字体字形绘制，缺字以红色框标出',
            child: Column(
              children: [
                TsigTextField(
                  label: '样张短句',
                  controller: _phrase,
                  prefixIcon: Icons.short_text,
                  onChanged: (_) => setState(() {}),
                ),
                TsigSpace.vMd,
                Text(
                  '缺字 ${missing.length} / ${phrase.runes.length}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(color: missing.isEmpty ? Theme.of(context).colorScheme.tertiary : Theme.of(context).colorScheme.error),
                ),
                TsigSpace.vMd,
                Wrap(
                  spacing: TsigSpace.sm,
                  runSpacing: TsigSpace.sm,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final cp in phrase.runes)
                      if (glyphs[cp] != null)
                        GlyphView(glyph: glyphs[cp], size: 76, showGuides: false)
                      else
                        MissingGlyphBox(cp, size: 76),
                  ],
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '结构分析',
            subtitle: '笔画数、包围盒与密度分布',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TsigHorizontalBars(
                  data: [
                    ('平均笔画', stats.averageStrokes),
                    ('中位笔画', stats.medianStrokes.toDouble()),
                    ('最多笔画', stats.maxStrokes.toDouble()),
                    ('最少笔画', stats.minStrokes.toDouble()),
                  ],
                  tone: TsigTone.primary,
                  format: (v) => v.toStringAsFixed(1),
                  showRank: false,
                ),
                TsigSpace.vLg,
                TsigHistogram(
                  bins: stats.strokeBuckets,
                  tone: TsigTone.secondary,
                  height: 150,
                  tooltipFormat: (v) => '${v.toStringAsFixed(0)} 字',
                ),
                TsigSpace.vMd,
                TsigPropertyList(
                  icon: Icons.info_outline,
                  items: [
                    ('字形总数', '${font.length}'),
                    ('解析警告', '${font.warnings.length}'),
                    ('非压缩字形', '${font.nonZipped}'),
                    ('中位宽高比', stats.medianWidth <= 0 ? '—' : (stats.medianHeight / stats.medianWidth).toStringAsFixed(2)),
                    ('容器', font.meta.container),
                  ],
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          const TsigToolIntro(
            text: '样张直接读取当前字库的字形笔画，不依赖系统字体。若短句缺字过多，建议到字库工坊导入补字库或切换主字体。',
            chips: [('只读', TsigTone.neutral), ('笔画渲染', TsigTone.secondary)],
          ),
        ],
      ),
    );
  }
}

class _FontStats {
  final double medianHeight;
  final double medianWidth;
  final double averageStrokes;
  final int medianStrokes;
  final int maxStrokes;
  final int minStrokes;
  final int bezierGlyphs;
  final List<(String, double)> strokeBuckets;

  const _FontStats({
    required this.medianHeight,
    required this.medianWidth,
    required this.averageStrokes,
    required this.medianStrokes,
    required this.maxStrokes,
    required this.minStrokes,
    required this.bezierGlyphs,
    required this.strokeBuckets,
  });

  static _FontStats from(GFont font) {
    final heights = <double>[];
    final widths = <double>[];
    final strokes = <int>[];
    var bezier = 0;
    for (final g in font.glyphs.values) {
      final b = g.bounds;
      if (b != null && g.strokes.isNotEmpty) {
        heights.add(b.height);
        widths.add(b.width);
      }
      strokes.add(g.strokes.length);
      if (g.bezierCount > 0) bezier++;
    }
    double median(List<double> list) {
      if (list.isEmpty) return 0;
      final s = [...list]..sort();
      return s[s.length ~/ 2];
    }

    int medianInt(List<int> list) {
      if (list.isEmpty) return 0;
      final s = [...list]..sort();
      return s[s.length ~/ 2];
    }

    final buckets = List<double>.filled(8, 0);
    for (final s in strokes) {
      final idx = (s ~/ 3).clamp(0, 7);
      buckets[idx]++;
    }
    final labels = ['0-2', '3-5', '6-8', '9-11', '12-14', '15-17', '18-20', '21+'];
    final totalStrokes = strokes.isEmpty ? 0 : strokes.reduce((a, b) => a + b);
    return _FontStats(
      medianHeight: median(heights),
      medianWidth: median(widths),
      averageStrokes: strokes.isEmpty ? 0 : totalStrokes / strokes.length,
      medianStrokes: medianInt(strokes),
      maxStrokes: strokes.isEmpty ? 0 : strokes.reduce((a, b) => a > b ? a : b),
      minStrokes: strokes.isEmpty ? 0 : strokes.reduce((a, b) => a < b ? a : b),
      bezierGlyphs: bezier,
      strokeBuckets: [for (var i = 0; i < labels.length; i++) (labels[i], buckets[i])],
    );
  }
}

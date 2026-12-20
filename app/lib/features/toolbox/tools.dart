import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../core/app_state.dart';
import '../../core/layout/layout_engine.dart';
import '../../core/planner/path_planner.dart';
import '../../core/protocol/machine_models.dart';
import '../../widgets/tsig_widgets.dart';

class ToolEntry {
  final String id;
  final String title;
  final String subtitle;
  final String group;
  final TsigIconSpec icon;
  final List<String> keywords;
  final WidgetBuilder builder;

  const ToolEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.group,
    required this.icon,
    required this.keywords,
    required this.builder,
  });
}

class ToolScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final TsigIconSpec icon;
  final Widget child;

  const ToolScaffold({
    super.key,
    required this.title,
    this.subtitle = '',
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            IconBadge(icon, size: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                  if (subtitle.isNotEmpty)
                    Text(subtitle, style: Theme.of(context).textTheme.bodySmall, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: child,
          ),
        ),
      ),
    );
  }
}

List<ToolEntry> buildToolRegistry() => [
      ToolEntry(
        id: 'paper-sizes',
        title: '纸张规格库',
        subtitle: 'A4 / 16K / 春联 / 福字 / 奖状，一键套用',
        group: '排版与纸张',
        icon: TsigIcons.mdiRuler,
        keywords: const ['纸', '尺寸', 'A4', '春联', '福字', '奖状', '明信片', '纸张'],
        builder: (_) => const ToolScaffold(title: '纸张规格库', icon: TsigIcons.mdiRuler, child: PaperSizesTool()),
      ),
      ToolEntry(
        id: 'templates',
        title: '模板与文案',
        subtitle: '春联、信札、奖状与点石成金文案',
        group: '排版与纸张',
        icon: TsigIcons.mdiTemplate,
        keywords: const ['模板', '春联', '信', '奖状', '请柬', '文案'],
        builder: (_) => const ToolScaffold(title: '模板与文案', icon: TsigIcons.mdiTemplate, child: TemplatesTool()),
      ),
      ToolEntry(
        id: 'text-stats',
        title: '文本统计',
        subtitle: '字数、行数、去重、缺字检查',
        group: '生成与检查',
        icon: TsigIcons.mdiText,
        keywords: const ['字数', '统计', '去重', '缺字', '字符'],
        builder: (_) => const ToolScaffold(title: '文本统计', icon: TsigIcons.mdiText, child: TextStatsTool()),
      ),
      ToolEntry(
        id: 'font-health',
        title: '字库体检',
        subtitle: '覆盖、缺字、解析警告',
        group: '生成与检查',
        icon: TsigIcons.mdiHealth,
        keywords: const ['字库', '字体', '体检', '缺字', '覆盖'],
        builder: (_) => const ToolScaffold(title: '字库体检', icon: TsigIcons.mdiHealth, child: FontHealthTool()),
      ),
      ToolEntry(
        id: 'gcode-analyzer',
        title: 'G-code 分析器',
        subtitle: '行数、路径长度、预计时间',
        group: 'G-code',
        icon: TsigIcons.mdiCode,
        keywords: const ['G-code', 'Gcode', '分析', '路径', '时间', 'GRBL'],
        builder: (_) => const ToolScaffold(title: 'G-code 分析器', icon: TsigIcons.mdiCode, child: GCodeAnalyzerTool()),
      ),
      ToolEntry(
        id: 'gcode-viewer',
        title: '轨迹模拟器',
        subtitle: '把 G-code 画成空走 / 走笔轨迹',
        group: 'G-code',
        icon: TsigIcons.mdiTransform,
        keywords: const ['G-code', '模拟', '预览', '轨迹', 'GRBL'],
        builder: (_) => const ToolScaffold(title: '轨迹模拟器', icon: TsigIcons.mdiTransform, child: GCodeViewerTool()),
      ),
      ToolEntry(
        id: 'time-estimator',
        title: '时间估算器',
        subtitle: '当前作业的走笔、空走与抬落笔时间',
        group: 'G-code',
        icon: TsigIcons.mdiTimer,
        keywords: const ['时间', '估算', '速度', '进给'],
        builder: (_) => const ToolScaffold(title: '时间估算器', icon: TsigIcons.mdiTimer, child: TimeEstimatorTool()),
      ),
      ToolEntry(
        id: 'stroke-optimizer',
        title: '笔画排序优化',
        subtitle: '对比最近邻排序前后的空走距离',
        group: 'G-code',
        icon: TsigIcons.wand,
        keywords: const ['笔画', '排序', '优化', '空走', '最近邻'],
        builder: (_) => const ToolScaffold(title: '笔画排序优化', icon: TsigIcons.wand, child: StrokeOptimizerTool()),
      ),
      ToolEntry(
        id: 'unit-converter',
        title: '单位换算',
        subtitle: 'mm ↔ inch ↔ pt，进给速度换算',
        group: '通用',
        icon: TsigIcons.mdiCalculator,
        keywords: const ['单位', '换算', '毫米', '英寸', '点', 'pt', 'inch'],
        builder: (_) => const ToolScaffold(title: '单位换算', icon: TsigIcons.mdiCalculator, child: UnitConverterTool()),
      ),
      ToolEntry(
        id: 'coordinate',
        title: '坐标与轴变换',
        subtitle: '翻转 X/Y、交换 XY、偏移',
        group: '通用',
        icon: TsigIcons.mdiTransform,
        keywords: const ['坐标', '翻转', '镜像', '交换', '偏移', '轴'],
        builder: (_) => const ToolScaffold(title: '坐标与轴变换', icon: TsigIcons.mdiTransform, child: CoordinateTool()),
      ),
      ToolEntry(
        id: 'firmware-matrix',
        title: '固件兼容矩阵',
        subtitle: 'GRBL / Marlin / K_AT / EBB 能力对照',
        group: '参考',
        icon: TsigIcons.mdiMatrix,
        keywords: const ['固件', 'GRBL', 'Marlin', 'K_AT', 'EBB', '兼容'],
        builder: (_) => const ToolScaffold(title: '固件兼容矩阵', icon: TsigIcons.mdiMatrix, child: FirmwareMatrixTool()),
      ),
      ToolEntry(
        id: 'about',
        title: '关于与协议',
        subtitle: 'TSIG 版本、白皮书与可信度说明',
        group: '参考',
        icon: TsigIcons.mdiInfo,
        keywords: const ['关于', '版本', '协议', '白皮书', 'TSIG'],
        builder: (_) => const ToolScaffold(title: '关于与协议', icon: TsigIcons.mdiInfo, child: AboutTool()),
      ),
    ];

// ---------------------------------------------------------------------------
// Paper sizes
// ---------------------------------------------------------------------------

class _PaperPreset {
  final String name;
  final double w;
  final double h;
  final String note;
  const _PaperPreset(this.name, this.w, this.h, this.note);
}

class PaperSizesTool extends StatelessWidget {
  const PaperSizesTool({super.key});

  static const presets = [
    _PaperPreset('A4', 210, 297, '通用文档'),
    _PaperPreset('A5', 148, 210, '手账 / 小册子'),
    _PaperPreset('B5', 176, 250, '笔记本'),
    _PaperPreset('16K', 185, 260, '试卷 / 教案'),
    _PaperPreset('信纸', 140, 210, '竖版信笺'),
    _PaperPreset('明信片', 148, 100, '横版'),
    _PaperPreset('奖状', 297, 210, '横版 A4'),
    _PaperPreset('福字', 40, 40, '斗方'),
    _PaperPreset('春联', 20, 120, '单联；横批可另建 80×20'),
    _PaperPreset('书签', 5, 15, '长条'),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          title: '当前页面',
          icon: TsigIcons.mdiRuler,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusPill('${state.page.widthMm.toStringAsFixed(0)} × ${state.page.heightMm.toStringAsFixed(0)} mm', color: TsigColors.gold),
              StatusPill('分栏 ${state.page.columns}', color: TsigColors.jade),
              StatusPill(state.page.hasGrid ? '格子 ${state.page.gridCols}×${state.page.gridRows}' : '无格子', color: TsigColors.goldDeep),
            ],
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(builder: (context, c) {
          final cols = c.maxWidth >= 800 ? 3 : 2;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: presets.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.2,
            ),
            itemBuilder: (context, i) {
              final p = presets[i];
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => context.read<AppState>().setPage(state.page.copyWith(widthMm: p.w, heightMm: p.h)),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        IconBadge(TsigIcons.mdiRuler, size: 36),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                              Text('${p.w.toStringAsFixed(0)} × ${p.h.toStringAsFixed(0)} mm · ${p.note}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        }),
        const SizedBox(height: 12),
        Text('提示：春联横批、信封等特殊尺寸可在「创作台 → 页面」里直接输入宽高。', style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Templates
// ---------------------------------------------------------------------------

class _TemplatePreset {
  final String name;
  final String text;
  final double w;
  final double h;
  final double fontSize;
  final int gridCols;
  final int gridRows;
  final TextAlignH align;
  const _TemplatePreset(this.name, this.text, this.w, this.h, this.fontSize,
      {this.gridCols = 0, this.gridRows = 0, this.align = TextAlignH.left});
}

class TemplatesTool extends StatelessWidget {
  const TemplatesTool({super.key});

  static const templates = [
    _TemplatePreset('点石成金 · 演示', '点石成金\nTransmuting Stone into Gold', 210, 297, 14),
    _TemplatePreset('斗方 · 福', '福', 40, 40, 26, gridCols: 1, gridRows: 1, align: TextAlignH.center),
    _TemplatePreset('春联 · 上联', '春风得意马蹄疾', 20, 120, 14, align: TextAlignH.center),
    _TemplatePreset('信笺', '见字如面：\n\n\n\n顺颂时祺。', 140, 210, 10),
    _TemplatePreset('请柬', '谨定于\n公历二〇二六年十二月二十日\n举行雅集\n敬请光临', 148, 100, 8, align: TextAlignH.center),
    _TemplatePreset('奖状', '奖 状\n\n\n特发此状，以资鼓励。', 297, 210, 16, align: TextAlignH.center),
    _TemplatePreset('田字格练字', '永和九年岁在癸丑', 185, 260, 16, gridCols: 10, gridRows: 8, align: TextAlignH.center),
    _TemplatePreset('明信片', '收件人：\n地址：\n邮编：', 148, 100, 7),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Column(
      children: [
        for (final t in templates) ...[
          Card(
            child: ListTile(
              leading: IconBadge(TsigIcons.mdiTemplate, size: 40),
              title: Text(t.name, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('${t.w.toStringAsFixed(0)}×${t.h.toStringAsFixed(0)} mm · 字号 ${t.fontSize} mm${t.gridCols > 0 ? ' · 格子 ${t.gridCols}×${t.gridRows}' : ''}'),
              trailing: FilledButton(
                onPressed: () {
                  final s = context.read<AppState>();
                  s.setText(t.text);
                  s.setTextSpec(state.textSpec.copyWith(fontSizeMm: t.fontSize, align: t.align));
                  s.setPage(state.page.copyWith(
                    widthMm: t.w,
                    heightMm: t.h,
                    gridCols: t.gridCols,
                    gridRows: t.gridRows,
                    columns: 1,
                  ));
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('已套用模板：${t.name}')));
                },
                child: const Text('套用'),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Text stats
// ---------------------------------------------------------------------------

class TextStatsTool extends StatelessWidget {
  const TextStatsTool({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final text = state.text;
    final runes = text.runes.toList();
    final noSpace = runes.where((c) => c != 0x20 && c != 0x0A && c != 0x0D).toList();
    final unique = noSpace.toSet();
    final cjk = noSpace.where((c) => c >= 0x4E00 && c <= 0x9FFF).length;
    final lines = text.isEmpty ? 0 : text.split('\n').length;
    final missing = state.layout?.missing ?? const <int>[];
    Widget row(String k, String v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              SizedBox(width: 140, child: Text(k, style: Theme.of(context).textTheme.bodySmall)),
              Expanded(child: SelectableText(v, style: const TextStyle(fontWeight: FontWeight.w700))),
            ],
          ),
        );
    return SectionCard(
      title: '当前书写内容',
      subtitle: '统计默认针对创作台中的文本与当前字库',
      icon: TsigIcons.mdiText,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row('总字符数（含空白）', '${runes.length}'),
          row('去空白字符数', '${noSpace.length}'),
          row('唯一字符数', '${unique.length}'),
          row('汉字数', '$cjk'),
          row('行数', '$lines'),
          row('缺字数', '${missing.length}'),
          if (missing.isNotEmpty) row('缺字', missing.take(80).map((e) => String.fromCharCode(e)).join(' ')),
          const SizedBox(height: 8),
          const Text('长文本可直接在创作台编辑；本工具只读统计，不修改内容。'),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Font health
// ---------------------------------------------------------------------------

class FontHealthTool extends StatelessWidget {
  const FontHealthTool({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final font = state.selectedFont;
    final theme = Theme.of(context);
    if (font == null) return const Text('未加载字库');
    final g = font.font;
    final missing = g.missingIn(state.text);
    final emptyGlyphs = g.glyphs.values.where((e) => e.strokes.isEmpty).length;
    final bezier = g.glyphs.values.where((e) => e.bezierCount > 0).length;
    final heights = g.glyphs.values.map((e) => e.bounds?.height ?? 0).where((e) => e > 0).toList()..sort();
    final median = heights.isEmpty ? 0.0 : heights[heights.length ~/ 2];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          title: font.displayName,
          subtitle: '${font.fileName} · ${g.length} 字形',
          icon: TsigIcons.mdiHealth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusPill('版本 v${g.meta.version}', color: TsigColors.gold),
                  StatusPill('容器 ${g.meta.container}', color: TsigColors.jade),
                  StatusPill('空字形 $emptyGlyphs', color: emptyGlyphs > 0 ? TsigColors.cinnabar : TsigColors.jade),
                  StatusPill('含贝塞尔 $bezier', color: TsigColors.goldDeep),
                  StatusPill('中位字高 ${median.toStringAsFixed(0)}', color: const Color(0xFF7FA6C9)),
                ],
              ),
              const SizedBox(height: 12),
              Text('当前文本缺字：${missing.isEmpty ? '无' : missing.length}',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
              if (missing.isNotEmpty) ...[
                const SizedBox(height: 6),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final cp in missing.take(80)) Chip(label: Text(String.fromCharCode(cp))),
                ]),
              ],
              if (g.warnings.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('解析警告', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                for (final w in g.warnings) Text('· $w', style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// G-code analyzer
// ---------------------------------------------------------------------------

class GCodeAnalyzerTool extends StatefulWidget {
  const GCodeAnalyzerTool({super.key});

  @override
  State<GCodeAnalyzerTool> createState() => _GCodeAnalyzerToolState();
}

class _GCodeAnalyzerToolState extends State<GCodeAnalyzerTool> {
  final _controller = TextEditingController(
    text: 'G21\nG90\nG0 X0 Y0 F3000\nM3 S1000\nG1 X50 Y0 F1500\nG1 X50 Y30\nM5\nG0 X0 Y0',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parsed = parseGcode(_controller.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          maxLines: 10,
          minLines: 6,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
          decoration: tsigInput('粘贴 G-code', hint: 'G21 / G90 / G1 X.. Y.. F..'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: '分析结果',
          icon: TsigIcons.mdiCode,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusPill('总行 ${parsed.lines}', color: TsigColors.gold),
              StatusPill('移动 ${parsed.moves}', color: TsigColors.jade),
              StatusPill('G0 ${parsed.rapids}', color: TsigColors.goldDeep),
              StatusPill('G1 ${parsed.feeds}', color: TsigColors.jade),
              StatusPill('路径 ${parsed.distance.toStringAsFixed(1)} mm', color: const Color(0xFF7FA6C9)),
              StatusPill('预计 ${parsed.seconds.toStringAsFixed(1)} s', color: TsigColors.gold),
              if (parsed.errors > 0) StatusPill('无法解析 ${parsed.errors} 行', color: TsigColors.cinnabar),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text('器默认按 G90 绝对坐标统计；F 值沿用上一条移动。', style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class GcodeStats {
  final int lines, moves, rapids, feeds, errors;
  final double distance, seconds;
  const GcodeStats({
    this.lines = 0,
    this.moves = 0,
    this.rapids = 0,
    this.feeds = 0,
    this.errors = 0,
    this.distance = 0,
    this.seconds = 0,
  });
}

final _wordRe = RegExp(r'([A-Za-z])\s*(-?\d+(?:\.\d+)?)');

GcodeStats parseGcode(String source) {
  var x = 0.0, y = 0.0, feed = 1000.0;
  var moves = 0, rapids = 0, feeds = 0, errors = 0, lines = 0;
  var distance = 0.0, seconds = 0.0;
  for (final raw in source.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith(';') || line.startsWith('(')) continue;
    lines++;
    final words = <String, double>{};
    for (final m in _wordRe.allMatches(line)) {
      words[m.group(1)!.toUpperCase()] = double.parse(m.group(2)!);
    }
    if (words.containsKey('F') && words['F']! > 0) feed = words['F']!;
    final hasMove = words.containsKey('X') || words.containsKey('Y');
    final isG0 = RegExp(r'(^|\s)G0?0(?![0-9])', caseSensitive: false).hasMatch(line);
    final isG1 = RegExp(r'(^|\s)G0?1(?![0-9])', caseSensitive: false).hasMatch(line);
    if (hasMove && (isG0 || isG1)) {
      final nx = words['X'] ?? x;
      final ny = words['Y'] ?? y;
      final d = math.sqrt((nx - x) * (nx - x) + (ny - y) * (ny - y));
      distance += d;
      moves++;
      if (isG0) {
        rapids++;
        final f = words.containsKey('F') ? feed : 3000.0;
        if (f > 0) seconds += d / f * 60;
      } else {
        feeds++;
        if (feed > 0) seconds += d / feed * 60;
      }
      x = nx;
      y = ny;
    } else if (!isG0 && !isG1 && !RegExp(r'^[GMTFSXD]', caseSensitive: false).hasMatch(line) && line.isNotEmpty) {
      errors++;
    }
  }
  return GcodeStats(
    lines: lines,
    moves: moves,
    rapids: rapids,
    feeds: feeds,
    errors: errors,
    distance: distance,
    seconds: seconds,
  );
}

// ---------------------------------------------------------------------------
// G-code viewer
// ---------------------------------------------------------------------------

class GCodeViewerTool extends StatefulWidget {
  const GCodeViewerTool({super.key});

  @override
  State<GCodeViewerTool> createState() => _GCodeViewerToolState();
}

class _GCodeViewerToolState extends State<GCodeViewerTool> {
  final _controller = TextEditingController(
    text: 'G0 X0 Y0\nM3 S1000\nG1 X40 Y10 F1500\nG1 X60 Y50\nM5\nG0 X10 Y70\nM3 S1000\nG1 X90 Y70\nM5',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final segs = parseGcodeSegments(_controller.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          maxLines: 8,
          minLines: 5,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
          decoration: tsigInput('粘贴 G-code 查看轨迹'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: AspectRatio(
              aspectRatio: 1.4,
              child: CustomPaint(painter: _GcodePainter(segs)),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            StatusPill('走笔 ${segs.where((s) => s.penDown).length}', color: TsigColors.ink),
            StatusPill('空走 ${segs.where((s) => !s.penDown).length}', color: TsigColors.gold),
          ],
        ),
      ],
    );
  }
}

class GcodeSegment {
  final double x1, y1, x2, y2;
  final bool penDown;
  const GcodeSegment(this.x1, this.y1, this.x2, this.y2, this.penDown);
}

List<GcodeSegment> parseGcodeSegments(String source) {
  var x = 0.0, y = 0.0;
  var penDown = false;
  final out = <GcodeSegment>[];
  for (final raw in source.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith(';') || line.startsWith('(')) continue;
    final words = <String, double>{};
    for (final m in _wordRe.allMatches(line)) {
      words[m.group(1)!.toUpperCase()] = double.parse(m.group(2)!);
    }
    if (line.startsWith('M3') || line.startsWith('M03')) penDown = true;
    if (line.startsWith('M5') || line.startsWith('M05')) penDown = false;
    final hasMove = words.containsKey('X') || words.containsKey('Y');
    final isG0 = RegExp(r'(^|\s)G0?0(?![0-9])', caseSensitive: false).hasMatch(line);
    final isG1 = RegExp(r'(^|\s)G0?1(?![0-9])', caseSensitive: false).hasMatch(line);
    if (hasMove && (isG0 || isG1)) {
      final nx = words['X'] ?? x;
      final ny = words['Y'] ?? y;
      out.add(GcodeSegment(x, y, nx, ny, penDown && isG1));
      x = nx;
      y = ny;
    }
  }
  return out;
}

class _GcodePainter extends CustomPainter {
  final List<GcodeSegment> segments;
  _GcodePainter(this.segments);

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFFFFFDF7);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)), bg);
    if (segments.isEmpty) return;
    double minX = double.infinity, minY = double.infinity, maxX = -double.infinity, maxY = -double.infinity;
    for (final s in segments) {
      minX = math.min(minX, math.min(s.x1, s.x2));
      maxX = math.max(maxX, math.max(s.x1, s.x2));
      minY = math.min(minY, math.min(s.y1, s.y2));
      maxY = math.max(maxY, math.max(s.y1, s.y2));
    }
    final w = math.max(maxX - minX, 1e-6);
    final h = math.max(maxY - minY, 1e-6);
    const pad = 16.0;
    final scale = math.min((size.width - pad * 2) / w, (size.height - pad * 2) / h);
    final ox = (size.width - w * scale) / 2 - minX * scale;
    final oy = (size.height - h * scale) / 2 - minY * scale;
    final travel = Paint()
      ..color = TsigColors.gold.withValues(alpha: 0.55)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    final ink = Paint()
      ..color = TsigColors.ink
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final s in segments) {
      canvas.drawLine(
        Offset(s.x1 * scale + ox, s.y1 * scale + oy),
        Offset(s.x2 * scale + ox, s.y2 * scale + oy),
        s.penDown ? ink : travel,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GcodePainter oldDelegate) => oldDelegate.segments != segments;
}

// ---------------------------------------------------------------------------
// Time estimator
// ---------------------------------------------------------------------------

class TimeEstimatorTool extends StatelessWidget {
  const TimeEstimatorTool({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final path = state.toolpath;
    final theme = Theme.of(context);
    if (path == null) return const Text('还没有排版内容');
    final seconds = path.estimateSeconds(state.profile);
    return SectionCard(
      title: '当前作业估算',
      subtitle: '${state.profile.firmware.title} · 走笔 ${state.profile.drawFeed.round()} mm/min · 空走 ${state.profile.jogFeed.round()} mm/min',
      icon: TsigIcons.mdiTimer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusPill('笔画 ${path.strokes.length}', color: TsigColors.jade),
              StatusPill('走笔 ${path.drawLengthMm.toStringAsFixed(1)} mm', color: TsigColors.jade),
              StatusPill('空走 ${path.travelLengthMm.toStringAsFixed(1)} mm', color: TsigColors.gold),
              StatusPill('点数 ${path.pointCount}', color: TsigColors.goldDeep),
              StatusPill('约 ${seconds.toStringAsFixed(1)} s', color: const Color(0xFF7FA6C9)),
              StatusPill('约 ${(seconds / 60).toStringAsFixed(1)} min', color: TsigColors.cinnabar),
            ],
          ),
          const SizedBox(height: 12),
          Text('估算包含：走笔/空走时间、每笔抬落笔延时（${state.profile.pen.dwellDownMs.round()}+${state.profile.pen.dwellUpMs.round()} ms）与固定开销。实际时间取决于固件加减速与指令解析。',
              style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Stroke optimizer
// ---------------------------------------------------------------------------

class StrokeOptimizerTool extends StatelessWidget {
  const StrokeOptimizerTool({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final layout = state.layout;
    if (layout == null || layout.pages.isEmpty) return const Text('还没有排版内容');
    final raw = PathPlanner.fromLayout(layout: layout, profile: state.profile, optimizeOrder: false);
    final opt = PathPlanner.fromLayout(layout: layout, profile: state.profile, optimizeOrder: true);
    final saved = raw.travelLengthMm - opt.travelLengthMm;
    return SectionCard(
      title: '最近邻笔画排序',
      subtitle: '会改变实际笔顺，但可显著减少抬笔空走',
      icon: TsigIcons.wand,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusPill('原始空走 ${raw.travelLengthMm.toStringAsFixed(1)} mm', color: TsigColors.goldDeep),
              StatusPill('优化空走 ${opt.travelLengthMm.toStringAsFixed(1)} mm', color: TsigColors.jade),
              StatusPill('节省 ${saved.toStringAsFixed(1)} mm', color: saved >= 0 ? TsigColors.jade : TsigColors.cinnabar),
              StatusPill('原始总预计 ${raw.estimateSeconds(state.profile).toStringAsFixed(1)} s', color: TsigColors.gold),
              StatusPill('优化总预计 ${opt.estimateSeconds(state.profile).toStringAsFixed(1)} s', color: TsigColors.jade),
            ],
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('在创作台启用笔画顺序优化'),
            value: state.optimizeOrder,
            onChanged: (v) => context.read<AppState>().setOptimizeOrder(v),
          ),
          Text('提示：书法/手写字体通常有既定笔顺；印刷体、图案字与大幅面作业更适合开启。', style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Unit converter
// ---------------------------------------------------------------------------

class UnitConverterTool extends StatefulWidget {
  const UnitConverterTool({super.key});

  @override
  State<UnitConverterTool> createState() => _UnitConverterToolState();
}

class _UnitConverterToolState extends State<UnitConverterTool> {
  final _mm = TextEditingController(text: '25.4');
  final _inch = TextEditingController(text: '1');
  final _pt = TextEditingController(text: '72');

  @override
  void dispose() {
    _mm.dispose();
    _inch.dispose();
    _pt.dispose();
    super.dispose();
  }

  void _setFromMm(double mm) {
    _inch.text = (mm / 25.4).toStringAsFixed(4);
    _pt.text = (mm / 25.4 * 72).toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionCard(
          title: '长度换算',
          subtitle: '1 inch = 25.4 mm = 72 pt',
          icon: TsigIcons.mdiCalculator,
          child: Column(
            children: [
              TextField(
                controller: _mm,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: tsigInput('毫米 mm'),
                onChanged: (v) {
                  final d = double.tryParse(v);
                  if (d != null) setState(() => _setFromMm(d));
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _inch,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: tsigInput('英寸 inch'),
                onChanged: (v) {
                  final d = double.tryParse(v);
                  if (d != null) setState(() {
                    _mm.text = (d * 25.4).toStringAsFixed(3);
                    _pt.text = (d * 72).toStringAsFixed(2);
                  });
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _pt,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: tsigInput('点 pt'),
                onChanged: (v) {
                  final d = double.tryParse(v);
                  if (d != null) setState(() {
                    _inch.text = (d / 72).toStringAsFixed(4);
                    _mm.text = (d / 72 * 25.4).toStringAsFixed(3);
                  });
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: '进给速度换算',
          subtitle: 'mm/min ↔ mm/s ↔ inch/min',
          icon: TsigIcons.mdiTimer,
          child: const _FeedConverter(),
        ),
      ],
    );
  }
}

class _FeedConverter extends StatefulWidget {
  const _FeedConverter();

  @override
  State<_FeedConverter> createState() => _FeedConverterState();
}

class _FeedConverterState extends State<_FeedConverter> {
  double _mmPerMin = 1500;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LabeledSlider(
          label: 'mm/min',
          value: _mmPerMin.clamp(60, 12000).toDouble(),
          min: 60,
          max: 12000,
          format: (v) => v.toStringAsFixed(0),
          onChanged: (v) => setState(() => _mmPerMin = v),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            StatusPill('${_mmPerMin.toStringAsFixed(0)} mm/min', color: TsigColors.gold),
            StatusPill('${(_mmPerMin / 60).toStringAsFixed(2)} mm/s', color: TsigColors.jade),
            StatusPill('${(_mmPerMin / 25.4).toStringAsFixed(1)} inch/min', color: TsigColors.goldDeep),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Coordinate transform
// ---------------------------------------------------------------------------

class CoordinateTool extends StatelessWidget {
  const CoordinateTool({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final p = state.profile;
    void update(MachineProfile np) => context.read<AppState>().setProfile(np);
    return SectionCard(
      title: '机器坐标变换',
      subtitle: '变换在生成路径时应用，不会修改字库或页面尺寸',
      icon: TsigIcons.mdiTransform,
      child: Column(
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('翻转 X 轴'),
            value: p.invertX,
            onChanged: (v) => update(p.copyWith(invertX: v)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('翻转 Y 轴'),
            value: p.invertY,
            onChanged: (v) => update(p.copyWith(invertY: v)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('交换 X / Y 轴'),
            value: p.swapXY,
            onChanged: (v) => update(p.copyWith(swapXY: v)),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  key: ValueKey('ox-${p.offsetX}'),
                  initialValue: p.offsetX.toStringAsFixed(1),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: tsigInput('X 偏移 mm'),
                  onChanged: (v) {
                    final d = double.tryParse(v);
                    if (d != null) update(p.copyWith(offsetX: d));
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  key: ValueKey('oy-${p.offsetY}'),
                  initialValue: p.offsetY.toStringAsFixed(1),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: tsigInput('Y 偏移 mm'),
                  onChanged: (v) {
                    final d = double.tryParse(v);
                    if (d != null) update(p.copyWith(offsetY: d));
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text('当前：X ${p.invertX ? '翻转' : '正常'} · Y ${p.invertY ? '翻转' : '正常'} · ${p.swapXY ? 'XY 交换' : 'XY 不交换'} · 偏移 (${p.offsetX.toStringAsFixed(1)}, ${p.offsetY.toStringAsFixed(1)}) mm',
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Firmware matrix
// ---------------------------------------------------------------------------

class FirmwareMatrixTool extends StatelessWidget {
  const FirmwareMatrixTool({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = const [
      ['能力', 'GRBL', 'Marlin', 'K_AT', 'EBB'],
      ['握手', 'Grbl 横幅 / \$\$', 'M115', 'M115 + K_AT', 'V / R'],
      ['流控', 'ok + 字符计数', '逐行 ok + Resend', '同 Marlin', 'XM 时长节流'],
      ['笔控', 'M3/M5, Z 轴', 'M280 / Z / E / Fan', 'G1G90 E0.2/6', 'SP,0/1'],
      ['状态', '? 实时状态', '无统一状态行', 'paper ready', 'QS'],
      ['设置', '\$30/\$31/\$6', '本地参数', '本地参数', 'SC,4/5/11/12'],
      ['断点续写', '检查点', 'Resend:N', '同 Marlin', '队列续发'],
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(TsigColors.gold.withValues(alpha: 0.12)),
        columns: [for (final c in rows.first) DataColumn(label: Text(c, style: const TextStyle(fontWeight: FontWeight.w800)))],
        rows: [
          for (final r in rows.skip(1))
            DataRow(cells: [
              for (final cell in r)
                DataCell(Text(cell, style: theme.textTheme.bodySmall)),
            ]),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// About
// ---------------------------------------------------------------------------

class AboutTool extends StatelessWidget {
  const AboutTool({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const BrandMark(size: 80),
                const SizedBox(height: 12),
                Text('TSIG · 点石成金', style: kSerifTitle.copyWith(fontSize: 24)),
                const SizedBox(height: 4),
                Text('Transmuting Stone into Gold', style: theme.textTheme.bodyMedium?.copyWith(color: TsigColors.gold, letterSpacing: 2)),
                const SizedBox(height: 12),
                const Text('v0.1.0 · Flutter 全平台', style: TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: '可信度分级',
          icon: TsigIcons.mdiInfo,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('A · 已验证：GRBL/Marlin/EBB 官方规范；本仓库样本与 CI 反编译产物。', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 6),
              Text('B · 社区交叉验证：两个独立开源实现一致（CNCDraw、writing-machine、kvenjoy_utils 等）。', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 6),
              Text('C · 推导/扩展：TSIG-OFF 帧协议、UDP 发现、断点续写检查点、自适应窗口（默认关闭/可回退）。', style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: '协议与文档',
          icon: TsigIcons.book,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('docs/whitepaper/TSIG-Protocol-Whitepaper.md — 通信规范白皮书', style: theme.textTheme.bodySmall),
              Text('docs/whitepaper/gfont-format.md — gfont v3–v8 + enjoy 格式规范', style: theme.textTheme.bodySmall),
              Text('docs/whitepaper/CREDIBILITY.md — 来源与可信度档案', style: theme.textTheme.bodySmall),
              Text('docs/FEATURES.md — 包罗万象的工具箱功能总表', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

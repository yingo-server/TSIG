/// G-code analysis, viewer, estimation and TSIG-OFF preview tools.
library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../controller/workspace_controller.dart';
import '../../../../domain/layout/path_planner.dart';
import '../../../../domain/protocol/machine_models.dart';
import '../../../view/data/tsig_data.dart';
import '../../../view/foundation/tsig_buttons.dart';
import '../../../view/foundation/tsig_surface.dart';
import '../../../view/inputs/tsig_inputs.dart';
import '../../../view/tokens/tsig_tokens.dart';
import '../../../view/tokens/tsig_tones.dart';
import '../tool_registry.dart';

// ---------------------------------------------------------------------------
// Parsing
// ---------------------------------------------------------------------------

class GcodeStats {
  final int lines;
  final int moves;
  final int rapids;
  final int feeds;
  final int errors;
  final int dwells;
  final int penCommands;
  final int unknown;
  final double distance;
  final double seconds;

  const GcodeStats({
    this.lines = 0,
    this.moves = 0,
    this.rapids = 0,
    this.feeds = 0,
    this.errors = 0,
    this.dwells = 0,
    this.penCommands = 0,
    this.unknown = 0,
    this.distance = 0,
    this.seconds = 0,
  });

  double get distanceMeters => distance / 1000;
  double get averageFeed => seconds <= 0 ? 0 : distance / seconds * 60;
}

final RegExp _gcodeWord = RegExp(r'([A-Za-z])\s*(-?\d+(?:\.\d+)?)');

GcodeStats analyzeGcode(String source) {
  var x = 0.0, y = 0.0, feed = 1000.0;
  var moves = 0, rapids = 0, feeds = 0, errors = 0, lines = 0, dwells = 0, pen = 0, unknown = 0;
  var distance = 0.0, seconds = 0.0;
  for (final raw in source.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith(';') || line.startsWith('(')) continue;
    lines++;
    final words = <String, double>{};
    for (final m in _gcodeWord.allMatches(line)) {
      words[m.group(1)!.toUpperCase()] = double.parse(m.group(2)!);
    }
    if (words.containsKey('F') && words['F']! > 0) feed = words['F']!;
    final isG0 = RegExp(r'(^|\s)G0?0(?![0-9])', caseSensitive: false).hasMatch(line);
    final isG1 = RegExp(r'(^|\s)G0?1(?![0-9])', caseSensitive: false).hasMatch(line);
    if (isG0 || isG1) {
      final hasMove = words.containsKey('X') || words.containsKey('Y');
      if (hasMove) {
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
      }
    } else if (line.contains('G4')) {
      dwells++;
    } else if (line.startsWith('M3') || line.startsWith('M03') || line.startsWith('M5') || line.startsWith('M05') || line.startsWith('M280')) {
      pen++;
    } else if (!RegExp(r'^[GMTFSXD]', caseSensitive: false).hasMatch(line)) {
      errors++;
    } else {
      unknown++;
    }
  }
  return GcodeStats(
    lines: lines,
    moves: moves,
    rapids: rapids,
    feeds: feeds,
    errors: errors,
    dwells: dwells,
    penCommands: pen,
    unknown: unknown,
    distance: distance,
    seconds: seconds,
  );
}

class GcodeSegmentInfo {
  final double x1, y1, x2, y2;
  final bool penDown;
  const GcodeSegmentInfo(this.x1, this.y1, this.x2, this.y2, this.penDown);
}

List<GcodeSegmentInfo> parseGcodePath(String source) {
  var x = 0.0, y = 0.0;
  var penDown = false;
  final out = <GcodeSegmentInfo>[];
  for (final raw in source.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith(';') || line.startsWith('(')) continue;
    final words = <String, double>{};
    for (final m in _gcodeWord.allMatches(line)) {
      words[m.group(1)!.toUpperCase()] = double.parse(m.group(2)!);
    }
    if (line.startsWith('M3') || line.startsWith('M03')) penDown = true;
    if (line.startsWith('M5') || line.startsWith('M05')) penDown = false;
    final isG0 = RegExp(r'(^|\s)G0?0(?![0-9])', caseSensitive: false).hasMatch(line);
    final isG1 = RegExp(r'(^|\s)G0?1(?![0-9])', caseSensitive: false).hasMatch(line);
    if ((isG0 || isG1) && (words.containsKey('X') || words.containsKey('Y'))) {
      final nx = words['X'] ?? x;
      final ny = words['Y'] ?? y;
      out.add(GcodeSegmentInfo(x, y, nx, ny, penDown && isG1));
      x = nx;
      y = ny;
    }
  }
  return out;
}

// ---------------------------------------------------------------------------
// Analyzer
// ---------------------------------------------------------------------------

class GcodeAnalyzerToolPage extends StatefulWidget {
  const GcodeAnalyzerToolPage({super.key});

  @override
  State<GcodeAnalyzerToolPage> createState() => _GcodeAnalyzerToolPageState();
}

class _GcodeAnalyzerToolPageState extends State<GcodeAnalyzerToolPage> {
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
    final stats = analyzeGcode(_controller.text);
    final commandCounts = _commandCounts(_controller.text);
    final top = commandCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return TsigToolScaffold(
      title: 'G-code 分析器',
      subtitle: '粘贴 G-code，统计移动、空走、笔控与预计时间',
      icon: Icons.analytics_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigTextField(
            label: 'G-code 文本',
            hint: 'G21 / G90 / G1 X.. Y.. F..',
            controller: _controller,
            maxLines: 12,
            minLines: 8,
            keyboardType: TextInputType.multiline,
            onChanged: (_) => setState(() {}),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(label: '总行数', value: '${stats.lines}', icon: Icons.format_list_numbered, tone: TsigTone.primary),
              TsigStatCard(label: '移动指令', value: '${stats.moves}', icon: Icons.linear_scale, tone: TsigTone.secondary),
              TsigStatCard(label: '空走 G0', value: '${stats.rapids}', icon: Icons.fast_forward_outlined, tone: TsigTone.secondary),
              TsigStatCard(label: '走笔 G1', value: '${stats.feeds}', icon: Icons.draw_outlined, tone: TsigTone.tertiary),
              TsigStatCard(label: '路径长度', value: stats.distance.toStringAsFixed(1), unit: 'mm', icon: Icons.straighten, tone: TsigTone.primary),
              TsigStatCard(label: '预计时间', value: stats.seconds.toStringAsFixed(1), unit: 's', icon: Icons.timer_outlined, tone: TsigTone.tertiary),
            ],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '命令分布',
            subtitle: '按出现频率排序的 G / M 指令',
            child: top.isEmpty
                ? const Text('没有可统计的指令')
                : TsigBarMeter(
                    values: [for (final e in top.take(12)) e.value.toDouble()],
                    labels: [for (final e in top.take(12)) e.key],
                    height: 140,
                  ),
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '细节',
            rows: [
              TsigResultRow(label: '平均进给', value: '${stats.averageFeed.toStringAsFixed(0)} mm/min', icon: Icons.speed),
              TsigResultRow(label: '抬落笔指令', value: '${stats.penCommands}', icon: Icons.draw_outlined),
              TsigResultRow(label: 'G4 延时', value: '${stats.dwells}', icon: Icons.hourglass_bottom),
              TsigResultRow(label: '无法识别', value: '${stats.errors}', icon: Icons.report_problem_outlined, tone: stats.errors > 0 ? TsigTone.danger : TsigTone.neutral),
              TsigResultRow(label: '其他指令', value: '${stats.unknown}', icon: Icons.help_outline),
            ],
          ),
          TsigSpace.vLg,
          const TsigToolIntro(
            text: '分析器按 G90 绝对坐标估算（G91 相对坐标未单独追踪）；F 值沿用上一条移动。结果用于快速体感检查，与实际机器时间会有差异。',
            chips: [('G0 / G1', TsigTone.primary), ('时间估算', TsigTone.secondary)],
          ),
        ],
      ),
    );
  }

  Map<String, int> _commandCounts(String source) {
    final counts = <String, int>{};
    final re = RegExp(r'\b([GM]\d{1,3})\b', caseSensitive: false);
    for (final m in re.allMatches(source)) {
      final key = m.group(1)!.toUpperCase();
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }
}

// ---------------------------------------------------------------------------
// Viewer
// ---------------------------------------------------------------------------

class GcodeViewerToolPage extends StatefulWidget {
  const GcodeViewerToolPage({super.key});

  @override
  State<GcodeViewerToolPage> createState() => _GcodeViewerToolPageState();
}

class _GcodeViewerToolPageState extends State<GcodeViewerToolPage> {
  final _controller = TextEditingController(
    text: 'G0 X0 Y0\nM3 S1000\nG1 X40 Y10 F1500\nG1 X60 Y50\nM5\nG0 X10 Y70\nM3 S1000\nG1 X90 Y70\nM5',
  );
  bool _showTravel = true;
  bool _showGrid = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final segments = parseGcodePath(_controller.text);
    final stats = analyzeGcode(_controller.text);
    final scheme = Theme.of(context).colorScheme;
    return TsigToolScaffold(
      title: '轨迹模拟器',
      subtitle: '把 G-code 画成空走与走笔轨迹',
      icon: Icons.timeline,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigTextField(
            label: 'G-code',
            controller: _controller,
            maxLines: 8,
            minLines: 5,
            keyboardType: TextInputType.multiline,
            onChanged: (_) => setState(() {}),
          ),
          TsigSpace.vMd,
          Wrap(
            spacing: TsigSpace.sm,
            children: [
              FilterChip(
                label: const Text('显示空走'),
                selected: _showTravel,
                onSelected: (v) => setState(() => _showTravel = v),
              ),
              FilterChip(
                label: const Text('显示网格'),
                selected: _showGrid,
                onSelected: (v) => setState(() => _showGrid = v),
              ),
            ],
          ),
          TsigSpace.vMd,
          TsigCard(
            padding: const EdgeInsets.all(TsigSpace.md),
            child: AspectRatio(
              aspectRatio: 1.5,
              child: Container(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLowest,
                  borderRadius: TsigShapes.rMd,
                  border: Border.all(color: scheme.outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                child: CustomPaint(
                  painter: _GcodePathPainter(
                    segments: segments,
                    showTravel: _showTravel,
                    showGrid: _showGrid,
                    ink: scheme.onSurface,
                    travel: scheme.primary.withValues(alpha: 0.45),
                    grid: scheme.outlineVariant,
                    accent: scheme.tertiary,
                  ),
                ),
              ),
            ),
          ),
          TsigSpace.vMd,
          Wrap(
            spacing: TsigSpace.sm,
            runSpacing: TsigSpace.sm,
            children: [
              TsigPill('线段 ${segments.length}', tone: TsigTone.primary),
              TsigPill('走笔 ${segments.where((s) => s.penDown).length}', tone: TsigTone.tertiary),
              TsigPill('空走 ${segments.where((s) => !s.penDown).length}', tone: TsigTone.secondary),
              TsigPill('路径 ${stats.distance.toStringAsFixed(1)} mm', tone: TsigTone.neutral),
              TsigPill('预计 ${stats.seconds.toStringAsFixed(1)} s', tone: TsigTone.neutral),
            ],
          ),
        ],
      ),
    );
  }
}

class _GcodePathPainter extends CustomPainter {
  final List<GcodeSegmentInfo> segments;
  final bool showTravel;
  final bool showGrid;
  final Color ink;
  final Color travel;
  final Color grid;
  final Color accent;

  _GcodePathPainter({
    required this.segments,
    required this.showTravel,
    required this.showGrid,
    required this.ink,
    required this.travel,
    required this.grid,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (showGrid) {
      final gp = Paint()
        ..color = grid.withValues(alpha: 0.35)
        ..strokeWidth = 0.6;
      const step = 40.0;
      for (var x = 0.0; x < size.width; x += step) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), gp);
      }
      for (var y = 0.0; y < size.height; y += step) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), gp);
      }
    }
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
    const pad = 18.0;
    final scale = math.min((size.width - pad * 2) / w, (size.height - pad * 2) / h);
    final ox = (size.width - w * scale) / 2 - minX * scale;
    final oy = (size.height - h * scale) / 2 - minY * scale;
    final travelPaint = Paint()
      ..color = travel
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    final inkPaint = Paint()
      ..color = ink
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final startPaint = Paint()..color = accent;
    for (final s in segments) {
      if (!s.penDown && !showTravel) continue;
      canvas.drawLine(
        Offset(s.x1 * scale + ox, s.y1 * scale + oy),
        Offset(s.x2 * scale + ox, s.y2 * scale + oy),
        s.penDown ? inkPaint : travelPaint,
      );
    }
    if (segments.isNotEmpty) {
      canvas.drawCircle(Offset(segments.first.x1 * scale + ox, segments.first.y1 * scale + oy), 3.5, startPaint);
      canvas.drawCircle(Offset(segments.last.x2 * scale + ox, segments.last.y2 * scale + oy), 3.5, startPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GcodePathPainter oldDelegate) {
    return oldDelegate.segments != segments ||
        oldDelegate.showTravel != showTravel ||
        oldDelegate.showGrid != showGrid ||
        oldDelegate.ink != ink;
  }
}

// ---------------------------------------------------------------------------
// Time estimator
// ---------------------------------------------------------------------------

class TimeEstimatorToolPage extends StatelessWidget {
  const TimeEstimatorToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final path = state.toolpath;
    if (path == null) {
      return const TsigToolScaffold(
        title: '时间估算器',
        subtitle: '按当前路径与进给速度估算作业时间',
        icon: Icons.timer_outlined,
        child: TsigEmptyState(title: '还没有排版内容', body: '先在创作台输入文字并生成路径。'),
      );
    }
    final profile = state.profile;
    final seconds = path.estimateSeconds(profile);
    return TsigToolScaffold(
      title: '时间估算器',
      subtitle: '走笔、空走、抬落笔延时与固定开销',
      icon: Icons.timer_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(label: '走笔长度', value: path.drawLengthMm.toStringAsFixed(1), unit: 'mm', icon: Icons.draw_outlined, tone: TsigTone.tertiary),
              TsigStatCard(label: '空走长度', value: path.travelLengthMm.toStringAsFixed(1), unit: 'mm', icon: Icons.fast_forward_outlined, tone: TsigTone.secondary),
              TsigStatCard(label: '笔画数', value: '${path.strokes.length}', icon: Icons.gesture, tone: TsigTone.primary),
              TsigStatCard(label: '预计时间', value: seconds.toStringAsFixed(1), unit: 's', icon: Icons.timer_outlined, tone: TsigTone.primary),
              TsigStatCard(label: '折合分钟', value: (seconds / 60).toStringAsFixed(1), unit: 'min', icon: Icons.schedule, tone: TsigTone.secondary),
              TsigStatCard(label: '预计点数', value: '${path.pointCount}', icon: Icons.scatter_plot_outlined, tone: TsigTone.tertiary),
            ],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '速度调整',
            subtitle: '直接修改机器配置中的走笔 / 空走进给',
            child: Column(
              children: [
                TsigSliderField(
                  label: '走笔速度',
                  value: profile.drawFeed.clamp(200, 6000).toDouble(),
                  min: 200,
                  max: 6000,
                  divisions: 116,
                  format: (v) => '${v.toStringAsFixed(0)} mm/min',
                  onChanged: (v) => context.read<WorkspaceController>().setProfile(profile.copyWith(drawFeed: v)),
                ),
                TsigSliderField(
                  label: '空走速度',
                  value: profile.jogFeed.clamp(500, 12000).toDouble(),
                  min: 500,
                  max: 12000,
                  divisions: 115,
                  format: (v) => '${v.toStringAsFixed(0)} mm/min',
                  onChanged: (v) => context.read<WorkspaceController>().setProfile(profile.copyWith(jogFeed: v)),
                ),
                TsigSliderField(
                  label: '落笔延时',
                  value: profile.pen.dwellDownMs.clamp(0, 500).toDouble(),
                  min: 0,
                  max: 500,
                  divisions: 50,
                  format: (v) => '${v.toStringAsFixed(0)} ms',
                  onChanged: (v) => context.read<WorkspaceController>().setProfile(profile.copyWith(pen: profile.pen.copyWith(dwellDownMs: v))),
                ),
                TsigSliderField(
                  label: '抬笔延时',
                  value: profile.pen.dwellUpMs.clamp(0, 500).toDouble(),
                  min: 0,
                  max: 500,
                  divisions: 50,
                  format: (v) => '${v.toStringAsFixed(0)} ms',
                  onChanged: (v) => context.read<WorkspaceController>().setProfile(profile.copyWith(pen: profile.pen.copyWith(dwellUpMs: v))),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: '走笔时间', value: '${(profile.drawFeed <= 0 ? 0 : path.drawLengthMm / profile.drawFeed * 60).toStringAsFixed(1)} s', icon: Icons.draw_outlined),
              TsigResultRow(label: '空走时间', value: '${(profile.jogFeed <= 0 ? 0 : path.travelLengthMm / profile.jogFeed * 60).toStringAsFixed(1)} s', icon: Icons.fast_forward_outlined),
              TsigResultRow(
                label: '抬落笔延时',
                value: '${(path.strokes.length * (profile.pen.dwellDownMs + profile.pen.dwellUpMs) / 1000).toStringAsFixed(1)} s',
                icon: Icons.hourglass_bottom,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Stroke optimizer
// ---------------------------------------------------------------------------

class StrokeOptimizerToolPage extends StatelessWidget {
  const StrokeOptimizerToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final layout = state.layout;
    if (layout == null || layout.pages.isEmpty) {
      return const TsigToolScaffold(
        title: '笔画排序优化',
        subtitle: '比较最近邻排序前后的空走距离',
        icon: Icons.auto_fix_high_outlined,
        child: TsigEmptyState(title: '还没有排版内容', body: '先在创作台输入文字。'),
      );
    }
    final raw = PathPlanner.fromLayout(layout: layout, profile: state.profile, optimizeOrder: false);
    final opt = PathPlanner.fromLayout(layout: layout, profile: state.profile, optimizeOrder: true);
    final saved = raw.travelLengthMm - opt.travelLengthMm;
    final rawTime = raw.estimateSeconds(state.profile);
    final optTime = opt.estimateSeconds(state.profile);
    return TsigToolScaffold(
      title: '笔画排序优化',
      subtitle: '最近邻贪心，允许笔画首尾翻转',
      icon: Icons.auto_fix_high_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(label: '原始空走', value: raw.travelLengthMm.toStringAsFixed(1), unit: 'mm', icon: Icons.route_outlined, tone: TsigTone.secondary),
              TsigStatCard(label: '优化空走', value: opt.travelLengthMm.toStringAsFixed(1), unit: 'mm', icon: Icons.auto_fix_high_outlined, tone: TsigTone.tertiary),
              TsigStatCard(label: '节省距离', value: saved.toStringAsFixed(1), unit: 'mm', icon: Icons.trending_down, tone: saved >= 0 ? TsigTone.tertiary : TsigTone.danger),
              TsigStatCard(label: '原始预计', value: rawTime.toStringAsFixed(1), unit: 's', icon: Icons.timer_outlined, tone: TsigTone.primary),
              TsigStatCard(label: '优化预计', value: optTime.toStringAsFixed(1), unit: 's', icon: Icons.timer_outlined, tone: TsigTone.tertiary),
              TsigStatCard(label: '笔画数', value: '${opt.strokes.length}', icon: Icons.gesture, tone: TsigTone.neutral),
            ],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '应用到创作台',
            subtitle: '开启后，发送与预览都使用优化后的路径',
            child: Column(
              children: [
                TsigSwitchField(
                  title: '启用笔画顺序优化',
                  subtitle: '会改变实际笔顺，适合印刷体与图案字',
                  value: state.optimizeOrder,
                  onChanged: (v) => context.read<WorkspaceController>().setOptimizeOrder(v),
                ),
                TsigSpace.vMd,
                TsigProgressRow(
                  label: '空走减少比例',
                  value: raw.travelLengthMm <= 0 ? 0 : (saved / raw.travelLengthMm).clamp(0.0, 1.0).toDouble(),
                  trailing: raw.travelLengthMm <= 0 ? '—' : '${(saved / raw.travelLengthMm * 100).toStringAsFixed(1)}%',
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          const TsigToolIntro(
            text: '书法与手写字体通常有既定笔顺，开启优化可能破坏「笔意」；印刷体、图案字和大面积空走更值得开启。',
            chips: [('可撤销', TsigTone.neutral), ('最近邻', TsigTone.secondary)],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Chunker + line inspector
// ---------------------------------------------------------------------------

class GcodeChunkerToolPage extends StatefulWidget {
  const GcodeChunkerToolPage({super.key});

  @override
  State<GcodeChunkerToolPage> createState() => _GcodeChunkerToolPageState();
}

class _GcodeChunkerToolPageState extends State<GcodeChunkerToolPage> {
  final _controller = TextEditingController(text: 'G21\nG90\nG0 X0 Y0 F3000\nM3 S1000\nG1 X50 Y0 F1500\nG1 X50 Y30\nM5');
  int _maxBytes = 256;
  bool _splitOnWord = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<String> _chunk(String text) {
    final lines = text.split(RegExp(r'\r?\n')).where((l) => l.trim().isNotEmpty).toList();
    final chunks = <String>[];
    var buffer = <String>[];
    var bytes = 0;
    for (final line in lines) {
      final lineBytes = utf8.encode('$line\n').length;
      if (buffer.isNotEmpty && bytes + lineBytes > _maxBytes) {
        chunks.add(buffer.join('\n'));
        buffer = <String>[];
        bytes = 0;
      }
      if (lineBytes > _maxBytes && _splitOnWord) {
        final units = line.runes.toList();
        final part = StringBuffer();
        var partBytes = 0;
        for (final cp in units) {
          final b = utf8.encode(String.fromCharCode(cp)).length;
          if (partBytes + b > _maxBytes && part.isNotEmpty) {
            chunks.add(part.toString());
            part.clear();
            partBytes = 0;
          }
          part.write(String.fromCharCode(cp));
          partBytes += b;
        }
        if (part.isNotEmpty) chunks.add(part.toString());
        continue;
      }
      buffer.add(line);
      bytes += lineBytes;
    }
    if (buffer.isNotEmpty) chunks.add(buffer.join('\n'));
    return chunks;
  }

  @override
  Widget build(BuildContext context) {
    final chunks = _chunk(_controller.text);
    final totalBytes = utf8.encode(_controller.text).length;
    return TsigToolScaffold(
      title: '作业分块',
      subtitle: '按字节预算把 G-code 切成可流式发送 / 上传的块',
      icon: Icons.view_module_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigTextField(
            label: 'G-code',
            controller: _controller,
            maxLines: 7,
            minLines: 5,
            keyboardType: TextInputType.multiline,
            onChanged: (_) => setState(() {}),
          ),
          TsigSpace.vMd,
          TsigSliderField(
            label: '每块最大字节',
            value: _maxBytes.toDouble(),
            min: 64,
            max: 2048,
            divisions: 31,
            format: (v) => '${v.toStringAsFixed(0)} B',
            onChanged: (v) => setState(() => _maxBytes = v.round()),
          ),
          TsigSwitchField(
            title: '超长行允许按字符切分',
            value: _splitOnWord,
            onChanged: (v) => setState(() => _splitOnWord = v),
          ),
          TsigSpace.vLg,
          Wrap(
            spacing: TsigSpace.sm,
            runSpacing: TsigSpace.sm,
            children: [
              TsigPill('总字节 $totalBytes', tone: TsigTone.primary),
              TsigPill('块数 ${chunks.length}', tone: TsigTone.secondary),
              TsigPill('块上限 $_maxBytes B', tone: TsigTone.tertiary),
            ],
          ),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['块', '字节', '行数', '预览'],
            rows: [
              for (var i = 0; i < chunks.length; i++)
                [
                  '${i + 1}',
                  '${utf8.encode(chunks[i]).length}',
                  '${chunks[i].split('\n').length}',
                  chunks[i].split('\n').first,
                ],
            ],
            numericTail: false,
          ),
          if (chunks.isNotEmpty) ...[
            TsigSpace.vLg,
            TsigSectionCard(
              title: '第 1 块预览',
              subtitle: '首块按原样发送；实际协议可附加块序号与 CRC32',
              child: TsigCodeBlock(code: chunks.first, title: 'chunk[0]', maxHeight: 220, showLineNumbers: true),
            ),
          ],
        ],
      ),
    );
  }
}

class GcodeLineInspectorToolPage extends StatefulWidget {
  const GcodeLineInspectorToolPage({super.key});

  @override
  State<GcodeLineInspectorToolPage> createState() => _GcodeLineInspectorToolPageState();
}

class _GcodeLineInspectorToolPageState extends State<GcodeLineInspectorToolPage> {
  final _controller = TextEditingController(text: 'G1 X12.5 Y-3.25 F1500');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final line = _controller.text.trim();
    final words = <(String, String)>[];
    for (final m in _gcodeWord.allMatches(line)) {
      words.add((m.group(1)!.toUpperCase(), m.group(2)!));
    }
    final hasG90 = line.toUpperCase().contains('G90');
    final hasG91 = line.toUpperCase().contains('G91');
    return TsigToolScaffold(
      title: 'G-code 单行检查',
      subtitle: '把一行 G-code 拆成字词，解释含义',
      icon: Icons.short_text,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigTextField(
            label: '一行 G-code',
            controller: _controller,
            hint: '例如 G1 X12.5 Y-3.25 F1500',
            onChanged: (_) => setState(() {}),
          ),
          TsigSpace.vMd,
          Wrap(
            spacing: TsigSpace.sm,
            runSpacing: TsigSpace.sm,
            children: [
              TsigPill('字词 ${words.length}', tone: TsigTone.primary),
              TsigPill(hasG90 ? 'G90 绝对' : hasG91 ? 'G91 相对' : '模态未知', tone: hasG90 || hasG91 ? TsigTone.secondary : TsigTone.warning),
              TsigPill(line.toUpperCase().contains('G0') ? '快速移动' : line.toUpperCase().contains('G1') ? '直线移动' : '非移动', tone: TsigTone.tertiary),
            ],
          ),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['字词', '数值', '说明'],
            rows: [
              for (final w in words) [w.$1, w.$2, _explain(w.$1, w.$2)],
            ],
          ),
          TsigSpace.vLg,
          if (line.isEmpty)
            const TsigEmptyState(compact: true, title: '输入一行 G-code', body: '例如 G1 X12.5 Y-3.25 F1500')
          else
            TsigCodeBlock(code: line, title: '原始行', maxHeight: 100),
        ],
      ),
    );
  }

  String _explain(String letter, String value) {
    switch (letter) {
      case 'G':
        switch (value) {
          case '0':
            return '快速定位（空走）';
          case '1':
            return '直线插补（走笔）';
          case '4':
            return '延时';
          case '21':
            return '毫米单位';
          case '90':
            return '绝对坐标';
          case '91':
            return '相对坐标';
          case '92':
            return '设置当前坐标';
          case '28':
            return '回原点';
          default:
            return 'G 指令';
        }
      case 'M':
        switch (value) {
          case '3':
          case '03':
            return '主轴 / 笔控开';
          case '5':
          case '05':
            return '主轴 / 笔控关';
          case '280':
            return '舵机笔控（Marlin）';
          default:
            return 'M 指令';
        }
      case 'X':
        return 'X 坐标（mm）';
      case 'Y':
        return 'Y 坐标（mm）';
      case 'Z':
        return 'Z 坐标（mm）';
      case 'E':
        return '挤出 / 笔控轴（mm）';
      case 'F':
        return '进给速度（mm/min）';
      case 'S':
        return '舵机位置 / 激光功率';
      case 'P':
        return '参数（延时时长等）';
      case 'T':
        return '工具编号';
      default:
        return '字词';
    }
  }
}

// ---------------------------------------------------------------------------
// TSIG-OFF frame preview
// ---------------------------------------------------------------------------

class TsigOffToolPage extends StatefulWidget {
  const TsigOffToolPage({super.key});

  @override
  State<TsigOffToolPage> createState() => _TsigOffToolPageState();
}

class _TsigOffToolPageState extends State<TsigOffToolPage> {
  final _controller = TextEditingController(text: 'G1 X50 Y30 F1500');
  int _type = 0x14;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final payload = Uint8List.fromList(utf8.encode(_controller.text));
    final frame = _buildFrame(_type, 1, payload);
    final hex = frame.map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase()).join(' ');
    return TsigToolScaffold(
      title: 'TSIG-OFF 帧预览',
      subtitle: '16 字节头 + CRC32 + 载荷 · 二进制帧协议调试',
      icon: Icons.memory,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigDropdownField<int>(
            label: '帧类型',
            value: _type,
            items: const [0x01, 0x03, 0x05, 0x07, 0x08, 0x0A, 0x0E, 0x14],
            labelOf: (v) => '0x${v.toRadixString(16).padLeft(2, '0').toUpperCase()} · ${_typeName(v)}',
            onChanged: (v) => setState(() => _type = v),
          ),
          TsigSpace.vMd,
          TsigTextField(
            label: '载荷文本（UTF-8）',
            controller: _controller,
            maxLines: 3,
            minLines: 2,
            onChanged: (_) => setState(() {}),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 150,
            children: [
              TsigStatCard(label: '帧总长', value: '${frame.length}', unit: 'B', icon: Icons.straighten, tone: TsigTone.primary),
              TsigStatCard(label: '载荷', value: '${payload.length}', unit: 'B', icon: Icons.data_object, tone: TsigTone.secondary),
              TsigStatCard(label: 'CRC32', value: '0x${_crc32(payload).toRadixString(16).padLeft(8, '0').toUpperCase()}', icon: Icons.fingerprint, tone: TsigTone.tertiary),
              TsigStatCard(label: '序号', value: '1', icon: Icons.tag, tone: TsigTone.neutral),
            ],
          ),
          TsigSpace.vLg,
          TsigCodeBlock(code: hex, title: '帧字节（HEX）', maxHeight: 220, showLineNumbers: false),
          TsigSpace.vLg,
          TsigResultCard(
            title: '帧格式',
            rows: const [
              TsigResultRow(label: 'Magic', value: '54 53 ("TS")', icon: Icons.tag),
              TsigResultRow(label: 'Version', value: '01', icon: Icons.info_outline),
              TsigResultRow(label: 'Type', value: '帧类型', icon: Icons.category_outlined),
              TsigResultRow(label: 'Flags', value: '0001 (ACK_REQ)', icon: Icons.flag_outlined),
              TsigResultRow(label: 'Seq', value: '0001', icon: Icons.numbers),
              TsigResultRow(label: 'Length', value: 'payload.length', icon: Icons.straighten),
              TsigResultRow(label: 'CRC32', value: 'Type..Payload 的 IEEE CRC32', icon: Icons.fingerprint),
              TsigResultRow(label: 'Payload', value: 'UTF-8 文本', icon: Icons.text_snippet_outlined),
            ],
          ),
          TsigSpace.vLg,
          const TsigToolIntro(
            text: 'TSIG-OFF 是 TSIG 的 C 级扩展，用于高延迟链路与离线主板。未在 HELLO 中协商时不会启用；文本行模式始终可用。',
            chips: [('C 级扩展', TsigTone.warning), ('16B 头', TsigTone.primary), ('CRC32', TsigTone.secondary)],
          ),
        ],
      ),
    );
  }

  String _typeName(int t) {
    switch (t) {
      case 0x01:
        return 'HELLO';
      case 0x03:
        return 'PING';
      case 0x05:
        return 'STATUS_REQ';
      case 0x07:
        return 'JOB_BEGIN';
      case 0x08:
        return 'JOB_CHUNK';
      case 0x0A:
        return 'JOB_START';
      case 0x0E:
        return 'ACK';
      case 0x14:
        return 'RAW_LINE';
      default:
        return 'UNKNOWN';
    }
  }

  Uint8List _buildFrame(int type, int seq, Uint8List payload) {
    final out = BytesBuilder();
    out.addByte(0x54);
    out.addByte(0x53);
    out.addByte(0x01);
    out.addByte(type);
    out.addByte(0x00);
    out.addByte(0x01);
    out.addByte((seq >> 8) & 0xFF);
    out.addByte(seq & 0xFF);
    out.addByte((payload.length >> 24) & 0xFF);
    out.addByte((payload.length >> 16) & 0xFF);
    out.addByte((payload.length >> 8) & 0xFF);
    out.addByte(payload.length & 0xFF);
    final crc = _crc32(Uint8List.fromList([type, 0x00, 0x01, (seq >> 8) & 0xFF, seq & 0xFF, (payload.length >> 24) & 0xFF, (payload.length >> 16) & 0xFF, (payload.length >> 8) & 0xFF, payload.length & 0xFF, ...payload]));
    out.addByte((crc >> 24) & 0xFF);
    out.addByte((crc >> 16) & 0xFF);
    out.addByte((crc >> 8) & 0xFF);
    out.addByte(crc & 0xFF);
    out.add(payload);
    return out.toBytes();
  }

  int _crc32(Uint8List data) {
    var crc = 0xFFFFFFFF;
    for (final b in data) {
      crc ^= b;
      for (var i = 0; i < 8; i++) {
        crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
      }
    }
    return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
  }
}

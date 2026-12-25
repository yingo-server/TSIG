/// AUTO-GENERATED MD3E tools batch 5.
library;

import 'dart:math' show sin, cos, tan, sqrt, pow, pi;

import 'package:material_ui/material_ui.dart';

import '../../../view/foundation/tsig_surface.dart';
import '../../../view/inputs/tsig_inputs.dart';
import '../../../view/tokens/tsig_tokens.dart';
import '../../../view/tokens/tsig_tones.dart';
import '../tool_registry.dart';

double min_fn(double a, double b) => a < b ? a : b;
double max_fn(double a, double b) => a > b ? a : b;
double sqrt_fn(double x) => sqrt(x);
double tan_fn(double x) => tan(x);
double pow_fn(double a, double b) => pow(a, b).toDouble();

class SpacingTotalToolPage extends StatefulWidget {
  const SpacingTotalToolPage({super.key});
  @override
  State<SpacingTotalToolPage> createState() => _SpacingTotalToolPageState();
}

class _SpacingTotalToolPageState extends State<SpacingTotalToolPage> {
  double v0 = 4;
  double v1 = 20;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '间距合计',
      subtitle: '数量 × 间距',
      icon: Icons.space_bar,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算排版中全部间距或栏目间距的总和。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '间距',
                  value: v0.clamp(0, 100).toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '数量',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 个',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '总间距',
                value: (v0 * v1).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总间距(厘米)',
                value: (v0 * v1 / 10).toStringAsFixed(2),
                unit: 'cm',
                icon: Icons.straighten,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PaddingTotalToolPage extends StatefulWidget {
  const PaddingTotalToolPage({super.key});
  @override
  State<PaddingTotalToolPage> createState() => _PaddingTotalToolPageState();
}

class _PaddingTotalToolPageState extends State<PaddingTotalToolPage> {
  double v0 = 12;
  double v1 = 12;
  double v2 = 210;
  double v3 = 297;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '边距合计',
      subtitle: '四边边距相加',
      icon: Icons.border_outer,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '汇总页面四边边距以及占页面尺寸的比例。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '左右边距',
                  value: v0.clamp(0, 200).toDouble(),
                  min: 0,
                  max: 200,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '上下边距',
                  value: v1.clamp(0, 200).toDouble(),
                  min: 0,
                  max: 200,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '页面宽',
                  value: v2.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '页面高',
                  value: v3.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v3 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '横向占比',
                value: (v0 * 2 / v2 * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '纵向占比',
                value: (v1 * 2 / v3 * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.aspect_ratio,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ColumnsWidthToolPage extends StatefulWidget {
  const ColumnsWidthToolPage({super.key});
  @override
  State<ColumnsWidthToolPage> createState() => _ColumnsWidthToolPageState();
}

class _ColumnsWidthToolPageState extends State<ColumnsWidthToolPage> {
  double v0 = 210;
  double v1 = 2;
  double v2 = 8;
  double v3 = 12;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '分栏宽度',
      subtitle: '总宽 ÷ 栏数 - 栏距',
      icon: Icons.view_column_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算多栏排版的单栏宽度。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '总宽',
                  value: v0.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '栏数',
                  value: v1.clamp(1, 12).toDouble(),
                  min: 1,
                  max: 12,
                  divisions: 22,
                  format: (v) => '${v.toStringAsFixed(0)} 栏',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '栏距',
                  value: v2.clamp(0, 100).toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '边距',
                  value: v3.clamp(0, 200).toDouble(),
                  min: 0,
                  max: 200,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v3 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '单栏宽',
                value: ((v0 - v3 * 2 - v2 * (v1 - 1)) / v1).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '栏宽占比',
                value: ((v0 - v3 * 2 - v2 * (v1 - 1)) / v1 / v0 * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.aspect_ratio,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class GridCellToolPage extends StatefulWidget {
  const GridCellToolPage({super.key});
  @override
  State<GridCellToolPage> createState() => _GridCellToolPageState();
}

class _GridCellToolPageState extends State<GridCellToolPage> {
  double v0 = 174;
  double v1 = 265;
  double v2 = 10;
  double v3 = 8;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '格子尺寸',
      subtitle: '页面可写区 ÷ 格子数',
      icon: Icons.grid_on,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算田字格、米字格或作文格的单格尺寸。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '可写宽',
                  value: v0.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '可写高',
                  value: v1.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '列数',
                  value: v2.clamp(1, 100).toDouble(),
                  min: 1,
                  max: 100,
                  divisions: 198,
                  format: (v) => '${v.toStringAsFixed(0)} 列',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '行数',
                  value: v3.clamp(1, 100).toDouble(),
                  min: 1,
                  max: 100,
                  divisions: 198,
                  format: (v) => '${v.toStringAsFixed(0)} 行',
                  onChanged: (v) => setState(() => v3 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '单格宽',
                value: (v0 / v2).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '单格高',
                value: (v1 / v3).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.height,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '格内字号建议',
                value: (min_fn(v0 / v2, v1 / v3) * 0.78).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.text_fields,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class GridFontFitToolPage extends StatefulWidget {
  const GridFontFitToolPage({super.key});
  @override
  State<GridFontFitToolPage> createState() => _GridFontFitToolPageState();
}

class _GridFontFitToolPageState extends State<GridFontFitToolPage> {
  double v0 = 16;
  double v1 = 78;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '格子字号适配',
      subtitle: '格宽 × 比例',
      icon: Icons.text_fields,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按格子尺寸推算推荐字号，让字形居中不贴边。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '格宽',
                  value: v0.clamp(1, 500).toDouble(),
                  min: 1,
                  max: 500,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '示例比例',
                  value: v1.clamp(20, 100).toDouble(),
                  min: 20,
                  max: 100,
                  divisions: 160,
                  format: (v) => '${v.toStringAsFixed(0)} %',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '推荐字号',
                value: (v0 * v1 / 100).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '安全字号',
                value: (v0 * v1 / 100 * 0.92).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.text_fields,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LineHeightToolPage extends StatefulWidget {
  const LineHeightToolPage({super.key});
  @override
  State<LineHeightToolPage> createState() => _LineHeightToolPageState();
}

class _LineHeightToolPageState extends State<LineHeightToolPage> {
  double v0 = 12;
  double v1 = 4;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '行高计算',
      subtitle: '字号 + 行距',
      icon: Icons.height,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '计算每一行的总高度。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '字号',
                  value: v0.clamp(1, 200).toDouble(),
                  min: 1,
                  max: 200,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '行距',
                  value: v1.clamp(0, 200).toDouble(),
                  min: 0,
                  max: 200,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '行高',
                value: (v0 + v1).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '行高/字号',
                value: ((v0 + v1) / v0).toStringAsFixed(2),
                unit: '×',
                icon: Icons.aspect_ratio,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PageLinesFitToolPage extends StatefulWidget {
  const PageLinesFitToolPage({super.key});
  @override
  State<PageLinesFitToolPage> createState() => _PageLinesFitToolPageState();
}

class _PageLinesFitToolPageState extends State<PageLinesFitToolPage> {
  double v0 = 265;
  double v1 = 16;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '整页行数',
      subtitle: '可写高 ÷ 行高',
      icon: Icons.format_list_numbered,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算页面高度可容纳的行数。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '可写高',
                  value: v0.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '行高',
                  value: v1.clamp(1, 500).toDouble(),
                  min: 1,
                  max: 500,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '整行数量',
                value: ((v0 / v1).floor()).toStringAsFixed(0),
                unit: '行',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '剩余空间',
                value: (v0 % v1).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.space_bar,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PerLineCharsToolPage extends StatefulWidget {
  const PerLineCharsToolPage({super.key});
  @override
  State<PerLineCharsToolPage> createState() => _PerLineCharsToolPageState();
}

class _PerLineCharsToolPageState extends State<PerLineCharsToolPage> {
  double v0 = 174;
  double v1 = 12;
  double v2 = 0;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '每行字数',
      subtitle: '可写宽 ÷ 单字宽',
      icon: Icons.wrap_text,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算一行可放的汉字数量。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '可写宽',
                  value: v0.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '单字宽',
                  value: v1.clamp(1, 500).toDouble(),
                  min: 1,
                  max: 500,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '字距',
                  value: v2.clamp(-5, 50).toDouble(),
                  min: -5,
                  max: 50,
                  divisions: 110,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v2 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '每行字数',
                value: ((v0 / (v1 + v2)).floor()).toStringAsFixed(0),
                unit: '字',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '剩余空间',
                value: (v0 % (v1 + v2)).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.space_bar,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TotalCharsToolPage extends StatefulWidget {
  const TotalCharsToolPage({super.key});
  @override
  State<TotalCharsToolPage> createState() => _TotalCharsToolPageState();
}

class _TotalCharsToolPageState extends State<TotalCharsToolPage> {
  double v0 = 20;
  double v1 = 20;
  double v2 = 1;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '全页容量',
      subtitle: '每行字数 × 行数',
      icon: Icons.notes,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算一个版面能排下的总字符数。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '每行字数',
                  value: v0.clamp(1, 1000).toDouble(),
                  min: 1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 字',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每页行数',
                  value: v1.clamp(1, 1000).toDouble(),
                  min: 1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 行',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '页数',
                  value: v2.clamp(1, 1000).toDouble(),
                  min: 1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 页',
                  onChanged: (v) => setState(() => v2 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '全页容量',
                value: (v0 * v1 * v2).toStringAsFixed(0),
                unit: '字',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '全页容量(含标点)',
                value: (v0 * v1 * v2 * 1.1).toStringAsFixed(0),
                unit: '字符',
                icon: Icons.text_fields,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CharFillTimeToolPage extends StatefulWidget {
  const CharFillTimeToolPage({super.key});
  @override
  State<CharFillTimeToolPage> createState() => _CharFillTimeToolPageState();
}

class _CharFillTimeToolPageState extends State<CharFillTimeToolPage> {
  double v0 = 500;
  double v1 = 2;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '书写总时长',
      subtitle: '字数 × 每字耗时',
      icon: Icons.timer_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按每个字的平均书写时间估算整篇耗时。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '字数',
                  value: v0.clamp(1, 1000000).toDouble(),
                  min: 1,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 字',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每字耗时',
                  value: v1.clamp(0.1, 1000).toDouble(),
                  min: 0.1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} s',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '总时长',
                value: (v0 * v1).toStringAsFixed(0),
                unit: 's',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总时长(分钟)',
                value: (v0 * v1 / 60).toStringAsFixed(1),
                unit: 'min',
                icon: Icons.schedule,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '总时长(小时)',
                value: (v0 * v1 / 3600).toStringAsFixed(2),
                unit: 'h',
                icon: Icons.schedule,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class InkPerCharToolPage extends StatefulWidget {
  const InkPerCharToolPage({super.key});
  @override
  State<InkPerCharToolPage> createState() => _InkPerCharToolPageState();
}

class _InkPerCharToolPageState extends State<InkPerCharToolPage> {
  double v0 = 500;
  double v1 = 0.005;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '每字耗墨',
      subtitle: '每字耗墨与字数',
      icon: Icons.water_drop_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算一篇作品所需墨量。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '字数',
                  value: v0.clamp(1, 1000000).toDouble(),
                  min: 1,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 字',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每字耗墨',
                  value: v1.clamp(0.0001, 10).toDouble(),
                  min: 0.0001,
                  max: 10,
                  divisions: 19,
                  format: (v) => '${v.toStringAsFixed(4)} ml',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '总耗墨',
                value: (v0 * v1).toStringAsFixed(3),
                unit: 'ml',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '可写字数(1ml)',
                value: (v1 <= 0 ? 0 : 1 / v1).toStringAsFixed(0),
                unit: '字',
                icon: Icons.water_drop_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PenTipLifeToolPage extends StatefulWidget {
  const PenTipLifeToolPage({super.key});
  @override
  State<PenTipLifeToolPage> createState() => _PenTipLifeToolPageState();
}

class _PenTipLifeToolPageState extends State<PenTipLifeToolPage> {
  double v0 = 5000;
  double v1 = 8000;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '笔尖寿命',
      subtitle: '按字数估算更换',
      icon: Icons.edit_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算笔尖或笔芯可写字符数。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '字数',
                  value: v0.clamp(1, 10000000).toDouble(),
                  min: 1,
                  max: 10000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 字',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '单支可写',
                  value: v1.clamp(1, 10000000).toDouble(),
                  min: 1,
                  max: 10000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 字',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '需要笔芯',
                value: ((v0 / v1).ceil()).toStringAsFixed(0),
                unit: '支',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '剩余可写',
                value: ((v0 / v1).ceil() * v1 - v0).toStringAsFixed(0),
                unit: '字',
                icon: Icons.edit_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ShortcutTimeToolPage extends StatefulWidget {
  const ShortcutTimeToolPage({super.key});
  @override
  State<ShortcutTimeToolPage> createState() => _ShortcutTimeToolPageState();
}

class _ShortcutTimeToolPageState extends State<ShortcutTimeToolPage> {
  double v0 = 3;
  double v1 = 50;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '快捷键提效',
      subtitle: '每次节省时间 × 次数',
      icon: Icons.keyboard_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算熟练使用快捷键后节省的时间。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '每次节省',
                  value: v0.clamp(0.1, 600).toDouble(),
                  min: 0.1,
                  max: 600,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} s',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '使用次数',
                  value: v1.clamp(1, 1000000).toDouble(),
                  min: 1,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 次',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '节省总时间',
                value: (v0 * v1).toStringAsFixed(1),
                unit: 's',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '节省分钟',
                value: (v0 * v1 / 60).toStringAsFixed(1),
                unit: 'min',
                icon: Icons.timer_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CacheSavingsToolPage extends StatefulWidget {
  const CacheSavingsToolPage({super.key});
  @override
  State<CacheSavingsToolPage> createState() => _CacheSavingsToolPageState();
}

class _CacheSavingsToolPageState extends State<CacheSavingsToolPage> {
  double v0 = 800;
  double v1 = 20;
  double v2 = 100;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '缓存收益',
      subtitle: '未命中时间 - 命中时间',
      icon: Icons.memory,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算缓存命中所节省的加载或请求时间。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '未命中耗时',
                  value: v0.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} ms',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '命中耗时',
                  value: v1.clamp(0.1, 100000).toDouble(),
                  min: 0.1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} ms',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '命中次数',
                  value: v2.clamp(1, 10000000).toDouble(),
                  min: 1,
                  max: 10000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 次',
                  onChanged: (v) => setState(() => v2 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '单次节省',
                value: ((v0 - v1) / 1000).toStringAsFixed(2),
                unit: 's',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总节省',
                value: ((v0 - v1) * v2 / 1000).toStringAsFixed(1),
                unit: 's',
                icon: Icons.speed,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DownloadEtaToolPage extends StatefulWidget {
  const DownloadEtaToolPage({super.key});
  @override
  State<DownloadEtaToolPage> createState() => _DownloadEtaToolPageState();
}

class _DownloadEtaToolPageState extends State<DownloadEtaToolPage> {
  double v0 = 50;
  double v1 = 5;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '下载剩余时间',
      subtitle: '剩余大小 ÷ 速度',
      icon: Icons.download_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算文件传输或下载剩余时间。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '剩余大小',
                  value: v0.clamp(0.1, 1000000).toDouble(),
                  min: 0.1,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} MB',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '速度',
                  value: v1.clamp(0.01, 100000).toDouble(),
                  min: 0.01,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} MB/s',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '剩余时间',
                value: (v0 / v1).toStringAsFixed(1),
                unit: 's',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '剩余分钟',
                value: (v0 / v1 / 60).toStringAsFixed(2),
                unit: 'min',
                icon: Icons.schedule,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BatteryChargeToolPage extends StatefulWidget {
  const BatteryChargeToolPage({super.key});
  @override
  State<BatteryChargeToolPage> createState() => _BatteryChargeToolPageState();
}

class _BatteryChargeToolPageState extends State<BatteryChargeToolPage> {
  double v0 = 5000;
  double v1 = 1500;
  double v2 = 85;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '充电时间',
      subtitle: '容量 ÷ 充电电流',
      icon: Icons.battery_charging_full,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算设备充电所需时间。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '电池容量',
                  value: v0.clamp(1, 1000000).toDouble(),
                  min: 1,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mAh',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '充电电流',
                  value: v1.clamp(10, 100000).toDouble(),
                  min: 10,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mA',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '充电效率',
                  value: v2.clamp(10, 100).toDouble(),
                  min: 10,
                  max: 100,
                  divisions: 180,
                  format: (v) => '${v.toStringAsFixed(0)} %',
                  onChanged: (v) => setState(() => v2 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '充电时间',
                value: (v0 / v1 / (v2 / 100)).toStringAsFixed(2),
                unit: 'h',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '充电分钟',
                value: (v0 / v1 / (v2 / 100) * 60).toStringAsFixed(0),
                unit: 'min',
                icon: Icons.timer_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CpuLoadToolPage extends StatefulWidget {
  const CpuLoadToolPage({super.key});
  @override
  State<CpuLoadToolPage> createState() => _CpuLoadToolPageState();
}

class _CpuLoadToolPageState extends State<CpuLoadToolPage> {
  double v0 = 200;
  double v1 = 1000;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: 'CPU 占用',
      subtitle: '处理时间 ÷ 周期',
      icon: Icons.memory,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按任务耗时与周期估算占用率。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '处理耗时',
                  value: v0.clamp(0.1, 1000000).toDouble(),
                  min: 0.1,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} ms',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '周期',
                  value: v1.clamp(0.1, 10000000).toDouble(),
                  min: 0.1,
                  max: 10000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} ms',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '占用率',
                value: (min_fn(100, v0 / v1 * 100)).toStringAsFixed(1),
                unit: '%',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '每秒可处理',
                value: (v1 / v0).toStringAsFixed(1),
                unit: '次/秒',
                icon: Icons.speed,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FrameBudgetToolPage extends StatefulWidget {
  const FrameBudgetToolPage({super.key});
  @override
  State<FrameBudgetToolPage> createState() => _FrameBudgetToolPageState();
}

class _FrameBudgetToolPageState extends State<FrameBudgetToolPage> {
  double v0 = 60;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '帧预算',
      subtitle: '1000 ÷ 目标帧率',
      icon: Icons.movie_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算给定帧率下每一帧的时间预算。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '目标帧率',
                  value: v0.clamp(1, 1000).toDouble(),
                  min: 1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} fps',
                  onChanged: (v) => setState(() => v0 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '每帧预算',
                value: (1000 / v0).toStringAsFixed(2),
                unit: 'ms',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '每帧预算(微秒)',
                value: (1000000 / v0).toStringAsFixed(0),
                unit: 'µs',
                icon: Icons.timer_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PixelRatioToolPage extends StatefulWidget {
  const PixelRatioToolPage({super.key});
  @override
  State<PixelRatioToolPage> createState() => _PixelRatioToolPageState();
}

class _PixelRatioToolPageState extends State<PixelRatioToolPage> {
  double v0 = 2400;
  double v1 = 6.1;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '像素密度',
      subtitle: '长边像素 ÷ 尺寸',
      icon: Icons.photo_size_select_large_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算屏幕或图片的每毫米像素数。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '长边像素',
                  value: v0.clamp(1, 1000000).toDouble(),
                  min: 1,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} px',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '长边尺寸',
                  value: v1.clamp(0.1, 1000).toDouble(),
                  min: 0.1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} inch',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: 'PPI',
                value: (v0 / v1).toStringAsFixed(1),
                unit: 'ppi',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '每毫米像素',
                value: (v0 / (v1 * 25.4)).toStringAsFixed(2),
                unit: 'px/mm',
                icon: Icons.aspect_ratio,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DotPitchToolPage extends StatefulWidget {
  const DotPitchToolPage({super.key});
  @override
  State<DotPitchToolPage> createState() => _DotPitchToolPageState();
}

class _DotPitchToolPageState extends State<DotPitchToolPage> {
  double v0 = 400;
  double v1 = 1920;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '点距',
      subtitle: '屏宽 ÷ 横向像素',
      icon: Icons.grid_on,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算屏幕像素点距。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '屏宽',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '横向像素',
                  value: v1.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} px',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '点距',
                value: (v0 / v1).toStringAsFixed(3),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '点距(微米)',
                value: (v0 / v1 * 1000).toStringAsFixed(0),
                unit: 'µm',
                icon: Icons.grid_on,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ViewDistanceToolPage extends StatefulWidget {
  const ViewDistanceToolPage({super.key});
  @override
  State<ViewDistanceToolPage> createState() => _ViewDistanceToolPageState();
}

class _ViewDistanceToolPageState extends State<ViewDistanceToolPage> {
  double v0 = 250;
  double v1 = 2;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '观看距离',
      subtitle: '屏幕高 × 系数',
      icon: Icons.visibility_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按屏幕高度估算合适的观看距离。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '屏幕高',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '舒适系数',
                  value: v1.clamp(1, 8).toDouble(),
                  min: 1,
                  max: 8,
                  divisions: 14,
                  format: (v) => '${v.toStringAsFixed(1)} ×',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '建议距离',
                value: (v0 * v1).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '建议距离(厘米)',
                value: (v0 * v1 / 10).toStringAsFixed(1),
                unit: 'cm',
                icon: Icons.visibility_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FontSizeViewToolPage extends StatefulWidget {
  const FontSizeViewToolPage({super.key});
  @override
  State<FontSizeViewToolPage> createState() => _FontSizeViewToolPageState();
}

class _FontSizeViewToolPageState extends State<FontSizeViewToolPage> {
  double v0 = 600;
  double v1 = 0.5;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '透视字号',
      subtitle: '字号随距离缩放',
      icon: Icons.text_fields,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算相同视角下可读的最小字号。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '观看距离',
                  value: v0.clamp(10, 100000).toDouble(),
                  min: 10,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '视角',
                  value: v1.clamp(0.05, 5).toDouble(),
                  min: 0.05,
                  max: 5,
                  divisions: 9,
                  format: (v) => '${v.toStringAsFixed(2)} 度',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '可读字高',
                value: (v0 * tan_fn(v1 * 3.14159265 / 180)).toStringAsFixed(2),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '建议字号',
                value: (v0 * tan_fn(v1 * 3.14159265 / 180) * 1.5).toStringAsFixed(2),
                unit: 'mm',
                icon: Icons.text_fields,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LeaderLengthToolPage extends StatefulWidget {
  const LeaderLengthToolPage({super.key});
  @override
  State<LeaderLengthToolPage> createState() => _LeaderLengthToolPageState();
}

class _LeaderLengthToolPageState extends State<LeaderLengthToolPage> {
  double v0 = 20;
  double v1 = 15;
  double v2 = 4;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '引线长度',
      subtitle: '标签与对象距离',
      icon: Icons.timeline,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算标注线或连接线的长度。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: 'X 距离',
                  value: v0.clamp(0, 10000).toDouble(),
                  min: 0,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: 'Y 距离',
                  value: v1.clamp(0, 10000).toDouble(),
                  min: 0,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '数量',
                  value: v2.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 条',
                  onChanged: (v) => setState(() => v2 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '单条长度',
                value: (sqrt_fn(v0 * v0 + v1 * v1)).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总长度',
                value: (sqrt_fn(v0 * v0 + v1 * v1) * v2).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.timeline,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BorderTapeToolPage extends StatefulWidget {
  const BorderTapeToolPage({super.key});
  @override
  State<BorderTapeToolPage> createState() => _BorderTapeToolPageState();
}

class _BorderTapeToolPageState extends State<BorderTapeToolPage> {
  double v0 = 210;
  double v1 = 297;
  double v2 = 10;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '边框胶带',
      subtitle: '周长 + 重叠',
      icon: Icons.border_style,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算给作品贴边框胶带所需长度。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '宽',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '高',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '重叠',
                  value: v2.clamp(0, 1000).toDouble(),
                  min: 0,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v2 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '胶带长度',
                value: ((v0 + v1) * 2 + v2).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '胶带长度(厘米)',
                value: (((v0 + v1) * 2 + v2) / 10).toStringAsFixed(1),
                unit: 'cm',
                icon: Icons.straighten,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class WallLayoutToolPage extends StatefulWidget {
  const WallLayoutToolPage({super.key});
  @override
  State<WallLayoutToolPage> createState() => _WallLayoutToolPageState();
}

class _WallLayoutToolPageState extends State<WallLayoutToolPage> {
  double v0 = 3000;
  double v1 = 2000;
  double v2 = 300;
  double v3 = 400;
  double v4 = 80;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '墙面排布',
      subtitle: '墙宽 ÷ 作品宽',
      icon: Icons.wallpaper_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算一面墙或展示板能排几幅作品。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '展示宽',
                  value: v0.clamp(10, 100000).toDouble(),
                  min: 10,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '展示高',
                  value: v1.clamp(10, 100000).toDouble(),
                  min: 10,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '作品宽',
                  value: v2.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '作品高',
                  value: v3.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v3 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '间距',
                  value: v4.clamp(0, 10000).toDouble(),
                  min: 0,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v4 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '列数',
                value: (((v0 + v4) / (v2 + v4)).floor()).toStringAsFixed(0),
                unit: '列',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '行数',
                value: (((v1 + v4) / (v3 + v4)).floor()).toStringAsFixed(0),
                unit: '行',
                icon: Icons.grid_on,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '总作品数',
                value: (((v0 + v4) / (v2 + v4)).floor() * ((v1 + v4) / (v3 + v4)).floor()).toStringAsFixed(0),
                unit: '幅',
                icon: Icons.wallpaper_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LightSpacingToolPage extends StatefulWidget {
  const LightSpacingToolPage({super.key});
  @override
  State<LightSpacingToolPage> createState() => _LightSpacingToolPageState();
}

class _LightSpacingToolPageState extends State<LightSpacingToolPage> {
  double v0 = 2500;
  double v1 = 30;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '灯位间距',
      subtitle: '灯具光束与高度',
      icon: Icons.light_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算轨道灯或射灯的最佳间距。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '安装高度',
                  value: v0.clamp(100, 50000).toDouble(),
                  min: 100,
                  max: 50000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '光束角',
                  value: v1.clamp(5, 120).toDouble(),
                  min: 5,
                  max: 120,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} °',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '照射直径',
                value: (2 * v0 * tan_fn(v1 * 3.14159265 / 360)).toStringAsFixed(0),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '建议间距',
                value: (v0 * tan_fn(v1 * 3.14159265 / 360)).toStringAsFixed(0),
                unit: 'mm',
                icon: Icons.light_mode_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ShutterSpeedToolPage extends StatefulWidget {
  const ShutterSpeedToolPage({super.key});
  @override
  State<ShutterSpeedToolPage> createState() => _ShutterSpeedToolPageState();
}

class _ShutterSpeedToolPageState extends State<ShutterSpeedToolPage> {
  double v0 = 50;
  double v1 = 2;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '快门速度',
      subtitle: '1 ÷ (焦距系数)',
      icon: Icons.camera_alt_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算手持拍摄所需的最低快门速度。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '等效焦距',
                  value: v0.clamp(5, 2000).toDouble(),
                  min: 5,
                  max: 2000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '安全系数',
                  value: v1.clamp(1, 8).toDouble(),
                  min: 1,
                  max: 8,
                  divisions: 14,
                  format: (v) => '${v.toStringAsFixed(1)} ×',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '快门速度',
                value: (1 / (v0 * v1)).toStringAsFixed(5),
                unit: 's',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '约合',
                value: (1 / (v0 * v1)).toStringAsFixed(5),
                unit: 's',
                icon: Icons.camera_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class IsoNoiseToolPage extends StatefulWidget {
  const IsoNoiseToolPage({super.key});
  @override
  State<IsoNoiseToolPage> createState() => _IsoNoiseToolPageState();
}

class _IsoNoiseToolPageState extends State<IsoNoiseToolPage> {
  double v0 = 1;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '曝光补偿',
      subtitle: 'EV 与光圈快门',
      icon: Icons.exposure_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算曝光补偿后的亮度倍数。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: 'EV 值',
                  value: v0.clamp(-10, 10).toDouble(),
                  min: -10,
                  max: 10,
                  divisions: 40,
                  format: (v) => '${v.toStringAsFixed(1)} EV',
                  onChanged: (v) => setState(() => v0 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '亮度倍数',
                value: (pow_fn(2, v0)).toStringAsFixed(2),
                unit: '×',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '百分比',
                value: (pow_fn(2, v0) * 100).toStringAsFixed(0),
                unit: '%',
                icon: Icons.exposure_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MacroRatioToolPage extends StatefulWidget {
  const MacroRatioToolPage({super.key});
  @override
  State<MacroRatioToolPage> createState() => _MacroRatioToolPageState();
}

class _MacroRatioToolPageState extends State<MacroRatioToolPage> {
  double v0 = 20;
  double v1 = 5;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '放大倍率',
      subtitle: '成像 ÷ 实物',
      icon: Icons.zoom_in,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按成像尺寸与实物尺寸估算放大倍率。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '实物尺寸',
                  value: v0.clamp(0.1, 10000).toDouble(),
                  min: 0.1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '成像尺寸',
                  value: v1.clamp(0.1, 10000).toDouble(),
                  min: 0.1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '放大倍率',
                value: (v1 / v0).toStringAsFixed(2),
                unit: '×',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '比例表示',
                value: (v1 / v0 >= 1 ? 1 : 0).toStringAsFixed(0),
                unit: '放大/缩小',
                icon: Icons.zoom_in,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ScanDpiToolPage extends StatefulWidget {
  const ScanDpiToolPage({super.key});
  @override
  State<ScanDpiToolPage> createState() => _ScanDpiToolPageState();
}

class _ScanDpiToolPageState extends State<ScanDpiToolPage> {
  double v0 = 210;
  double v1 = 297;
  double v2 = 600;
  double v3 = 3;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '扫描时间',
      subtitle: '像素与扫描速度',
      icon: Icons.scanner_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算扫描高分辨率作品的耗时。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '宽度',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '高度',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: 'DPI',
                  value: v2.clamp(36, 9600).toDouble(),
                  min: 36,
                  max: 9600,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} dpi',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '速度',
                  value: v3.clamp(0.1, 100).toDouble(),
                  min: 0.1,
                  max: 100,
                  divisions: 199,
                  format: (v) => '${v.toStringAsFixed(2)} ms/行',
                  onChanged: (v) => setState(() => v3 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '扫描行数',
                value: (v1 / 25.4 * v2).toStringAsFixed(0),
                unit: '行',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '扫描时间',
                value: (v1 / 25.4 * v2 * v3 / 1000).toStringAsFixed(1),
                unit: 's',
                icon: Icons.timer_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '扫描时间(分钟)',
                value: (v1 / 25.4 * v2 * v3 / 1000 / 60).toStringAsFixed(2),
                unit: 'min',
                icon: Icons.schedule,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PaperReemToolPage extends StatefulWidget {
  const PaperReemToolPage({super.key});
  @override
  State<PaperReemToolPage> createState() => _PaperReemToolPageState();
}

class _PaperReemToolPageState extends State<PaperReemToolPage> {
  double v0 = 2500;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '令数换算',
      subtitle: '张数 ÷ 500',
      icon: Icons.description_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '把纸张张数换算成令数。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '张数',
                  value: v0.clamp(1, 10000000).toDouble(),
                  min: 1,
                  max: 10000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 张',
                  onChanged: (v) => setState(() => v0 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '令数',
                value: (v0 / 500).toStringAsFixed(1),
                unit: '令',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '整令数',
                value: ((v0 / 500).floor()).toStringAsFixed(0),
                unit: '令',
                icon: Icons.description_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class GsmThicknessToolPage extends StatefulWidget {
  const GsmThicknessToolPage({super.key});
  @override
  State<GsmThicknessToolPage> createState() => _GsmThicknessToolPageState();
}

class _GsmThicknessToolPageState extends State<GsmThicknessToolPage> {
  double v0 = 80;
  double v1 = 0.0012;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '克重与厚度',
      subtitle: '克重乘系数',
      icon: Icons.layers_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '用经验系数估算纸张厚度（仅供参考）。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '克重',
                  value: v0.clamp(10, 1000).toDouble(),
                  min: 10,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} g/m²',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '厚度系数',
                  value: v1.clamp(0.0001, 0.02).toDouble(),
                  min: 0.0001,
                  max: 0.02,
                  divisions: 1,
                  format: (v) => '${v.toStringAsFixed(4)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '厚度',
                value: (v0 * v1).toStringAsFixed(3),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '厚度(微米)',
                value: (v0 * v1 * 1000).toStringAsFixed(0),
                unit: 'µm',
                icon: Icons.layers_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BrightnessToolPage extends StatefulWidget {
  const BrightnessToolPage({super.key});
  @override
  State<BrightnessToolPage> createState() => _BrightnessToolPageState();
}

class _BrightnessToolPageState extends State<BrightnessToolPage> {
  double v0 = 20;
  double v1 = 230;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '亮度与对比度',
      subtitle: '前景与背景灰阶',
      icon: Icons.contrast,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算文字与纸张的对比度（简化）。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '前景亮度',
                  value: v0.clamp(0, 255).toDouble(),
                  min: 0,
                  max: 255,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)}',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '背景亮度',
                  value: v1.clamp(0, 255).toDouble(),
                  min: 0,
                  max: 255,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)}',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '亮度差',
                value: ((v1 - v0).abs()).toStringAsFixed(0),
                unit: '',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '对比比例',
                value: (((v1 - v0).abs()) / 255 * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.contrast,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DpiRatioToolPage extends StatefulWidget {
  const DpiRatioToolPage({super.key});
  @override
  State<DpiRatioToolPage> createState() => _DpiRatioToolPageState();
}

class _DpiRatioToolPageState extends State<DpiRatioToolPage> {
  double v0 = 2400;
  double v1 = 210;
  double v2 = 297;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '放大倍率像素',
      subtitle: '目标尺寸 ÷ 原尺寸',
      icon: Icons.zoom_out_map,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算图片放大后可用的有效分辨率。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '原图宽',
                  value: v0.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} px',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '打印宽',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '打印高',
                  value: v2.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v2 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '有效 DPI',
                value: (v0 / (v1 / 25.4)).toStringAsFixed(1),
                unit: 'dpi',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '有效像素高',
                value: (v0 * v2 / v1).toStringAsFixed(0),
                unit: 'px',
                icon: Icons.photo_size_select_large_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ReadingContrastToolPage extends StatefulWidget {
  const ReadingContrastToolPage({super.key});
  @override
  State<ReadingContrastToolPage> createState() => _ReadingContrastToolPageState();
}

class _ReadingContrastToolPageState extends State<ReadingContrastToolPage> {
  double v0 = 24;
  double v1 = 12;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '字号对比',
      subtitle: '正文与标题比例',
      icon: Icons.text_fields,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算标题与正文字号的比例是否合适。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '标题字号',
                  value: v0.clamp(1, 500).toDouble(),
                  min: 1,
                  max: 500,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '正文字号',
                  value: v1.clamp(1, 500).toDouble(),
                  min: 1,
                  max: 500,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '比例',
                value: (v0 / v1).toStringAsFixed(2),
                unit: '×',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '差值',
                value: (v0 - v1).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.aspect_ratio,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class GridThicknessToolPage extends StatefulWidget {
  const GridThicknessToolPage({super.key});
  @override
  State<GridThicknessToolPage> createState() => _GridThicknessToolPageState();
}

class _GridThicknessToolPageState extends State<GridThicknessToolPage> {
  double v0 = 16;
  double v1 = 4;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '网格线宽',
      subtitle: '按格子尺寸',
      icon: Icons.border_clear,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算格子线宽，视觉更清爽。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '格子边长',
                  value: v0.clamp(1, 1000).toDouble(),
                  min: 1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '线宽比例',
                  value: v1.clamp(0.5, 20).toDouble(),
                  min: 0.5,
                  max: 20,
                  divisions: 39,
                  format: (v) => '${v.toStringAsFixed(1)} %',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '推荐线宽',
                value: (v0 * v1 / 100).toStringAsFixed(2),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '线宽(打印点)',
                value: (v0 * v1 / 100 / 0.25).toStringAsFixed(1),
                unit: 'dot',
                icon: Icons.border_clear,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SpacingRatioToolPage extends StatefulWidget {
  const SpacingRatioToolPage({super.key});
  @override
  State<SpacingRatioToolPage> createState() => _SpacingRatioToolPageState();
}

class _SpacingRatioToolPageState extends State<SpacingRatioToolPage> {
  double v0 = 4;
  double v1 = 12;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '间距比例',
      subtitle: '间距 ÷ 字号',
      icon: Icons.space_bar,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '评估字距或行距相对字号的比例。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '间距',
                  value: v0.clamp(0, 200).toDouble(),
                  min: 0,
                  max: 200,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '字号',
                  value: v1.clamp(1, 500).toDouble(),
                  min: 1,
                  max: 500,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '比例',
                value: (v1 <= 0 ? 0 : v0 / v1 * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '建议区间',
                value: (v0 / v1 >= 0.3 && v0 / v1 <= 0.6 ? 1 : 0).toStringAsFixed(0),
                unit: '合适/调整',
                icon: Icons.space_bar,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MarginRatioToolPage extends StatefulWidget {
  const MarginRatioToolPage({super.key});
  @override
  State<MarginRatioToolPage> createState() => _MarginRatioToolPageState();
}

class _MarginRatioToolPageState extends State<MarginRatioToolPage> {
  double v0 = 15;
  double v1 = 210;
  double v2 = 297;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '边距占比',
      subtitle: '边距 ÷ 页面',
      icon: Icons.border_outer,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '检查页边距是否给作品留下足够呼吸。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '边距',
                  value: v0.clamp(0, 1000).toDouble(),
                  min: 0,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '页面宽',
                  value: v1.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '页面高',
                  value: v2.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v2 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '横向占比',
                value: (v0 / v1 * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '纵向占比',
                value: (v0 / v2 * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.aspect_ratio,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TitleFitToolPage extends StatefulWidget {
  const TitleFitToolPage({super.key});
  @override
  State<TitleFitToolPage> createState() => _TitleFitToolPageState();
}

class _TitleFitToolPageState extends State<TitleFitToolPage> {
  double v0 = 8;
  double v1 = 18;
  double v2 = 174;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '标题适配',
      subtitle: '标题字数与宽度',
      icon: Icons.title,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算标题在一行内是否能放下。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '标题字数',
                  value: v0.clamp(1, 1000).toDouble(),
                  min: 1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 字',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '字宽',
                  value: v1.clamp(1, 500).toDouble(),
                  min: 1,
                  max: 500,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '可用宽',
                  value: v2.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v2 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '标题宽',
                value: (v0 * v1).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '是否放得下',
                value: (v0 * v1 <= v2 ? 1 : 0).toStringAsFixed(0),
                unit: '是/否',
                icon: Icons.title,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '建议字号',
                value: (v2 / v0).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.text_fields,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class HeadlineSpaceToolPage extends StatefulWidget {
  const HeadlineSpaceToolPage({super.key});
  @override
  State<HeadlineSpaceToolPage> createState() => _HeadlineSpaceToolPageState();
}

class _HeadlineSpaceToolPageState extends State<HeadlineSpaceToolPage> {
  double v0 = 24;
  double v1 = 16;
  double v2 = 50;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '标题留白',
      subtitle: '标题上下留白',
      icon: Icons.vertical_align_center,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算标题与正文之间的空间安排。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '标题字号',
                  value: v0.clamp(1, 500).toDouble(),
                  min: 1,
                  max: 500,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '正文行高',
                  value: v1.clamp(1, 500).toDouble(),
                  min: 1,
                  max: 500,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '留白比例',
                  value: v2.clamp(0, 200).toDouble(),
                  min: 0,
                  max: 200,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} %',
                  onChanged: (v) => setState(() => v2 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '标题前留白',
                value: (v1 * v2 / 100).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '标题后留白',
                value: (v1 * v2 / 100 / 2).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.vertical_align_center,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SignatureSpaceToolPage extends StatefulWidget {
  const SignatureSpaceToolPage({super.key});
  @override
  State<SignatureSpaceToolPage> createState() => _SignatureSpaceToolPageState();
}

class _SignatureSpaceToolPageState extends State<SignatureSpaceToolPage> {
  double v0 = 10;
  double v1 = 2;
  double v2 = 12;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '落款空间',
      subtitle: '落款高度与页边',
      icon: Icons.gesture,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算落款区所需的高度。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '落款字号',
                  value: v0.clamp(1, 500).toDouble(),
                  min: 1,
                  max: 500,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '落款行数',
                  value: v1.clamp(1, 100).toDouble(),
                  min: 1,
                  max: 100,
                  divisions: 198,
                  format: (v) => '${v.toStringAsFixed(0)} 行',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '下方边距',
                  value: v2.clamp(0, 1000).toDouble(),
                  min: 0,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v2 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '落款高度',
                value: (v0 * v1 * 1.6).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总占高',
                value: (v0 * v1 * 1.6 + v2).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.gesture,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SealSpaceToolPage extends StatefulWidget {
  const SealSpaceToolPage({super.key});
  @override
  State<SealSpaceToolPage> createState() => _SealSpaceToolPageState();
}

class _SealSpaceToolPageState extends State<SealSpaceToolPage> {
  double v0 = 10;
  double v1 = 14;
  double v2 = 30;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '印章预留',
      subtitle: '印章尺寸与位置',
      icon: Icons.approval_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '评估落款和印章之间需要预留的空间。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '落款字号',
                  value: v0.clamp(1, 500).toDouble(),
                  min: 1,
                  max: 500,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '印章边长',
                  value: v1.clamp(1, 1000).toDouble(),
                  min: 1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '间距比例',
                  value: v2.clamp(0, 200).toDouble(),
                  min: 0,
                  max: 200,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} %',
                  onChanged: (v) => setState(() => v2 = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '预留间距',
                value: (v0 * v2 / 100).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '印章占位',
                value: (v1 + v0 * v2 / 100).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.approval_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

List<TsigToolEntry> buildGeneratedTools5() {
  return [
    TsigToolEntry(id: 'gen5-spacing-total', title: '间距合计', subtitle: '数量 × 间距', category: '计算工具', icon: Icons.space_bar, tone: TsigTone.primary, keywords: const ['间距合计', '数量 × 间距'], builder: (_) => const SpacingTotalToolPage()),
    TsigToolEntry(id: 'gen5-padding-total', title: '边距合计', subtitle: '四边边距相加', category: '计算工具', icon: Icons.border_outer, tone: TsigTone.secondary, keywords: const ['边距合计', '四边边距相加'], builder: (_) => const PaddingTotalToolPage()),
    TsigToolEntry(id: 'gen5-columns-width', title: '分栏宽度', subtitle: '总宽 ÷ 栏数 - 栏距', category: '计算工具', icon: Icons.view_column_outlined, tone: TsigTone.tertiary, keywords: const ['分栏宽度', '总宽 ÷ 栏数 - 栏距'], builder: (_) => const ColumnsWidthToolPage()),
    TsigToolEntry(id: 'gen5-grid-cell', title: '格子尺寸', subtitle: '页面可写区 ÷ 格子数', category: '计算工具', icon: Icons.grid_on, tone: TsigTone.primary, keywords: const ['格子尺寸', '页面可写区 ÷ 格子数'], builder: (_) => const GridCellToolPage()),
    TsigToolEntry(id: 'gen5-grid-font-fit', title: '格子字号适配', subtitle: '格宽 × 比例', category: '计算工具', icon: Icons.text_fields, tone: TsigTone.secondary, keywords: const ['格子字号适配', '格宽 × 比例'], builder: (_) => const GridFontFitToolPage()),
    TsigToolEntry(id: 'gen5-line-height', title: '行高计算', subtitle: '字号 + 行距', category: '计算工具', icon: Icons.height, tone: TsigTone.tertiary, keywords: const ['行高计算', '字号 + 行距'], builder: (_) => const LineHeightToolPage()),
    TsigToolEntry(id: 'gen5-page-lines-fit', title: '整页行数', subtitle: '可写高 ÷ 行高', category: '计算工具', icon: Icons.format_list_numbered, tone: TsigTone.primary, keywords: const ['整页行数', '可写高 ÷ 行高'], builder: (_) => const PageLinesFitToolPage()),
    TsigToolEntry(id: 'gen5-per-line-chars', title: '每行字数', subtitle: '可写宽 ÷ 单字宽', category: '计算工具', icon: Icons.wrap_text, tone: TsigTone.secondary, keywords: const ['每行字数', '可写宽 ÷ 单字宽'], builder: (_) => const PerLineCharsToolPage()),
    TsigToolEntry(id: 'gen5-total-chars', title: '全页容量', subtitle: '每行字数 × 行数', category: '计算工具', icon: Icons.notes, tone: TsigTone.tertiary, keywords: const ['全页容量', '每行字数 × 行数'], builder: (_) => const TotalCharsToolPage()),
    TsigToolEntry(id: 'gen5-char-fill-time', title: '书写总时长', subtitle: '字数 × 每字耗时', category: '计算工具', icon: Icons.timer_outlined, tone: TsigTone.primary, keywords: const ['书写总时长', '字数 × 每字耗时'], builder: (_) => const CharFillTimeToolPage()),
    TsigToolEntry(id: 'gen5-ink-per-char', title: '每字耗墨', subtitle: '每字耗墨与字数', category: '计算工具', icon: Icons.water_drop_outlined, tone: TsigTone.secondary, keywords: const ['每字耗墨', '每字耗墨与字数'], builder: (_) => const InkPerCharToolPage()),
    TsigToolEntry(id: 'gen5-pen-tip-life', title: '笔尖寿命', subtitle: '按字数估算更换', category: '计算工具', icon: Icons.edit_outlined, tone: TsigTone.tertiary, keywords: const ['笔尖寿命', '按字数估算更换'], builder: (_) => const PenTipLifeToolPage()),
    TsigToolEntry(id: 'gen5-shortcut-time', title: '快捷键提效', subtitle: '每次节省时间 × 次数', category: '计算工具', icon: Icons.keyboard_outlined, tone: TsigTone.primary, keywords: const ['快捷键提效', '每次节省时间 × 次数'], builder: (_) => const ShortcutTimeToolPage()),
    TsigToolEntry(id: 'gen5-cache-savings', title: '缓存收益', subtitle: '未命中时间 - 命中时间', category: '计算工具', icon: Icons.memory, tone: TsigTone.secondary, keywords: const ['缓存收益', '未命中时间 - 命中时间'], builder: (_) => const CacheSavingsToolPage()),
    TsigToolEntry(id: 'gen5-download-eta', title: '下载剩余时间', subtitle: '剩余大小 ÷ 速度', category: '计算工具', icon: Icons.download_outlined, tone: TsigTone.tertiary, keywords: const ['下载剩余时间', '剩余大小 ÷ 速度'], builder: (_) => const DownloadEtaToolPage()),
    TsigToolEntry(id: 'gen5-battery-charge', title: '充电时间', subtitle: '容量 ÷ 充电电流', category: '计算工具', icon: Icons.battery_charging_full, tone: TsigTone.primary, keywords: const ['充电时间', '容量 ÷ 充电电流'], builder: (_) => const BatteryChargeToolPage()),
    TsigToolEntry(id: 'gen5-cpu-load', title: 'CPU 占用', subtitle: '处理时间 ÷ 周期', category: '计算工具', icon: Icons.memory, tone: TsigTone.secondary, keywords: const ['CPU 占用', '处理时间 ÷ 周期'], builder: (_) => const CpuLoadToolPage()),
    TsigToolEntry(id: 'gen5-frame-budget', title: '帧预算', subtitle: '1000 ÷ 目标帧率', category: '计算工具', icon: Icons.movie_outlined, tone: TsigTone.tertiary, keywords: const ['帧预算', '1000 ÷ 目标帧率'], builder: (_) => const FrameBudgetToolPage()),
    TsigToolEntry(id: 'gen5-pixel-ratio', title: '像素密度', subtitle: '长边像素 ÷ 尺寸', category: '计算工具', icon: Icons.photo_size_select_large_outlined, tone: TsigTone.primary, keywords: const ['像素密度', '长边像素 ÷ 尺寸'], builder: (_) => const PixelRatioToolPage()),
    TsigToolEntry(id: 'gen5-dot-pitch', title: '点距', subtitle: '屏宽 ÷ 横向像素', category: '计算工具', icon: Icons.grid_on, tone: TsigTone.secondary, keywords: const ['点距', '屏宽 ÷ 横向像素'], builder: (_) => const DotPitchToolPage()),
    TsigToolEntry(id: 'gen5-view-distance', title: '观看距离', subtitle: '屏幕高 × 系数', category: '计算工具', icon: Icons.visibility_outlined, tone: TsigTone.tertiary, keywords: const ['观看距离', '屏幕高 × 系数'], builder: (_) => const ViewDistanceToolPage()),
    TsigToolEntry(id: 'gen5-font-size-view', title: '透视字号', subtitle: '字号随距离缩放', category: '计算工具', icon: Icons.text_fields, tone: TsigTone.primary, keywords: const ['透视字号', '字号随距离缩放'], builder: (_) => const FontSizeViewToolPage()),
    TsigToolEntry(id: 'gen5-leader-length', title: '引线长度', subtitle: '标签与对象距离', category: '计算工具', icon: Icons.timeline, tone: TsigTone.secondary, keywords: const ['引线长度', '标签与对象距离'], builder: (_) => const LeaderLengthToolPage()),
    TsigToolEntry(id: 'gen5-border-tape', title: '边框胶带', subtitle: '周长 + 重叠', category: '计算工具', icon: Icons.border_style, tone: TsigTone.tertiary, keywords: const ['边框胶带', '周长 + 重叠'], builder: (_) => const BorderTapeToolPage()),
    TsigToolEntry(id: 'gen5-wall-layout', title: '墙面排布', subtitle: '墙宽 ÷ 作品宽', category: '计算工具', icon: Icons.wallpaper_outlined, tone: TsigTone.primary, keywords: const ['墙面排布', '墙宽 ÷ 作品宽'], builder: (_) => const WallLayoutToolPage()),
    TsigToolEntry(id: 'gen5-light-spacing', title: '灯位间距', subtitle: '灯具光束与高度', category: '计算工具', icon: Icons.light_outlined, tone: TsigTone.secondary, keywords: const ['灯位间距', '灯具光束与高度'], builder: (_) => const LightSpacingToolPage()),
    TsigToolEntry(id: 'gen5-shutter-speed', title: '快门速度', subtitle: '1 ÷ (焦距系数)', category: '计算工具', icon: Icons.camera_alt_outlined, tone: TsigTone.tertiary, keywords: const ['快门速度', '1 ÷ (焦距系数)'], builder: (_) => const ShutterSpeedToolPage()),
    TsigToolEntry(id: 'gen5-iso-noise', title: '曝光补偿', subtitle: 'EV 与光圈快门', category: '计算工具', icon: Icons.exposure_outlined, tone: TsigTone.primary, keywords: const ['曝光补偿', 'EV 与光圈快门'], builder: (_) => const IsoNoiseToolPage()),
    TsigToolEntry(id: 'gen5-macro-ratio', title: '放大倍率', subtitle: '成像 ÷ 实物', category: '计算工具', icon: Icons.zoom_in, tone: TsigTone.secondary, keywords: const ['放大倍率', '成像 ÷ 实物'], builder: (_) => const MacroRatioToolPage()),
    TsigToolEntry(id: 'gen5-scan-dpi', title: '扫描时间', subtitle: '像素与扫描速度', category: '计算工具', icon: Icons.scanner_outlined, tone: TsigTone.tertiary, keywords: const ['扫描时间', '像素与扫描速度'], builder: (_) => const ScanDpiToolPage()),
    TsigToolEntry(id: 'gen5-paper-reem', title: '令数换算', subtitle: '张数 ÷ 500', category: '计算工具', icon: Icons.description_outlined, tone: TsigTone.primary, keywords: const ['令数换算', '张数 ÷ 500'], builder: (_) => const PaperReemToolPage()),
    TsigToolEntry(id: 'gen5-gsm-thickness', title: '克重与厚度', subtitle: '克重乘系数', category: '计算工具', icon: Icons.layers_outlined, tone: TsigTone.secondary, keywords: const ['克重与厚度', '克重乘系数'], builder: (_) => const GsmThicknessToolPage()),
    TsigToolEntry(id: 'gen5-brightness', title: '亮度与对比度', subtitle: '前景与背景灰阶', category: '计算工具', icon: Icons.contrast, tone: TsigTone.tertiary, keywords: const ['亮度与对比度', '前景与背景灰阶'], builder: (_) => const BrightnessToolPage()),
    TsigToolEntry(id: 'gen5-dpi-ratio', title: '放大倍率像素', subtitle: '目标尺寸 ÷ 原尺寸', category: '计算工具', icon: Icons.zoom_out_map, tone: TsigTone.primary, keywords: const ['放大倍率像素', '目标尺寸 ÷ 原尺寸'], builder: (_) => const DpiRatioToolPage()),
    TsigToolEntry(id: 'gen5-reading-contrast', title: '字号对比', subtitle: '正文与标题比例', category: '计算工具', icon: Icons.text_fields, tone: TsigTone.secondary, keywords: const ['字号对比', '正文与标题比例'], builder: (_) => const ReadingContrastToolPage()),
    TsigToolEntry(id: 'gen5-grid-thickness', title: '网格线宽', subtitle: '按格子尺寸', category: '计算工具', icon: Icons.border_clear, tone: TsigTone.tertiary, keywords: const ['网格线宽', '按格子尺寸'], builder: (_) => const GridThicknessToolPage()),
    TsigToolEntry(id: 'gen5-spacing-ratio', title: '间距比例', subtitle: '间距 ÷ 字号', category: '计算工具', icon: Icons.space_bar, tone: TsigTone.primary, keywords: const ['间距比例', '间距 ÷ 字号'], builder: (_) => const SpacingRatioToolPage()),
    TsigToolEntry(id: 'gen5-margin-ratio', title: '边距占比', subtitle: '边距 ÷ 页面', category: '计算工具', icon: Icons.border_outer, tone: TsigTone.secondary, keywords: const ['边距占比', '边距 ÷ 页面'], builder: (_) => const MarginRatioToolPage()),
    TsigToolEntry(id: 'gen5-title-fit', title: '标题适配', subtitle: '标题字数与宽度', category: '计算工具', icon: Icons.title, tone: TsigTone.tertiary, keywords: const ['标题适配', '标题字数与宽度'], builder: (_) => const TitleFitToolPage()),
    TsigToolEntry(id: 'gen5-headline-space', title: '标题留白', subtitle: '标题上下留白', category: '计算工具', icon: Icons.vertical_align_center, tone: TsigTone.primary, keywords: const ['标题留白', '标题上下留白'], builder: (_) => const HeadlineSpaceToolPage()),
    TsigToolEntry(id: 'gen5-signature-space', title: '落款空间', subtitle: '落款高度与页边', category: '计算工具', icon: Icons.gesture, tone: TsigTone.secondary, keywords: const ['落款空间', '落款高度与页边'], builder: (_) => const SignatureSpaceToolPage()),
    TsigToolEntry(id: 'gen5-seal-space', title: '印章预留', subtitle: '印章尺寸与位置', category: '计算工具', icon: Icons.approval_outlined, tone: TsigTone.tertiary, keywords: const ['印章预留', '印章尺寸与位置'], builder: (_) => const SealSpaceToolPage()),
  ];
}

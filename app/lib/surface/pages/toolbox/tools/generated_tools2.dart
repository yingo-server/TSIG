/// AUTO-GENERATED MD3E tools batch 2 (calculators, references, checklists).
library;

import 'dart:math' show sin, cos, tan, pi, sqrt;

import 'package:material_ui/material_ui.dart';

import '../../../view/data/tsig_data.dart';
import '../../../view/foundation/tsig_surface.dart';
import '../../../view/inputs/tsig_inputs.dart';
import '../../../view/tokens/tsig_tokens.dart';
import '../../../view/tokens/tsig_tones.dart';
import '../tool_registry.dart';

double min_fn(double a, double b) => a < b ? a : b;
double max_fn(double a, double b) => a > b ? a : b;
double sin_fn(double x) => sin(x);
double tan_fn(double x) => tan(x);
double cos_fn(double x) => cos(x);

class TotalCharWidthToolPage extends StatefulWidget {
  const TotalCharWidthToolPage({super.key});
  @override
  State<TotalCharWidthToolPage> createState() => _TotalCharWidthToolPageState();
}

class _TotalCharWidthToolPageState extends State<TotalCharWidthToolPage> {
  double v0 = 20;
  double v1 = 12;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '总字宽估算',
      subtitle: '字符数 × 平均宽度',
      icon: Icons.swap_horiz,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按字符数与平均字宽估算一行或多行的总宽度。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '字符数',
                  value: v0.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 字',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '平均字宽',
                  value: v1.clamp(1, 100).toDouble(),
                  min: 1,
                  max: 100,
                  divisions: 198,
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
                label: '总宽度',
                value: (v0 * v1).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.swap_horiz,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '每米字符数',
                value: (1000 / v1).toStringAsFixed(1),
                unit: '字',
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

class TotalCharHeightToolPage extends StatefulWidget {
  const TotalCharHeightToolPage({super.key});
  @override
  State<TotalCharHeightToolPage> createState() => _TotalCharHeightToolPageState();
}

class _TotalCharHeightToolPageState extends State<TotalCharHeightToolPage> {
  double v0 = 10;
  double v1 = 15;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '总高度估算',
      subtitle: '行数 × 行高',
      icon: Icons.height,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按行数与行高估算文本块高度。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '行数',
                  value: v0.clamp(1, 1000).toDouble(),
                  min: 1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 行',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '行高',
                  value: v1.clamp(1, 100).toDouble(),
                  min: 1,
                  max: 100,
                  divisions: 198,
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
                label: '总高度',
                value: (v0 * v1).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.height,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '总高度(米)',
                value: (v0 * v1 / 1000).toStringAsFixed(3),
                unit: 'm',
                icon: Icons.straighten,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AreaRatioToolPage extends StatefulWidget {
  const AreaRatioToolPage({super.key});
  @override
  State<AreaRatioToolPage> createState() => _AreaRatioToolPageState();
}

class _AreaRatioToolPageState extends State<AreaRatioToolPage> {
  double v0 = 623.7;
  double v1 = 300;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '内容面积占比',
      subtitle: '内容面积 ÷ 页面面积',
      icon: Icons.aspect_ratio,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '评估内容面积占页面总面积的比例。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '页面面积',
                  value: v0.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} cm²',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '内容面积',
                  value: v1.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} cm²',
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
                label: '占比',
                value: (v1 / v0 * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.pie_chart_outline,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '剩余面积',
                value: (v0 - v1).toStringAsFixed(1),
                unit: 'cm²',
                icon: Icons.crop_square,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class GoldPriceToolPage extends StatefulWidget {
  const GoldPriceToolPage({super.key});
  @override
  State<GoldPriceToolPage> createState() => _GoldPriceToolPageState();
}

class _GoldPriceToolPageState extends State<GoldPriceToolPage> {
  double v0 = 100;
  double v1 = 50;
  double v2 = 95;
  double v3 = 20;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '金箔用量估算',
      subtitle: '按面积估算金箔张数',
      icon: Icons.auto_awesome,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按作品面积与金箔尺寸估算用量（含损耗）。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '作品宽度',
                  value: v0.clamp(1, 2000).toDouble(),
                  min: 1,
                  max: 2000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '作品高度',
                  value: v1.clamp(1, 2000).toDouble(),
                  min: 1,
                  max: 2000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '金箔尺寸',
                  value: v2.clamp(10, 200).toDouble(),
                  min: 10,
                  max: 200,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '损耗比例',
                  value: v3.clamp(0, 100).toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} %',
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
                label: '作品面积',
                value: (v0 * v1 / 100).toStringAsFixed(1),
                unit: 'cm²',
                icon: Icons.crop_square,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '金箔张数',
                value: (((v0 * v1) / (v2 * v2)) * (1 + v3 / 100)).toStringAsFixed(1),
                unit: '张',
                icon: Icons.auto_awesome,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class GlueAreaToolPage extends StatefulWidget {
  const GlueAreaToolPage({super.key});
  @override
  State<GlueAreaToolPage> createState() => _GlueAreaToolPageState();
}

class _GlueAreaToolPageState extends State<GlueAreaToolPage> {
  double v0 = 210;
  double v1 = 297;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '装裱用胶面积',
      subtitle: '按留边计算背纸与胶面积',
      icon: Icons.format_paint_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算装裱所需背纸面积与胶水面积（按作品面积 1.2 倍）。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '作品宽',
                  value: v0.clamp(1, 2000).toDouble(),
                  min: 1,
                  max: 2000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '作品高',
                  value: v1.clamp(1, 2000).toDouble(),
                  min: 1,
                  max: 2000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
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
                label: '作品面积',
                value: (v0 * v1 / 100).toStringAsFixed(1),
                unit: 'cm²',
                icon: Icons.crop_square,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '背纸面积',
                value: (v0 * v1 / 100 * 1.2).toStringAsFixed(1),
                unit: 'cm²',
                icon: Icons.layers_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FrameCountToolPage extends StatefulWidget {
  const FrameCountToolPage({super.key});
  @override
  State<FrameCountToolPage> createState() => _FrameCountToolPageState();
}

class _FrameCountToolPageState extends State<FrameCountToolPage> {
  double v0 = 20;
  double v1 = 1;
  double v2 = 2;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '装框数量',
      subtitle: '按作品数与每框数量估算框数',
      icon: Icons.inventory_2_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按作品总数和每框装裱数量估算画框采购量与余量。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '作品总数',
                  value: v0.clamp(1, 1000).toDouble(),
                  min: 1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 幅',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每框数量',
                  value: v1.clamp(1, 20).toDouble(),
                  min: 1,
                  max: 20,
                  divisions: 38,
                  format: (v) => '${v.toStringAsFixed(0)} 幅',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '备用量',
                  value: v2.clamp(0, 100).toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 幅',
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
                label: '画框数量',
                value: (((v0 + v2) / v1).ceil()).toStringAsFixed(0),
                unit: '个',
                icon: Icons.inventory_2_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '余量',
                value: ((((v0 + v2) / v1).ceil() * v1) - v0).toStringAsFixed(0),
                unit: '幅',
                icon: Icons.calculate_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CardStackToolPage extends StatefulWidget {
  const CardStackToolPage({super.key});
  @override
  State<CardStackToolPage> createState() => _CardStackToolPageState();
}

class _CardStackToolPageState extends State<CardStackToolPage> {
  double v0 = 0.3;
  double v1 = 100;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '卡片堆叠高度',
      subtitle: '每张厚度 × 张数',
      icon: Icons.layers_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算一叠卡片/纸张的堆叠高度。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '单张厚度',
                  value: v0.clamp(0.05, 5).toDouble(),
                  min: 0.05,
                  max: 5,
                  divisions: 9,
                  format: (v) => '${v.toStringAsFixed(2)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '张数',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 张',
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
                label: '总厚度',
                value: (v0 * v1).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.layers_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总厚度(厘米)',
                value: (v0 * v1 / 10).toStringAsFixed(2),
                unit: 'cm',
                icon: Icons.height,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class RibbonLengthToolPage extends StatefulWidget {
  const RibbonLengthToolPage({super.key});
  @override
  State<RibbonLengthToolPage> createState() => _RibbonLengthToolPageState();
}

class _RibbonLengthToolPageState extends State<RibbonLengthToolPage> {
  double v0 = 300;
  double v1 = 150;
  double v2 = 1;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '丝带长度估算',
      subtitle: '按框周长与系数',
      icon: Icons.redeem_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '为礼盒或卷轴估算丝带长度（含蝴蝶结余量）。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '物件周长',
                  value: v0.clamp(10, 2000).toDouble(),
                  min: 10,
                  max: 2000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '余量',
                  value: v1.clamp(0, 500).toDouble(),
                  min: 0,
                  max: 500,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '数量',
                  value: v2.clamp(1, 100).toDouble(),
                  min: 1,
                  max: 100,
                  divisions: 198,
                  format: (v) => '${v.toStringAsFixed(0)} 个',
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
                label: '单个长度',
                value: (v0 + v1).toStringAsFixed(0),
                unit: 'mm',
                icon: Icons.redeem_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总长度',
                value: ((v0 + v1) * v2 / 1000).toStringAsFixed(2),
                unit: 'm',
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

class InkAmountToolPage extends StatefulWidget {
  const InkAmountToolPage({super.key});
  @override
  State<InkAmountToolPage> createState() => _InkAmountToolPageState();
}

class _InkAmountToolPageState extends State<InkAmountToolPage> {
  double v0 = 50;
  double v1 = 0.02;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '墨水消耗估算',
      subtitle: '按笔画长度估算墨量',
      icon: Icons.water_drop_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '粗略估算书写/绘制所需墨水量（按每米耗墨）。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '总笔画长度',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} m',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每米耗墨',
                  value: v1.clamp(0.001, 1).toDouble(),
                  min: 0.001,
                  max: 1,
                  divisions: 1,
                  format: (v) => '${v.toStringAsFixed(3)} ml/m',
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
                label: '预计耗墨',
                value: (v0 * v1).toStringAsFixed(2),
                unit: 'ml',
                icon: Icons.water_drop_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '每日(7天)',
                value: (v0 * v1 / 7).toStringAsFixed(2),
                unit: 'ml/天',
                icon: Icons.calendar_month_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PaperCostToolPage extends StatefulWidget {
  const PaperCostToolPage({super.key});
  @override
  State<PaperCostToolPage> createState() => _PaperCostToolPageState();
}

class _PaperCostToolPageState extends State<PaperCostToolPage> {
  double v0 = 50;
  double v1 = 1.5;
  double v2 = 10;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '纸张成本',
      subtitle: '张数 × 单价',
      icon: Icons.payments_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算纸张或相纸的成本。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '张数',
                  value: v0.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 张',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '单价',
                  value: v1.clamp(0.01, 100).toDouble(),
                  min: 0.01,
                  max: 100,
                  divisions: 199,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '损耗',
                  value: v2.clamp(0, 50).toDouble(),
                  min: 0,
                  max: 50,
                  divisions: 100,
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
                label: '总成本',
                value: (v0 * v1 * (1 + v2 / 100)).toStringAsFixed(2),
                unit: '元',
                icon: Icons.payments_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '每张实际',
                value: (v1 * (1 + v2 / 100)).toStringAsFixed(2),
                unit: '元',
                icon: Icons.receipt_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PenLifeToolPage extends StatefulWidget {
  const PenLifeToolPage({super.key});
  @override
  State<PenLifeToolPage> createState() => _PenLifeToolPageState();
}

class _PenLifeToolPageState extends State<PenLifeToolPage> {
  double v0 = 500;
  double v1 = 800;
  double v2 = 1;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '笔芯寿命估算',
      subtitle: '按绘制长度估算更换次数',
      icon: Icons.edit_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按总长度与单支笔可写长度估算笔芯数量。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '作业总长度',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} m',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '单支可写',
                  value: v1.clamp(10, 20000).toDouble(),
                  min: 10,
                  max: 20000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} m',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '备用',
                  value: v2.clamp(0, 20).toDouble(),
                  min: 0,
                  max: 20,
                  divisions: 40,
                  format: (v) => '${v.toStringAsFixed(0)} 支',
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
                label: '需要笔芯',
                value: (v0 / v1 + v2).toStringAsFixed(0),
                unit: '支',
                icon: Icons.edit_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '够写作业数',
                value: (v1 / v0).toStringAsFixed(2),
                unit: '次',
                icon: Icons.repeat,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class JobQueueToolPage extends StatefulWidget {
  const JobQueueToolPage({super.key});
  @override
  State<JobQueueToolPage> createState() => _JobQueueToolPageState();
}

class _JobQueueToolPageState extends State<JobQueueToolPage> {
  double v0 = 5;
  double v1 = 120;
  double v2 = 30;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '队列总时长',
      subtitle: '多个作业的时间相加',
      icon: Icons.queue_music,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算多个排版作业串联发送的总时长。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '作业数量',
                  value: v0.clamp(1, 100).toDouble(),
                  min: 1,
                  max: 100,
                  divisions: 198,
                  format: (v) => '${v.toStringAsFixed(0)} 个',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '单个平均时长',
                  value: v1.clamp(1, 20000).toDouble(),
                  min: 1,
                  max: 20000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} s',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '换纸/等待',
                  value: v2.clamp(0, 600).toDouble(),
                  min: 0,
                  max: 600,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} s',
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
                label: '总时长',
                value: (v0 * (v1 + v2)).toStringAsFixed(0),
                unit: 's',
                icon: Icons.queue_music,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总时长(分钟)',
                value: (v0 * (v1 + v2) / 60).toStringAsFixed(1),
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

class LabourCostToolPage extends StatefulWidget {
  const LabourCostToolPage({super.key});
  @override
  State<LabourCostToolPage> createState() => _LabourCostToolPageState();
}

class _LabourCostToolPageState extends State<LabourCostToolPage> {
  double v0 = 120;
  double v1 = 100;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '人工耗时成本',
      subtitle: '按耗时与小时费率',
      icon: Icons.payments_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '把作业耗时换算成人力成本，便于报价。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '耗时',
                  value: v0.clamp(1, 20000).toDouble(),
                  min: 1,
                  max: 20000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} min',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '小时费率',
                  value: v1.clamp(0, 1000).toDouble(),
                  min: 0,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 元/小时',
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
                label: '成本',
                value: (v0 / 60 * v1).toStringAsFixed(2),
                unit: '元',
                icon: Icons.payments_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '每小时产量',
                value: (60 / v0).toStringAsFixed(2),
                unit: '件/小时',
                icon: Icons.speed,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LightExposureToolPage extends StatefulWidget {
  const LightExposureToolPage({super.key});
  @override
  State<LightExposureToolPage> createState() => _LightExposureToolPageState();
}

class _LightExposureToolPageState extends State<LightExposureToolPage> {
  double v0 = 400;
  double v1 = 40;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '光照距离估算',
      subtitle: '画幅与光源距离的关系',
      icon: Icons.light_mode_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按画幅尺寸与镜头/光源参数估算所需距离。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '画幅',
                  value: v0.clamp(10, 5000).toDouble(),
                  min: 10,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '视场角',
                  value: v1.clamp(5, 120).toDouble(),
                  min: 5,
                  max: 120,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} °',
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
                label: '最小距离',
                value: (v0 / (2 * tan_fn(v1 * pi / 360))).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.light_mode_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '建议距离',
                value: (v0 / (2 * tan_fn(v1 * pi / 360)) * 1.2).toStringAsFixed(1),
                unit: 'mm',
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

class PpmAtFeedToolPage extends StatefulWidget {
  const PpmAtFeedToolPage({super.key});
  @override
  State<PpmAtFeedToolPage> createState() => _PpmAtFeedToolPageState();
}

class _PpmAtFeedToolPageState extends State<PpmAtFeedToolPage> {
  double v0 = 1500;
  double v1 = 30;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '每分钟笔画数',
      subtitle: '进给与笔画长度估算',
      icon: Icons.speed,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按进给速度与平均笔画长度估算每分钟可绘制笔画数。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '进给速度',
                  value: v0.clamp(60, 6000).toDouble(),
                  min: 60,
                  max: 6000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm/min',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '平均笔画长度',
                  value: v1.clamp(1, 1000).toDouble(),
                  min: 1,
                  max: 1000,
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
                label: '每分钟笔画',
                value: (v0 / v1).toStringAsFixed(1),
                unit: '笔/min',
                icon: Icons.speed,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '1 分钟字数(10笔/字)',
                value: (v0 / v1 / 10).toStringAsFixed(2),
                unit: '字/min',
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

class StepAngleToolPage extends StatefulWidget {
  const StepAngleToolPage({super.key});
  @override
  State<StepAngleToolPage> createState() => _StepAngleToolPageState();
}

class _StepAngleToolPageState extends State<StepAngleToolPage> {
  double v0 = 90;
  double v1 = 1.8;
  double v2 = 1;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '转角步数',
      subtitle: '角度除以步距角',
      icon: Icons.rotate_right,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按步距角估算旋转指定角度需要的脉冲数。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '旋转角度',
                  value: v0.clamp(1, 3600).toDouble(),
                  min: 1,
                  max: 3600,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} °',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '步距角',
                  value: v1.clamp(0.1, 15).toDouble(),
                  min: 0.1,
                  max: 15,
                  divisions: 29,
                  format: (v) => '${v.toStringAsFixed(2)} °',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '细分',
                  value: v2.clamp(1, 128).toDouble(),
                  min: 1,
                  max: 128,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} ×',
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
                label: '总步数',
                value: (v0 / v1 * v2).toStringAsFixed(0),
                unit: '步',
                icon: Icons.rotate_right,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '整圈步数',
                value: (360 / v1 * v2).toStringAsFixed(0),
                unit: '步',
                icon: Icons.refresh,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LeadScrewToolPage extends StatefulWidget {
  const LeadScrewToolPage({super.key});
  @override
  State<LeadScrewToolPage> createState() => _LeadScrewToolPageState();
}

class _LeadScrewToolPageState extends State<LeadScrewToolPage> {
  double v0 = 10;
  double v1 = 8;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '丝杆导程换算',
      subtitle: '转数 × 导程 = 距离',
      icon: Icons.straighten,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '步进电机每转对应丝杆导程，估算移动距离。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '转数',
                  value: v0.clamp(0.01, 1000).toDouble(),
                  min: 0.01,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} 圈',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '导程',
                  value: v1.clamp(1, 50).toDouble(),
                  min: 1,
                  max: 50,
                  divisions: 98,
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
                label: '移动距离',
                value: (v0 * v1).toStringAsFixed(2),
                unit: 'mm',
                icon: Icons.straighten,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '总步数(200步/圈)',
                value: (v0 * 200).toStringAsFixed(0),
                unit: '步',
                icon: Icons.numbers,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BeltMmToolPage extends StatefulWidget {
  const BeltMmToolPage({super.key});
  @override
  State<BeltMmToolPage> createState() => _BeltMmToolPageState();
}

class _BeltMmToolPageState extends State<BeltMmToolPage> {
  double v0 = 20;
  double v1 = 2;
  double v2 = 16;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '同步带节距',
      subtitle: '带轮齿数 × 节距',
      icon: Icons.settings_input_component,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按同步带轮齿数与节距估算每圈移动距离。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '带轮齿数',
                  value: v0.clamp(5, 200).toDouble(),
                  min: 5,
                  max: 200,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 齿',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '节距',
                  value: v1.clamp(1, 10).toDouble(),
                  min: 1,
                  max: 10,
                  divisions: 18,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '细分',
                  value: v2.clamp(1, 128).toDouble(),
                  min: 1,
                  max: 128,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} ×',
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
                label: '每圈距离',
                value: (v0 * v1).toStringAsFixed(2),
                unit: 'mm',
                icon: Icons.sync,
                tone: TsigTone.tertiary,
              ),
              TsigStatCard(
                label: '每步距离',
                value: (v0 * v1 / (200 * v2)).toStringAsFixed(4),
                unit: 'mm',
                icon: Icons.straighten,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '需要 steps/mm',
                value: (200 * v2 / (v0 * v1)).toStringAsFixed(2),
                unit: '步/mm',
                icon: Icons.tune,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class VoltageDropToolPage extends StatefulWidget {
  const VoltageDropToolPage({super.key});
  @override
  State<VoltageDropToolPage> createState() => _VoltageDropToolPageState();
}

class _VoltageDropToolPageState extends State<VoltageDropToolPage> {
  double v0 = 1;
  double v1 = 2;
  double v2 = 0.5;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '线缆压降估算',
      subtitle: '电流 × 长度 × 电阻率',
      icon: Icons.electric_bolt_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算供电线缆的压降，避免长线导致电压不足。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '电流',
                  value: v0.clamp(0.01, 20).toDouble(),
                  min: 0.01,
                  max: 20,
                  divisions: 39,
                  format: (v) => '${v.toStringAsFixed(2)} A',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '线长',
                  value: v1.clamp(0.1, 50).toDouble(),
                  min: 0.1,
                  max: 50,
                  divisions: 99,
                  format: (v) => '${v.toStringAsFixed(1)} m',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '线径截面积',
                  value: v2.clamp(0.05, 10).toDouble(),
                  min: 0.05,
                  max: 10,
                  divisions: 19,
                  format: (v) => '${v.toStringAsFixed(2)} mm²',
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
                label: '压降',
                value: (v0 * v1 * 0.0175 / v2).toStringAsFixed(3),
                unit: 'V',
                icon: Icons.electric_bolt_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '线缆电阻',
                value: (v1 * 0.0175 / v2).toStringAsFixed(3),
                unit: 'Ω',
                icon: Icons.electric_meter_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PowerNeedToolPage extends StatefulWidget {
  const PowerNeedToolPage({super.key});
  @override
  State<PowerNeedToolPage> createState() => _PowerNeedToolPageState();
}

class _PowerNeedToolPageState extends State<PowerNeedToolPage> {
  double v0 = 24;
  double v1 = 2;
  double v2 = 30;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '电源功率估算',
      subtitle: '电压 × 电流',
      icon: Icons.power_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算主板、舵机与电机的电源功率需求。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '电压',
                  value: v0.clamp(1, 48).toDouble(),
                  min: 1,
                  max: 48,
                  divisions: 94,
                  format: (v) => '${v.toStringAsFixed(0)} V',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '峰值电流',
                  value: v1.clamp(0.1, 20).toDouble(),
                  min: 0.1,
                  max: 20,
                  divisions: 39,
                  format: (v) => '${v.toStringAsFixed(1)} A',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '余量',
                  value: v2.clamp(0, 100).toDouble(),
                  min: 0,
                  max: 100,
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
                label: '功率',
                value: (v0 * v1).toStringAsFixed(1),
                unit: 'W',
                icon: Icons.power_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '建议电源',
                value: (v0 * v1 * (1 + v2 / 100)).toStringAsFixed(1),
                unit: 'W',
                icon: Icons.battery_charging_full,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BatteryHoursToolPage extends StatefulWidget {
  const BatteryHoursToolPage({super.key});
  @override
  State<BatteryHoursToolPage> createState() => _BatteryHoursToolPageState();
}

class _BatteryHoursToolPageState extends State<BatteryHoursToolPage> {
  double v0 = 5000;
  double v1 = 500;
  double v2 = 85;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '电池续航',
      subtitle: '电池容量 ÷ 功耗',
      icon: Icons.battery_charging_full,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按电池容量与平均功耗估算续航。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '电池容量',
                  value: v0.clamp(100, 50000).toDouble(),
                  min: 100,
                  max: 50000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mAh',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '工作电流',
                  value: v1.clamp(10, 10000).toDouble(),
                  min: 10,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mA',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '效率',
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
                label: '续航小时',
                value: (v0 / v1 * v2 / 100).toStringAsFixed(2),
                unit: 'h',
                icon: Icons.battery_charging_full,
                tone: TsigTone.tertiary,
              ),
              TsigStatCard(
                label: '续航分钟',
                value: (v0 / v1 * v2 / 100 * 60).toStringAsFixed(0),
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

class UsbLengthToolPage extends StatefulWidget {
  const UsbLengthToolPage({super.key});
  @override
  State<UsbLengthToolPage> createState() => _UsbLengthToolPageState();
}

class _UsbLengthToolPageState extends State<UsbLengthToolPage> {
  double v0 = 115200;
  double v1 = 1;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: 'USB 线长建议',
      subtitle: '按速率与负载估算',
      icon: Icons.usb,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '给出不同串口速率下的建议 USB 线缆长度（经验值）。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '波特率',
                  value: v0.clamp(9600, 921600).toDouble(),
                  min: 9600,
                  max: 921600,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} bps',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '环境干扰',
                  value: v1.clamp(0, 3).toDouble(),
                  min: 0,
                  max: 3,
                  divisions: 6,
                  format: (v) => '${v.toStringAsFixed(0)} 级',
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
                label: '建议线长',
                value: (max_fn(0.3, 3 - v1 * 0.6) * (1 - min_fn(0.6, v0 / 1000000))).toStringAsFixed(1),
                unit: 'm',
                icon: Icons.usb,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '屏蔽线',
                value: (v1 >= 1 ? 1 : 0).toStringAsFixed(0),
                unit: '建议',
                icon: Icons.shield_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TempRiseToolPage extends StatefulWidget {
  const TempRiseToolPage({super.key});
  @override
  State<TempRiseToolPage> createState() => _TempRiseToolPageState();
}

class _TempRiseToolPageState extends State<TempRiseToolPage> {
  double v0 = 30;
  double v1 = 4;
  double v2 = 2;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '连续作业温升估算',
      subtitle: '按时间估算电机温升',
      icon: Icons.thermostat,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '粗略估算长时间连续作业时的温升，仅供参考。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '单次作业时长',
                  value: v0.clamp(1, 600).toDouble(),
                  min: 1,
                  max: 600,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} min',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '连续次数',
                  value: v1.clamp(1, 100).toDouble(),
                  min: 1,
                  max: 100,
                  divisions: 198,
                  format: (v) => '${v.toStringAsFixed(0)} 次',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每次温升',
                  value: v2.clamp(0.1, 20).toDouble(),
                  min: 0.1,
                  max: 20,
                  divisions: 39,
                  format: (v) => '${v.toStringAsFixed(1)} °C',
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
                label: '累计温升',
                value: (v1 * v2).toStringAsFixed(1),
                unit: '°C',
                icon: Icons.thermostat,
                tone: TsigTone.tertiary,
              ),
              TsigStatCard(
                label: '建议休息',
                value: (v0 * v1 > 120 ? 15 : 5).toStringAsFixed(0),
                unit: 'min',
                icon: Icons.hourglass_bottom,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PaperMoistureToolPage extends StatefulWidget {
  const PaperMoistureToolPage({super.key});
  @override
  State<PaperMoistureToolPage> createState() => _PaperMoistureToolPageState();
}

class _PaperMoistureToolPageState extends State<PaperMoistureToolPage> {
  double v0 = 50;
  double v1 = 25;
  double v2 = 2;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '纸张含水估算',
      subtitle: '纸张暴露时间与湿度',
      icon: Icons.water_drop_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算纸张在环境中放置后的吸湿量，提示是否需要烘干。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '含水率',
                  value: v0.clamp(10, 90).toDouble(),
                  min: 10,
                  max: 90,
                  divisions: 160,
                  format: (v) => '${v.toStringAsFixed(0)} %',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '温度',
                  value: v1.clamp(0, 50).toDouble(),
                  min: 0,
                  max: 50,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(0)} °C',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '暴露小时',
                  value: v2.clamp(0, 72).toDouble(),
                  min: 0,
                  max: 72,
                  divisions: 144,
                  format: (v) => '${v.toStringAsFixed(1)} h',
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
                label: '吸湿指数',
                value: (v0 / 100 * (1 + v1 / 50) * v2).toStringAsFixed(2),
                unit: '',
                icon: Icons.water_drop_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '烘干建议',
                value: (v0 / 100 * (1 + v1 / 50) * v2 > 1.5 ? 1 : 0).toStringAsFixed(0),
                unit: '是/否',
                icon: Icons.dry_outlined,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SolveRateToolPage extends StatefulWidget {
  const SolveRateToolPage({super.key});
  @override
  State<SolveRateToolPage> createState() => _SolveRateToolPageState();
}

class _SolveRateToolPageState extends State<SolveRateToolPage> {
  double v0 = 100;
  double v1 = 42;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '完成率估算',
      subtitle: '已完成 ÷ 总数',
      icon: Icons.trending_up,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '实时计算作业或清单的完成率与剩余量。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '总数',
                  value: v0.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 项',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '已完成',
                  value: v1.clamp(0, 100000).toDouble(),
                  min: 0,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 项',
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
                label: '完成率',
                value: (v1 / v0 * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.trending_up,
                tone: TsigTone.tertiary,
              ),
              TsigStatCard(
                label: '剩余',
                value: (max_fn(0, v0 - v1)).toStringAsFixed(0),
                unit: '项',
                icon: Icons.pending_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ThroughputToolPage extends StatefulWidget {
  const ThroughputToolPage({super.key});
  @override
  State<ThroughputToolPage> createState() => _ThroughputToolPageState();
}

class _ThroughputToolPageState extends State<ThroughputToolPage> {
  double v0 = 35000;
  double v1 = 420;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '吞吐率估算',
      subtitle: '总行数 ÷ 总耗时',
      icon: Icons.speed,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按作业行数与耗时估算平均吞吐率，对比不同配置。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '总行数',
                  value: v0.clamp(1, 500000).toDouble(),
                  min: 1,
                  max: 500000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 行',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '总耗时',
                  value: v1.clamp(1, 86400).toDouble(),
                  min: 1,
                  max: 86400,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} s',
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
                label: '行/秒',
                value: (v0 / v1).toStringAsFixed(1),
                unit: '行/秒',
                icon: Icons.speed,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '行/分钟',
                value: (v0 / v1 * 60).toStringAsFixed(0),
                unit: '行/分',
                icon: Icons.trending_up,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '每行平均',
                value: (v1 / v0 * 1000).toStringAsFixed(2),
                unit: 'ms',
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

class LossRateToolPage extends StatefulWidget {
  const LossRateToolPage({super.key});
  @override
  State<LossRateToolPage> createState() => _LossRateToolPageState();
}

class _LossRateToolPageState extends State<LossRateToolPage> {
  double v0 = 35000;
  double v1 = 12;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '重发率估算',
      subtitle: '重发次数 ÷ 发送行数',
      icon: Icons.replay,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '评估链路稳定性，重发率高时检查线缆或波特率。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '发送行数',
                  value: v0.clamp(1, 500000).toDouble(),
                  min: 1,
                  max: 500000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 行',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '重发次数',
                  value: v1.clamp(0, 100000).toDouble(),
                  min: 0,
                  max: 100000,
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
                label: '重发率',
                value: (v1 / v0 * 100).toStringAsFixed(3),
                unit: '%',
                icon: Icons.replay,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '估算损失时间',
                value: (v1 * 0.03 * 2).toStringAsFixed(1),
                unit: 's',
                icon: Icons.timer_outlined,
                tone: TsigTone.tertiary,
              ),
              TsigStatCard(
                label: '稳定性',
                value: (v1 / v0 < 0.001 ? 1 : 0).toStringAsFixed(0),
                unit: '良好',
                icon: Icons.verified_outlined,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MemoryFontToolPage extends StatefulWidget {
  const MemoryFontToolPage({super.key});
  @override
  State<MemoryFontToolPage> createState() => _MemoryFontToolPageState();
}

class _MemoryFontToolPageState extends State<MemoryFontToolPage> {
  double v0 = 6900;
  double v1 = 60;
  double v2 = 16;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '字库内存估算',
      subtitle: '字形数 × 每字平均点数',
      icon: Icons.memory,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算加载一个字库所需内存，提示大字库性能。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '字形数',
                  value: v0.clamp(1, 50000).toDouble(),
                  min: 1,
                  max: 50000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 字',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '平均点数',
                  value: v1.clamp(1, 500).toDouble(),
                  min: 1,
                  max: 500,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 点',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每点字节',
                  value: v2.clamp(4, 64).toDouble(),
                  min: 4,
                  max: 64,
                  divisions: 120,
                  format: (v) => '${v.toStringAsFixed(0)} B',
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
                label: '估算内存',
                value: (v0 * v1 * v2 / 1048576).toStringAsFixed(1),
                unit: 'MB',
                icon: Icons.memory,
                tone: TsigTone.tertiary,
              ),
              TsigStatCard(
                label: '压缩后(35%)',
                value: (v0 * v1 * v2 / 1048576 * 0.35).toStringAsFixed(1),
                unit: 'MB',
                icon: Icons.archive_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LoadTimeToolPage extends StatefulWidget {
  const LoadTimeToolPage({super.key});
  @override
  State<LoadTimeToolPage> createState() => _LoadTimeToolPageState();
}

class _LoadTimeToolPageState extends State<LoadTimeToolPage> {
  double v0 = 5;
  double v1 = 80;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '字库加载时间',
      subtitle: '字节数 ÷ 读取速度',
      icon: Icons.hourglass_bottom,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算从本地存储加载字库或大文本的时间。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '文件大小',
                  value: v0.clamp(0.1, 500).toDouble(),
                  min: 0.1,
                  max: 500,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} MB',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '读取速度',
                  value: v1.clamp(1, 2000).toDouble(),
                  min: 1,
                  max: 2000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} MB/s',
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
                label: '加载时间',
                value: (v0 / v1).toStringAsFixed(2),
                unit: 's',
                icon: Icons.hourglass_bottom,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '加载时间(毫秒)',
                value: (v0 / v1 * 1000).toStringAsFixed(0),
                unit: 'ms',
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

class JitterFlowToolPage extends StatefulWidget {
  const JitterFlowToolPage({super.key});
  @override
  State<JitterFlowToolPage> createState() => _JitterFlowToolPageState();
}

class _JitterFlowToolPageState extends State<JitterFlowToolPage> {
  double v0 = 0.5;
  double v1 = 12;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '抖动强度评估',
      subtitle: '抖动与字号的比值',
      icon: Icons.gesture,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '检查手写抖动相对字号是否过大，避免行气散乱。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '抖动',
                  value: v0.clamp(0, 5).toDouble(),
                  min: 0,
                  max: 5,
                  divisions: 10,
                  format: (v) => '${v.toStringAsFixed(2)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '字号',
                  value: v1.clamp(4, 60).toDouble(),
                  min: 4,
                  max: 60,
                  divisions: 112,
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
                label: '抖动占比',
                value: (v0 / v1 * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.gesture,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '观感建议',
                value: (v0 / v1 > 0.12 ? 1 : 0).toStringAsFixed(0),
                unit: '过强/适中',
                icon: Icons.info_outline,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LineSpeedToolPage extends StatefulWidget {
  const LineSpeedToolPage({super.key});
  @override
  State<LineSpeedToolPage> createState() => _LineSpeedToolPageState();
}

class _LineSpeedToolPageState extends State<LineSpeedToolPage> {
  double v0 = 170;
  double v1 = 1500;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '每行耗时',
      subtitle: '行宽 ÷ 进给',
      icon: Icons.timer_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算一整行文字从起笔到收笔的时间。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '行宽',
                  value: v0.clamp(1, 2000).toDouble(),
                  min: 1,
                  max: 2000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '进给',
                  value: v1.clamp(60, 6000).toDouble(),
                  min: 60,
                  max: 6000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm/min',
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
                label: '单行耗时',
                value: (v0 / v1 * 60).toStringAsFixed(2),
                unit: 's',
                icon: Icons.timer_outlined,
                tone: TsigTone.tertiary,
              ),
              TsigStatCard(
                label: '10行耗时',
                value: (v0 / v1 * 60 * 10).toStringAsFixed(1),
                unit: 's',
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

class PageSpeedToolPage extends StatefulWidget {
  const PageSpeedToolPage({super.key});
  @override
  State<PageSpeedToolPage> createState() => _PageSpeedToolPageState();
}

class _PageSpeedToolPageState extends State<PageSpeedToolPage> {
  double v0 = 7;
  double v1 = 20;
  double v2 = 30;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '整页耗时估算',
      subtitle: '每行耗时 × 行数',
      icon: Icons.schedule,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按每行耗时与行数估算整页时间，不含空走与延时。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '每行耗时',
                  value: v0.clamp(0.1, 600).toDouble(),
                  min: 0.1,
                  max: 600,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} s',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '行数',
                  value: v1.clamp(1, 1000).toDouble(),
                  min: 1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 行',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '空走/笔延时',
                  value: v2.clamp(0, 10000).toDouble(),
                  min: 0,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} s',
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
                label: '整页时间',
                value: (v0 * v1 + v2).toStringAsFixed(1),
                unit: 's',
                icon: Icons.schedule,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '整页(分钟)',
                value: ((v0 * v1 + v2) / 60).toStringAsFixed(2),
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

class PageCostToolPage extends StatefulWidget {
  const PageCostToolPage({super.key});
  @override
  State<PageCostToolPage> createState() => _PageCostToolPageState();
}

class _PageCostToolPageState extends State<PageCostToolPage> {
  double v0 = 0.3;
  double v1 = 0.5;
  double v2 = 0.02;
  double v3 = 0.1;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '每页耗材成本',
      subtitle: '纸张 + 墨 + 电',
      icon: Icons.receipt_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算每页的耗材成本，方便作品定价。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '纸张成本',
                  value: v0.clamp(0, 100).toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '墨水成本',
                  value: v1.clamp(0, 100).toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '电费',
                  value: v2.clamp(0, 10).toDouble(),
                  min: 0,
                  max: 10,
                  divisions: 20,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '设备折旧',
                  value: v3.clamp(0, 100).toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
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
                label: '每页成本',
                value: (v0 + v1 + v2 + v3).toStringAsFixed(2),
                unit: '元',
                icon: Icons.receipt_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '含30%利润',
                value: ((v0 + v1 + v2 + v3) * 1.3).toStringAsFixed(2),
                unit: '元',
                icon: Icons.payments_outlined,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BatchCostToolPage extends StatefulWidget {
  const BatchCostToolPage({super.key});
  @override
  State<BatchCostToolPage> createState() => _BatchCostToolPageState();
}

class _BatchCostToolPageState extends State<BatchCostToolPage> {
  double v0 = 0.9;
  double v1 = 100;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '批量成本',
      subtitle: '单页成本 × 份数',
      icon: Icons.storefront_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '批量制作同一作品时的总耗材成本。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '单页成本',
                  value: v0.clamp(0, 1000).toDouble(),
                  min: 0,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '份数',
                  value: v1.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 份',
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
                label: '总成本',
                value: (v0 * v1).toStringAsFixed(2),
                unit: '元',
                icon: Icons.storefront_outlined,
                tone: TsigTone.tertiary,
              ),
              TsigStatCard(
                label: '每份售价(50%)',
                value: (v0 * 1.5).toStringAsFixed(2),
                unit: '元',
                icon: Icons.payments_outlined,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FontCoverageToolPage extends StatefulWidget {
  const FontCoverageToolPage({super.key});
  @override
  State<FontCoverageToolPage> createState() => _FontCoverageToolPageState();
}

class _FontCoverageToolPageState extends State<FontCoverageToolPage> {
  double v0 = 2500;
  double v1 = 3500;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '字体覆盖率',
      subtitle: '已覆盖 ÷ 总字符',
      icon: Icons.fact_check_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按文本字符集与字体字形数估算覆盖率。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '文本字符集',
                  value: v0.clamp(1, 50000).toDouble(),
                  min: 1,
                  max: 50000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 字',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '字体字形',
                  value: v1.clamp(1, 50000).toDouble(),
                  min: 1,
                  max: 50000,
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
                label: '覆盖率',
                value: (min_fn(1, v1 / v0) * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.fact_check_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '缺字预估',
                value: (max_fn(0, v0 - v1)).toStringAsFixed(0),
                unit: '字',
                icon: Icons.report_problem_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FontMixToolPage extends StatefulWidget {
  const FontMixToolPage({super.key});
  @override
  State<FontMixToolPage> createState() => _FontMixToolPageState();
}

class _FontMixToolPageState extends State<FontMixToolPage> {
  double v0 = 500;
  double v1 = 1000;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '混排字库数',
      subtitle: '按覆盖率估算需几个字库',
      icon: Icons.font_download_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '当单字库缺字时，估算需要混合几个字库补全。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '缺字数量',
                  value: v0.clamp(1, 50000).toDouble(),
                  min: 1,
                  max: 50000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 字',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '单字库可用',
                  value: v1.clamp(1, 50000).toDouble(),
                  min: 1,
                  max: 50000,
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
                label: '需要字库',
                value: ((v0 / v1).ceil()).toStringAsFixed(0),
                unit: '个',
                icon: Icons.font_download_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '剩余余量',
                value: ((v0 / v1).ceil() * v1 - v0).toStringAsFixed(0),
                unit: '字',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LatinWidthToolPage extends StatefulWidget {
  const LatinWidthToolPage({super.key});
  @override
  State<LatinWidthToolPage> createState() => _LatinWidthToolPageState();
}

class _LatinWidthToolPageState extends State<LatinWidthToolPage> {
  double v0 = 40;
  double v1 = 12;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '西文宽度估算',
      subtitle: '字符数 × 0.55 字宽',
      icon: Icons.text_fields,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '快速估算西文/数字行的相对宽度（汉字为 1 字宽）。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '字符数',
                  value: v0.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 字符',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '字号',
                  value: v1.clamp(3, 60).toDouble(),
                  min: 3,
                  max: 60,
                  divisions: 114,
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
                label: '估算宽度',
                value: (v0 * 0.55 * v1).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.text_fields,
                tone: TsigTone.tertiary,
              ),
              TsigStatCard(
                label: '等效汉字数',
                value: (v0 * 0.55).toStringAsFixed(1),
                unit: '字',
                icon: Icons.translate,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MixedWidthToolPage extends StatefulWidget {
  const MixedWidthToolPage({super.key});
  @override
  State<MixedWidthToolPage> createState() => _MixedWidthToolPageState();
}

class _MixedWidthToolPageState extends State<MixedWidthToolPage> {
  double v0 = 10;
  double v1 = 10;
  double v2 = 2;
  double v3 = 12;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '中英混排宽度',
      subtitle: '汉字 + 空格 + 西文',
      icon: Icons.translate,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按汉字数、西文数与空格数估算整行宽度。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '汉字数',
                  value: v0.clamp(0, 1000).toDouble(),
                  min: 0,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 字',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '西文字符',
                  value: v1.clamp(0, 1000).toDouble(),
                  min: 0,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 字符',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '空格数',
                  value: v2.clamp(0, 1000).toDouble(),
                  min: 0,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 个',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '字号',
                  value: v3.clamp(3, 60).toDouble(),
                  min: 3,
                  max: 60,
                  divisions: 114,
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
                label: '估算宽度',
                value: ((v0 + v1 * 0.55 + v2 * 0.3) * v3).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.translate,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总字符数',
                value: (v0 + v1 + v2).toStringAsFixed(0),
                unit: '字符',
                icon: Icons.format_list_numbered,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class QuotePagesToolPage extends StatefulWidget {
  const QuotePagesToolPage({super.key});
  @override
  State<QuotePagesToolPage> createState() => _QuotePagesToolPageState();
}

class _QuotePagesToolPageState extends State<QuotePagesToolPage> {
  double v0 = 500;
  double v1 = 100;
  double v2 = 2;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '作品页数估算',
      subtitle: '按模板与文本量',
      icon: Icons.menu_book_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '根据字数、每页容量与模板页数估算作品印刷/书写页数。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '总字数',
                  value: v0.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 字',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每页字数',
                  value: v1.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 字',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '封面/封底',
                  value: v2.clamp(0, 10).toDouble(),
                  min: 0,
                  max: 10,
                  divisions: 20,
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
                label: '总页数',
                value: ((v0 / v1).ceil() + v2).toStringAsFixed(0),
                unit: '页',
                icon: Icons.menu_book_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '需纸张',
                value: (((v0 / v1).ceil() + v2) / 2).toStringAsFixed(1),
                unit: '张',
                icon: Icons.description_outlined,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class InkBlendToolPage extends StatefulWidget {
  const InkBlendToolPage({super.key});
  @override
  State<InkBlendToolPage> createState() => _InkBlendToolPageState();
}

class _InkBlendToolPageState extends State<InkBlendToolPage> {
  double v0 = 70;
  double v1 = 20;
  double v2 = 200;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '墨色混合估算',
      subtitle: '两种墨色比例',
      icon: Icons.palette_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按两种墨色比例估算混合后的灰度（简化线性模型）。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '主墨比例',
                  value: v0.clamp(0, 100).toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} %',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '主墨灰度',
                  value: v1.clamp(0, 255).toDouble(),
                  min: 0,
                  max: 255,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)}',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '辅墨灰度',
                  value: v2.clamp(0, 255).toDouble(),
                  min: 0,
                  max: 255,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)}',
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
                label: '混合灰度',
                value: (v1 * v0 / 100 + v2 * (100 - v0) / 100).toStringAsFixed(1),
                unit: '',
                icon: Icons.palette_outlined,
                tone: TsigTone.tertiary,
              ),
              TsigStatCard(
                label: '对比度建议',
                value: (v1 * v0 / 100 + v2 * (100 - v0) / 100 > 128 ? 1 : 0).toStringAsFixed(0),
                unit: '浅/深',
                icon: Icons.contrast,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class GoldWeightToolPage extends StatefulWidget {
  const GoldWeightToolPage({super.key});
  @override
  State<GoldWeightToolPage> createState() => _GoldWeightToolPageState();
}

class _GoldWeightToolPageState extends State<GoldWeightToolPage> {
  double v0 = 100;
  double v1 = 0.12;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '金箔重量估算',
      subtitle: '面积 × 面密度',
      icon: Icons.scale_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算金箔或金墨的重量（仅供参考）。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '面积',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} cm²',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '面密度',
                  value: v1.clamp(0.001, 10).toDouble(),
                  min: 0.001,
                  max: 10,
                  divisions: 19,
                  format: (v) => '${v.toStringAsFixed(3)} mg/cm²',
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
                label: '重量',
                value: (v0 * v1).toStringAsFixed(2),
                unit: 'mg',
                icon: Icons.scale_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '重量(克)',
                value: (v0 * v1 / 1000).toStringAsFixed(4),
                unit: 'g',
                icon: Icons.fitness_center,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SunGlareToolPage extends StatefulWidget {
  const SunGlareToolPage({super.key});
  @override
  State<SunGlareToolPage> createState() => _SunGlareToolPageState();
}

class _SunGlareToolPageState extends State<SunGlareToolPage> {
  double v0 = 45;
  double v1 = 0;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '光照角度估算',
      subtitle: '入射角与反射',
      icon: Icons.wb_sunny_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算自然光入射角与反射方向，辅助作品拍摄布光。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '太阳高度角',
                  value: v0.clamp(0, 90).toDouble(),
                  min: 0,
                  max: 90,
                  divisions: 180,
                  format: (v) => '${v.toStringAsFixed(0)} °',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '表面倾角',
                  value: v1.clamp(-90, 90).toDouble(),
                  min: -90,
                  max: 90,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} °',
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
                label: '反射角',
                value: (v0 * 2 - v1).toStringAsFixed(1),
                unit: '°',
                icon: Icons.wb_sunny_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '正午判断',
                value: (v0 > 45 ? 1 : 0).toStringAsFixed(0),
                unit: '是/否',
                icon: Icons.light_mode_outlined,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class OrbitTimeToolPage extends StatefulWidget {
  const OrbitTimeToolPage({super.key});
  @override
  State<OrbitTimeToolPage> createState() => _OrbitTimeToolPageState();
}

class _OrbitTimeToolPageState extends State<OrbitTimeToolPage> {
  double v0 = 90;
  double v1 = 30;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '机械运动时间',
      subtitle: '角度 ÷ 角速度',
      icon: Icons.rotate_right,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按角速度估算转台或旋转轴转动时间。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '旋转角度',
                  value: v0.clamp(1, 36000).toDouble(),
                  min: 1,
                  max: 36000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} °',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '角速度',
                  value: v1.clamp(0.1, 3600).toDouble(),
                  min: 0.1,
                  max: 3600,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} °/s',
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
                label: '运动时间',
                value: (v0 / v1).toStringAsFixed(2),
                unit: 's',
                icon: Icons.rotate_right,
                tone: TsigTone.tertiary,
              ),
              TsigStatCard(
                label: '每分钟圈数',
                value: (v1 * 60 / 360).toStringAsFixed(2),
                unit: 'rpm',
                icon: Icons.refresh,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class VibrationFreqToolPage extends StatefulWidget {
  const VibrationFreqToolPage({super.key});
  @override
  State<VibrationFreqToolPage> createState() => _VibrationFreqToolPageState();
}

class _VibrationFreqToolPageState extends State<VibrationFreqToolPage> {
  double v0 = 6000;
  double v1 = 2;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '振动频率估算',
      subtitle: '转速换算频率',
      icon: Icons.vibration,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '把电机或主轴转速换算成振动频率，判断共振风险。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '转速',
                  value: v0.clamp(1, 60000).toDouble(),
                  min: 1,
                  max: 60000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} rpm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '叶片/齿轮数',
                  value: v1.clamp(1, 100).toDouble(),
                  min: 1,
                  max: 100,
                  divisions: 198,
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
                label: '频率',
                value: (v0 / 60 * v1).toStringAsFixed(1),
                unit: 'Hz',
                icon: Icons.vibration,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '周期',
                value: (1000 / (v0 / 60 * v1)).toStringAsFixed(2),
                unit: 'ms',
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

class CableCapacityToolPage extends StatefulWidget {
  const CableCapacityToolPage({super.key});
  @override
  State<CableCapacityToolPage> createState() => _CableCapacityToolPageState();
}

class _CableCapacityToolPageState extends State<CableCapacityToolPage> {
  double v0 = 300;
  double v1 = 300;
  double v2 = 100;
  double v3 = 150;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '线束长度规划',
      subtitle: '各轴行程与线束余量',
      icon: Icons.cable_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按各轴行程与走线余量估算线束长度。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: 'X 行程',
                  value: v0.clamp(0, 3000).toDouble(),
                  min: 0,
                  max: 3000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: 'Y 行程',
                  value: v1.clamp(0, 3000).toDouble(),
                  min: 0,
                  max: 3000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: 'Z 行程',
                  value: v2.clamp(0, 1000).toDouble(),
                  min: 0,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '余量',
                  value: v3.clamp(0, 1000).toDouble(),
                  min: 0,
                  max: 1000,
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
                label: 'X 线束',
                value: (v0 + v3).toStringAsFixed(0),
                unit: 'mm',
                icon: Icons.cable_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: 'Y 线束',
                value: (v1 + v3).toStringAsFixed(0),
                unit: 'mm',
                icon: Icons.cable_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: 'Z 线束',
                value: (v2 + v3).toStringAsFixed(0),
                unit: 'mm',
                icon: Icons.cable_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '总长',
                value: (v0 + v1 + v2 + v3 * 3).toStringAsFixed(0),
                unit: 'mm',
                icon: Icons.straighten,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MaintenanceToolPage extends StatefulWidget {
  const MaintenanceToolPage({super.key});
  @override
  State<MaintenanceToolPage> createState() => _MaintenanceToolPageState();
}

class _MaintenanceToolPageState extends State<MaintenanceToolPage> {
  double v0 = 4;
  double v1 = 200;
  double v2 = 60;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '维护周期估算',
      subtitle: '按日均使用量',
      icon: Icons.build_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按每日作业量与维护阈值估算下次维护时间。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '每日作业',
                  value: v0.clamp(1, 100).toDouble(),
                  min: 1,
                  max: 100,
                  divisions: 198,
                  format: (v) => '${v.toStringAsFixed(0)} 次',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '维护阈值',
                  value: v1.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 次',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '已运行',
                  value: v2.clamp(0, 5000).toDouble(),
                  min: 0,
                  max: 5000,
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
                label: '剩余次数',
                value: (max_fn(0, v1 - v2)).toStringAsFixed(0),
                unit: '次',
                icon: Icons.build_outlined,
                tone: TsigTone.tertiary,
              ),
              TsigStatCard(
                label: '剩余天数',
                value: (max_fn(0, v1 - v2) / v0).toStringAsFixed(1),
                unit: '天',
                icon: Icons.calendar_month_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class StorageDaysToolPage extends StatefulWidget {
  const StorageDaysToolPage({super.key});
  @override
  State<StorageDaysToolPage> createState() => _StorageDaysToolPageState();
}

class _StorageDaysToolPageState extends State<StorageDaysToolPage> {
  double v0 = 2;
  double v1 = 512;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '日志存储时长',
      subtitle: '日志日增量与容量',
      icon: Icons.storage_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算设备存储能保存多少天的日志（按文本日志线性估算）。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '每天日志',
                  value: v0.clamp(0.01, 1000).toDouble(),
                  min: 0.01,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} MB',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '可用容量',
                  value: v1.clamp(1, 65536).toDouble(),
                  min: 1,
                  max: 65536,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} MB',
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
                label: '可保存天数',
                value: (v1 / v0).toStringAsFixed(1),
                unit: '天',
                icon: Icons.storage_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '可保存月数',
                value: (v1 / v0 / 30).toStringAsFixed(2),
                unit: '月',
                icon: Icons.calendar_month_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ChunkCountToolPage extends StatefulWidget {
  const ChunkCountToolPage({super.key});
  @override
  State<ChunkCountToolPage> createState() => _ChunkCountToolPageState();
}

class _ChunkCountToolPageState extends State<ChunkCountToolPage> {
  double v0 = 1024;
  double v1 = 1;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '分块数量',
      subtitle: '总字节 ÷ 块大小',
      icon: Icons.view_module_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算 TSIG-OFF 上传或作业分块的数量与开销。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '作业大小',
                  value: v0.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} KB',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '块大小',
                  value: v1.clamp(0.1, 64).toDouble(),
                  min: 0.1,
                  max: 64,
                  divisions: 127,
                  format: (v) => '${v.toStringAsFixed(1)} KB',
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
                label: '分块数量',
                value: ((v0 / v1).ceil()).toStringAsFixed(0),
                unit: '块',
                icon: Icons.view_module_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '协议头开销',
                value: (((v0 / v1).ceil() * 16) / 1024).toStringAsFixed(2),
                unit: 'KB',
                icon: Icons.memory,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ChecksumRateToolPage extends StatefulWidget {
  const ChecksumRateToolPage({super.key});
  @override
  State<ChecksumRateToolPage> createState() => _ChecksumRateToolPageState();
}

class _ChecksumRateToolPageState extends State<ChecksumRateToolPage> {
  double v0 = 1024;
  double v1 = 200;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '校验开销',
      subtitle: 'CRC 计算时间估算',
      icon: Icons.fingerprint,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按吞吐估算 CRC32 校验时间（经验值）。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '数据量',
                  value: v0.clamp(1, 1000000).toDouble(),
                  min: 1,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} KB',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '校验吞吐',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} MB/s',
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
                label: '校验时间',
                value: (v0 / 1024 / v1).toStringAsFixed(3),
                unit: 's',
                icon: Icons.fingerprint,
                tone: TsigTone.tertiary,
              ),
              TsigStatCard(
                label: '校验时间(毫秒)',
                value: (v0 / 1024 / v1 * 1000).toStringAsFixed(1),
                unit: 'ms',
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

class FrameRateToolPage extends StatefulWidget {
  const FrameRateToolPage({super.key});
  @override
  State<FrameRateToolPage> createState() => _FrameRateToolPageState();
}

class _FrameRateToolPageState extends State<FrameRateToolPage> {
  double v0 = 1000;
  double v1 = 60;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '帧速率估算',
      subtitle: '帧数 ÷ 时间',
      icon: Icons.speed,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算通信帧或状态上报的速率。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '帧数',
                  value: v0.clamp(1, 1000000).toDouble(),
                  min: 1,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 帧',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '时间',
                  value: v1.clamp(0.1, 86400).toDouble(),
                  min: 0.1,
                  max: 86400,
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
                label: '帧/秒',
                value: (v0 / v1).toStringAsFixed(2),
                unit: '帧/秒',
                icon: Icons.speed,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '每帧间隔',
                value: (v1 / v0 * 1000).toStringAsFixed(2),
                unit: 'ms',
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

class RetryTimeToolPage extends StatefulWidget {
  const RetryTimeToolPage({super.key});
  @override
  State<RetryTimeToolPage> createState() => _RetryTimeToolPageState();
}

class _RetryTimeToolPageState extends State<RetryTimeToolPage> {
  double v0 = 10;
  double v1 = 0.5;
  double v2 = 2;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '重传时间估算',
      subtitle: '重发次数 × 超时',
      icon: Icons.replay,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算因丢包导致的重传总等待时间。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '重传次数',
                  value: v0.clamp(0, 10000).toDouble(),
                  min: 0,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 次',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '超时',
                  value: v1.clamp(0.01, 10).toDouble(),
                  min: 0.01,
                  max: 10,
                  divisions: 19,
                  format: (v) => '${v.toStringAsFixed(2)} s',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '退避倍数',
                  value: v2.clamp(1, 5).toDouble(),
                  min: 1,
                  max: 5,
                  divisions: 8,
                  format: (v) => '${v.toStringAsFixed(1)} ×',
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
                label: '总等待',
                value: (v0 * v1 * v2).toStringAsFixed(2),
                unit: 's',
                icon: Icons.replay,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '最长等待',
                value: (v1 * v2).toStringAsFixed(2),
                unit: 's',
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

class ThermalDriftToolPage extends StatefulWidget {
  const ThermalDriftToolPage({super.key});
  @override
  State<ThermalDriftToolPage> createState() => _ThermalDriftToolPageState();
}

class _ThermalDriftToolPageState extends State<ThermalDriftToolPage> {
  double v0 = 300;
  double v1 = 10;
  double v2 = 23;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '热膨胀误差',
      subtitle: '长度 × 温升 × 膨胀系数',
      icon: Icons.thermostat,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算铝/钢导轨因温升产生的长度误差。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '长度',
                  value: v0.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '温升',
                  value: v1.clamp(0, 80).toDouble(),
                  min: 0,
                  max: 80,
                  divisions: 160,
                  format: (v) => '${v.toStringAsFixed(1)} °C',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '膨胀系数',
                  value: v2.clamp(1, 50).toDouble(),
                  min: 1,
                  max: 50,
                  divisions: 98,
                  format: (v) => '${v.toStringAsFixed(0)} µm/m/°C',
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
                label: '膨胀量',
                value: (v0 * v1 * v2 / 1000).toStringAsFixed(2),
                unit: 'µm',
                icon: Icons.thermostat,
                tone: TsigTone.tertiary,
              ),
              TsigStatCard(
                label: '换算 mm',
                value: (v0 * v1 * v2 / 1000000).toStringAsFixed(4),
                unit: 'mm',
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

class CalibErrorToolPage extends StatefulWidget {
  const CalibErrorToolPage({super.key});
  @override
  State<CalibErrorToolPage> createState() => _CalibErrorToolPageState();
}

class _CalibErrorToolPageState extends State<CalibErrorToolPage> {
  double v0 = 100;
  double v1 = 99.5;
  double v2 = 80;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '校准误差估算',
      subtitle: '误差 ÷ 测量长度',
      icon: Icons.tune,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '根据实测偏差估算 steps/mm 的修正比例与误差百分比。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '指令距离',
                  value: v0.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '实测距离',
                  value: v1.clamp(0.1, 5000).toDouble(),
                  min: 0.1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '当前 steps/mm',
                  value: v2.clamp(1, 400).toDouble(),
                  min: 1,
                  max: 400,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 步/mm',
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
                label: '比例误差',
                value: ((v1 - v0) / v0 * 100).toStringAsFixed(3),
                unit: '%',
                icon: Icons.tune,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '新 steps/mm',
                value: (v2 * v0 / v1).toStringAsFixed(2),
                unit: '步/mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MotorRefToolPage extends StatelessWidget {
  const MotorRefToolPage({super.key});
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '常见步进电机参考',
      subtitle: '步距角、电流与用途',
      icon: Icons.settings_input_component,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '常见小型步进电机参数速查，具体以驱动器与机械设计为准。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['类型', '步距角', '典型用途'],
            rows: const [
              ['NEMA 17', '1.8°', '写字机 X/Y 轴'],
              ['NEMA 23', '1.8°', '大幅面绘图机'],
              ['42 混合式', '1.8°', '桌面 CNc'],
              ['28 微型步进', '1.8°', '轻量笔架'],
              ['闭环步进', '1.8°', '高精度平台'],
            ],
          ),
        ],
      ),
    );
  }
}

class ServoRefToolPage extends StatelessWidget {
  const ServoRefToolPage({super.key});
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '常见舵机参考',
      subtitle: '9g / MG996R 等',
      icon: Icons.settings_input_component,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '舵机笔控参数参考；实际角度范围与供电电压需实机确认。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['型号', '扭矩', '适用'],
            rows: const [
              ['SG90', '约 1.8 kg·cm', '轻量抬笔'],
              ['MG90S', '约 2.2 kg·cm', '金属齿小舵机'],
              ['MG996R', '约 11 kg·cm', '较重笔架'],
              ['DS3218', '约 20 kg·cm', '大幅面抬笔'],
              ['数字舵机', '按型号', '更精准定位'],
            ],
          ),
        ],
      ),
    );
  }
}

class DriverRefToolPage extends StatelessWidget {
  const DriverRefToolPage({super.key});
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '步进驱动参考',
      subtitle: 'A4988 / DRV8825 / TMC',
      icon: Icons.memory,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '常见步进驱动模块与细分设置提示。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['驱动', '细分', '注意'],
            rows: const [
              ['A4988', '1–16', 'Vref 调整'],
              ['DRV8825', '1–32', '散热片'],
              ['TMC2208', '1–16', '静音'],
              ['TMC2209', '1–16', 'UART 配置'],
              ['TB6600', '1–32', '大电流'],
            ],
          ),
        ],
      ),
    );
  }
}

class FirmwareSettingRefToolPage extends StatelessWidget {
  const FirmwareSettingRefToolPage({super.key});
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: 'GRBL 常用设置',
      subtitle: '\$ 参数速查',
      icon: Icons.tune,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: 'GRBL 常用 \$ 设置含义（完整表以官方文档为准）。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['参数', '含义', '常用值'],
            rows: const [
              ['\$0', '步进脉冲微秒', '10'],
              ['\$1', '电机空闲延时 ms', '255'],
              ['\$2', '步进反转端口掩码', '0'],
              ['\$3', '方向反转端口掩码', '0'],
              ['\$4', '步进使能反转', '0'],
              ['\$5', '限位反转', '0'],
              ['\$6', '舵机/步进笔控', '0/1'],
              ['\$30', '最大主轴/舵机值', '1000'],
              ['\$31', '最小主轴/舵机值', '0'],
              ['\$32', '激光模式', '0/1'],
              ['\$100', 'X steps/mm', '80'],
              ['\$101', 'Y steps/mm', '80'],
              ['\$110', 'X 最大速率', '3000'],
              ['\$120', 'X 加速度', '200'],
            ],
          ),
        ],
      ),
    );
  }
}

class ErrCodeRefToolPage extends StatelessWidget {
  const ErrCodeRefToolPage({super.key});
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: 'GRBL 错误码',
      subtitle: 'error:N 常见错误',
      icon: Icons.error_outline,
      tone: TsigTone.danger,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: 'GRBL error 码参考，Host 会给出中文提示。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['码', '含义'],
            rows: const [
              ['1', 'G 代码字词格式错误'],
              ['2', '缺少数字或负号'],
              ['3', '系统命令无效'],
              ['20', '不支持的 G 代码'],
              ['21', '同一行多个模态 G 代码'],
              ['22', '未设置进给率'],
              ['23', '未设置坐标系'],
              ['24', '同一行多个 M 代码'],
              ['25', '重复字词'],
              ['26', '行号错误'],
              ['27', '未设置进给率'],
            ],
          ),
        ],
      ),
    );
  }
}

class AlarmRefToolPage extends StatelessWidget {
  const AlarmRefToolPage({super.key});
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: 'GRBL Alarm 码',
      subtitle: 'ALARM:N 常见原因',
      icon: Icons.warning_amber_rounded,
      tone: TsigTone.warning,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: 'GRBL 报警码参考；解锁前必须先排查原因。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['码', '含义'],
            rows: const [
              ['1', '硬限位'],
              ['2', '软限位'],
              ['3', '复位过程中移动'],
              ['4', '复位失败'],
              ['5', '探针失败'],
              ['6', '步进丢步'],
              ['7', 'EEPROM 读取失败'],
              ['8', 'EEPROM 写入失败'],
              ['9', 'EEPROM 校验失败'],
            ],
          ),
        ],
      ),
    );
  }
}

class PaperEdgeRefToolPage extends StatelessWidget {
  const PaperEdgeRefToolPage({super.key});
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '纸张边缘处理',
      subtitle: '留白、裁切与装订',
      icon: Icons.content_cut,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '常见装订与裁切留边建议。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['方式', '建议留边', '说明'],
            rows: const [
              ['骑马钉', '每边 ≥ 5 mm', '页数为 4 的倍数'],
              ['胶装', '书脊 ≥ 8 mm', '留胶位'],
              ['裁切', '出血 ≥ 3 mm', '避免白边'],
              ['打孔', '内侧 ≥ 12 mm', '双孔/活页'],
              ['折页', '折线处 ≥ 5 mm', '避免折到字'],
            ],
          ),
        ],
      ),
    );
  }
}

class ToolRefToolPage extends StatelessWidget {
  const ToolRefToolPage({super.key});
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '工具箱分类',
      subtitle: '按用途快速查找',
      icon: Icons.handyman_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: 'TSIG 工具箱分类说明。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['分类', '内容'],
            rows: const [
              ['排版与纸张', '纸张库、文本统计、字符频率'],
              ['创作模板', '53 个模板与文案'],
              ['字库与字体', '体检、画廊、字体对比'],
              ['G-code', '分析、轨迹、时间、排序、分块、速查'],
              ['机器与固件', '单位、坐标、矩阵、笔控、校准、作业摘要'],
              ['参考与帮助', '快捷键、FAQ、技巧、术语、关于'],
              ['MD3E', '组件画廊、色彩角色、字阶、动效实验室'],
              ['计算工具', '步进、纸张、成本、时间等计算器'],
              ['参考速查', '单位、命令、驱动、电机'],
              ['清单工具', '作业安全、字库、恢复、维护'],
            ],
          ),
        ],
      ),
    );
  }
}

class FontCmdRefToolPage extends StatelessWidget {
  const FontCmdRefToolPage({super.key});
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '字形命令参考',
      subtitle: 'gfont 命令字节',
      icon: Icons.code,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: 'gfont 字形命令字节含义。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['命令', '含义', '消耗浮点'],
            rows: const [
              ['0x00', 'MoveTo 笔画起点', '2'],
              ['0x01', 'LineTo 连续折线', '2'],
              ['0x02', '三次贝塞尔曲线', '6'],
              ['其他', '未知（跳过该字）', '—'],
            ],
          ),
        ],
      ),
    );
  }
}

class GestureRefToolPage extends StatelessWidget {
  const GestureRefToolPage({super.key});
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '边缘手势参考',
      subtitle: '移动端手势',
      icon: Icons.touch_app_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: 'TSIG 移动端手势说明。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['手势', '动作'],
            rows: const [
              ['点击', '选择/打开'],
              ['长按卡片', '不可用/预留'],
              ['左右滑动', '分页切换/返回'],
              ['下拉', '刷新内容（预留）'],
              ['双指缩放', '创作台预览缩放'],
            ],
          ),
        ],
      ),
    );
  }
}

class ShortcutRefToolPage extends StatelessWidget {
  const ShortcutRefToolPage({super.key});
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '平台快捷键差异',
      subtitle: 'Windows / macOS / Linux',
      icon: Icons.keyboard_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '不同桌面平台的修饰键差异。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['功能', 'Windows/Linux', 'macOS'],
            rows: const [
              ['保存', 'Ctrl+S', 'Cmd+S'],
              ['搜索', 'Ctrl+K', 'Cmd+K'],
              ['开始书写', 'Ctrl+Enter', 'Cmd+Enter'],
              ['暂停', 'Ctrl+Shift+P', 'Cmd+Shift+P'],
              ['回原点', 'Ctrl+R', 'Cmd+R'],
              ['设置', 'Ctrl+,', 'Cmd+,'],
            ],
          ),
        ],
      ),
    );
  }
}

class ShippingToolPage extends StatefulWidget {
  const ShippingToolPage({super.key});
  @override
  State<ShippingToolPage> createState() => _ShippingToolPageState();
}

class _ShippingToolPageState extends State<ShippingToolPage> {
  final Set<int> _done = <int>{};
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '寄送检查',
      subtitle: '作品打包与物流清单',
      icon: Icons.local_shipping_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '寄送作品前的防护与信息检查。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / 8 项',
            trailing: TextButton(onPressed: () => setState(() => _done.clear()), child: const Text('重置')),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / 8,
              trailing: '${(_done.length / 8 * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 8; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) { _done.add(i); } else { _done.remove(i); }
                  }),
                  title: Text(const ['作品已完全干燥', '卷筒/硬板包装', '填充缓冲材料', '防水袋密封', '收件信息复核', '附带作品说明', '拍照留存', '物流单号记录'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class PrinterSetupToolPage extends StatefulWidget {
  const PrinterSetupToolPage({super.key});
  @override
  State<PrinterSetupToolPage> createState() => _PrinterSetupToolPageState();
}

class _PrinterSetupToolPageState extends State<PrinterSetupToolPage> {
  final Set<int> _done = <int>{};
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '新机首次安装',
      subtitle: '开箱与首次连线',
      icon: Icons.settings_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '新写字机到货后的安装检查。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / 8 项',
            trailing: TextButton(onPressed: () => setState(() => _done.clear()), child: const Text('重置')),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / 8,
              trailing: '${(_done.length / 8 * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 8; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) { _done.add(i); } else { _done.remove(i); }
                  }),
                  title: Text(const ['移除运输固定件', '检查限位开关', '连接电源与 USB', '确认电机方向', '设置行程与原点', '安装笔架与笔', '空跑测试路径', '保存机器配置'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class FirmwareUpdateToolPage extends StatefulWidget {
  const FirmwareUpdateToolPage({super.key});
  @override
  State<FirmwareUpdateToolPage> createState() => _FirmwareUpdateToolPageState();
}

class _FirmwareUpdateToolPageState extends State<FirmwareUpdateToolPage> {
  final Set<int> _done = <int>{};
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '固件升级检查',
      subtitle: '升级前的数据与电力准备',
      icon: Icons.system_update_alt,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '升级固件前的安全清单。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / 8 项',
            trailing: TextButton(onPressed: () => setState(() => _done.clear()), child: const Text('重置')),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / 8,
              trailing: '${(_done.length / 8 * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 8; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) { _done.add(i); } else { _done.remove(i); }
                  }),
                  title: Text(const ['备份当前设置 (\$)', '确认固件型号匹配', '确认供电稳定', '关闭串口占用程序', '记录当前版本', '升级后恢复设置', '验证笔控与限位', '重新校准 steps/mm'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class FontImportToolPage extends StatefulWidget {
  const FontImportToolPage({super.key});
  @override
  State<FontImportToolPage> createState() => _FontImportToolPageState();
}

class _FontImportToolPageState extends State<FontImportToolPage> {
  final Set<int> _done = <int>{};
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '字库导入检查',
      subtitle: '导入 gfont/tfont 后核对',
      icon: Icons.file_open_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '新字库导入后的快速核对。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / 8 项',
            trailing: TextButton(onPressed: () => setState(() => _done.clear()), child: const Text('重置')),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / 8,
              trailing: '${(_done.length / 8 * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 8; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) { _done.add(i); } else { _done.remove(i); }
                  }),
                  title: Text(const ['文件名与版本正确', '作者/描述显示正确', '字形数与预期一致', '缺字列表合理', '随机抽取字形预览', '与当前模板字号匹配', '加入收藏/备注（预留）', '原始文件已备份'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class ThemeCheckToolPage extends StatefulWidget {
  const ThemeCheckToolPage({super.key});
  @override
  State<ThemeCheckToolPage> createState() => _ThemeCheckToolPageState();
}

class _ThemeCheckToolPageState extends State<ThemeCheckToolPage> {
  final Set<int> _done = <int>{};
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '主题检查',
      subtitle: '浅色与深色模式',
      icon: Icons.contrast,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '切换系统明暗主题后的界面检查。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / 7 项',
            trailing: TextButton(onPressed: () => setState(() => _done.clear()), child: const Text('重置')),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / 7,
              trailing: '${(_done.length / 7 * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 7; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) { _done.add(i); } else { _done.remove(i); }
                  }),
                  title: Text(const ['文字对比度足够', '卡片与背景层级清晰', '状态色可区分', '图标在深浅色都可读', '表单边框可见', '弹层与 SnackBar 清晰', '图片/SVG 可读'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class A11yCheckToolPage extends StatefulWidget {
  const A11yCheckToolPage({super.key});
  @override
  State<A11yCheckToolPage> createState() => _A11yCheckToolPageState();
}

class _A11yCheckToolPageState extends State<A11yCheckToolPage> {
  final Set<int> _done = <int>{};
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '无障碍检查',
      subtitle: '可访问性快速核对',
      icon: Icons.accessibility_new,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '发布前的基础无障碍检查。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / 7 项',
            trailing: TextButton(onPressed: () => setState(() => _done.clear()), child: const Text('重置')),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / 7,
              trailing: '${(_done.length / 7 * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 7; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) { _done.add(i); } else { _done.remove(i); }
                  }),
                  title: Text(const ['触控目标 ≥ 48dp', '图标按钮有 tooltip', '表单有 label', '错误有文字说明', '颜色不是唯一信息', '支持系统字号放大', '键盘可遍历'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class DataBackupToolPage extends StatefulWidget {
  const DataBackupToolPage({super.key});
  @override
  State<DataBackupToolPage> createState() => _DataBackupToolPageState();
}

class _DataBackupToolPageState extends State<DataBackupToolPage> {
  final Set<int> _done = <int>{};
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '数据备份检查',
      subtitle: '换机与恢复前',
      icon: Icons.backup_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '换机前备份本地数据。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / 7 项',
            trailing: TextButton(onPressed: () => setState(() => _done.clear()), child: const Text('重置')),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / 7,
              trailing: '${(_done.length / 7 * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 7; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) { _done.add(i); } else { _done.remove(i); }
                  }),
                  title: Text(const ['备份原始字库文件', '导出项目文本', '记录机器配置', '保存模板与偏好', '备份历史记录（预留）', '确认恢复流程', '新设备验证字库与机器'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class QualityGateToolPage extends StatefulWidget {
  const QualityGateToolPage({super.key});
  @override
  State<QualityGateToolPage> createState() => _QualityGateToolPageState();
}

class _QualityGateToolPageState extends State<QualityGateToolPage> {
  final Set<int> _done = <int>{};
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '交付质量门禁',
      subtitle: '作品交付前最终检查',
      icon: Icons.verified_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '作品交付给客户或朋友的最终质量门禁。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / 7 项',
            trailing: TextButton(onPressed: () => setState(() => _done.clear()), child: const Text('重置')),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / 7,
              trailing: '${(_done.length / 7 * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 7; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) { _done.add(i); } else { _done.remove(i); }
                  }),
                  title: Text(const ['文字内容无错别字', '落款与日期正确', '墨迹均匀无断墨', '无重影与拖线', '纸面无污渍折痕', '版面无溢出', '包装与说明齐全'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class GoldLeafToolPage extends StatefulWidget {
  const GoldLeafToolPage({super.key});
  @override
  State<GoldLeafToolPage> createState() => _GoldLeafToolPageState();
}

class _GoldLeafToolPageState extends State<GoldLeafToolPage> {
  final Set<int> _done = <int>{};
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '金箔施工检查',
      subtitle: '贴金/描金前后',
      icon: Icons.auto_awesome,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '描金作品的施工与保存检查。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / 7 项',
            trailing: TextButton(onPressed: () => setState(() => _done.clear()), child: const Text('重置')),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / 7,
              trailing: '${(_done.length / 7 * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 7; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) { _done.add(i); } else { _done.remove(i); }
                  }),
                  title: Text(const ['表面清洁无油', '底胶已干至合适粘度', '金箔无破损', '工具清洁干燥', '通风且远离明火', '作品干燥后密封', '避免直接触摸金面'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class EventLiveToolPage extends StatefulWidget {
  const EventLiveToolPage({super.key});
  @override
  State<EventLiveToolPage> createState() => _EventLiveToolPageState();
}

class _EventLiveToolPageState extends State<EventLiveToolPage> {
  final Set<int> _done = <int>{};
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '现场书写检查',
      subtitle: '活动或展览现场',
      icon: Icons.event_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '现场演示/活动书写的准备清单。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / 8 项',
            trailing: TextButton(onPressed: () => setState(() => _done.clear()), child: const Text('重置')),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / 8,
              trailing: '${(_done.length / 8 * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 8; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) { _done.add(i); } else { _done.remove(i); }
                  }),
                  title: Text(const ['备用笔与纸充足', '备用电源/充电宝', '机器搬运后重新校准', '打印机配置确认', '现场作品展示区', '观众动线安全', '现场负责人联系方式', '收尾打包计划'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class ReadingToolPage extends StatefulWidget {
  const ReadingToolPage({super.key});
  @override
  State<ReadingToolPage> createState() => _ReadingToolPageState();
}

class _ReadingToolPageState extends State<ReadingToolPage> {
  final Set<int> _done = <int>{};
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '书写前品读',
      subtitle: '文本校对与断句',
      icon: Icons.menu_book_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '正式书写前对文本进行品读与校对。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / 7 项',
            trailing: TextButton(onPressed: () => setState(() => _done.clear()), child: const Text('重置')),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / 7,
              trailing: '${(_done.length / 7 * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 7; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) { _done.add(i); } else { _done.remove(i); }
                  }),
                  title: Text(const ['确认版本与出处', '核对生僻字', '确认标点与断句', '选择合适字体', '测试重点字间距', '确认落款格式', '最后通读一遍'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class SafeCleanToolPage extends StatefulWidget {
  const SafeCleanToolPage({super.key});
  @override
  State<SafeCleanToolPage> createState() => _SafeCleanToolPageState();
}

class _SafeCleanToolPageState extends State<SafeCleanToolPage> {
  final Set<int> _done = <int>{};
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '清洁与保养',
      subtitle: '导轨、笔尖与纸屑',
      icon: Icons.cleaning_services_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '日常清洁保养清单。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / 7 项',
            trailing: TextButton(onPressed: () => setState(() => _done.clear()), child: const Text('重置')),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / 7,
              trailing: '${(_done.length / 7 * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 7; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) { _done.add(i); } else { _done.remove(i); }
                  }),
                  title: Text(const ['关机后再清洁', '软毛刷清理导轨', '擦拭笔尖残墨', '清理纸屑与粉尘', '检查皮带与滑轮', '确认螺丝紧固', '记录保养日期'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

List<TsigToolEntry> buildGeneratedTools2() {
  return [
    TsigToolEntry(
      id: 'gen2-total-char-width',
      title: '总字宽估算',
      subtitle: '字符数 × 平均宽度',
      category: '计算工具',
      icon: Icons.swap_horiz,
      tone: TsigTone.primary,
      keywords: const ['总字宽估算', '字符数 × 平均宽度'],
      builder: (_) => const TotalCharWidthToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-total-char-height',
      title: '总高度估算',
      subtitle: '行数 × 行高',
      category: '计算工具',
      icon: Icons.height,
      tone: TsigTone.secondary,
      keywords: const ['总高度估算', '行数 × 行高'],
      builder: (_) => const TotalCharHeightToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-area-ratio',
      title: '内容面积占比',
      subtitle: '内容面积 ÷ 页面面积',
      category: '计算工具',
      icon: Icons.aspect_ratio,
      tone: TsigTone.tertiary,
      keywords: const ['内容面积占比', '内容面积 ÷ 页面面积'],
      builder: (_) => const AreaRatioToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-gold-price',
      title: '金箔用量估算',
      subtitle: '按面积估算金箔张数',
      category: '计算工具',
      icon: Icons.auto_awesome,
      tone: TsigTone.primary,
      keywords: const ['金箔用量估算', '按面积估算金箔张数'],
      builder: (_) => const GoldPriceToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-glue-area',
      title: '装裱用胶面积',
      subtitle: '按留边计算背纸与胶面积',
      category: '计算工具',
      icon: Icons.format_paint_outlined,
      tone: TsigTone.secondary,
      keywords: const ['装裱用胶面积', '按留边计算背纸与胶面积'],
      builder: (_) => const GlueAreaToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-frame-count',
      title: '装框数量',
      subtitle: '按作品数与每框数量估算框数',
      category: '计算工具',
      icon: Icons.inventory_2_outlined,
      tone: TsigTone.tertiary,
      keywords: const ['装框数量', '按作品数与每框数量估算框数'],
      builder: (_) => const FrameCountToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-card-stack',
      title: '卡片堆叠高度',
      subtitle: '每张厚度 × 张数',
      category: '计算工具',
      icon: Icons.layers_outlined,
      tone: TsigTone.primary,
      keywords: const ['卡片堆叠高度', '每张厚度 × 张数'],
      builder: (_) => const CardStackToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-ribbon-length',
      title: '丝带长度估算',
      subtitle: '按框周长与系数',
      category: '计算工具',
      icon: Icons.redeem_outlined,
      tone: TsigTone.secondary,
      keywords: const ['丝带长度估算', '按框周长与系数'],
      builder: (_) => const RibbonLengthToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-ink-amount',
      title: '墨水消耗估算',
      subtitle: '按笔画长度估算墨量',
      category: '计算工具',
      icon: Icons.water_drop_outlined,
      tone: TsigTone.tertiary,
      keywords: const ['墨水消耗估算', '按笔画长度估算墨量'],
      builder: (_) => const InkAmountToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-paper-cost',
      title: '纸张成本',
      subtitle: '张数 × 单价',
      category: '计算工具',
      icon: Icons.payments_outlined,
      tone: TsigTone.primary,
      keywords: const ['纸张成本', '张数 × 单价'],
      builder: (_) => const PaperCostToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-pen-life',
      title: '笔芯寿命估算',
      subtitle: '按绘制长度估算更换次数',
      category: '计算工具',
      icon: Icons.edit_outlined,
      tone: TsigTone.secondary,
      keywords: const ['笔芯寿命估算', '按绘制长度估算更换次数'],
      builder: (_) => const PenLifeToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-job-queue',
      title: '队列总时长',
      subtitle: '多个作业的时间相加',
      category: '计算工具',
      icon: Icons.queue_music,
      tone: TsigTone.tertiary,
      keywords: const ['队列总时长', '多个作业的时间相加'],
      builder: (_) => const JobQueueToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-labour-cost',
      title: '人工耗时成本',
      subtitle: '按耗时与小时费率',
      category: '计算工具',
      icon: Icons.payments_outlined,
      tone: TsigTone.primary,
      keywords: const ['人工耗时成本', '按耗时与小时费率'],
      builder: (_) => const LabourCostToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-light-exposure',
      title: '光照距离估算',
      subtitle: '画幅与光源距离的关系',
      category: '计算工具',
      icon: Icons.light_mode_outlined,
      tone: TsigTone.secondary,
      keywords: const ['光照距离估算', '画幅与光源距离的关系'],
      builder: (_) => const LightExposureToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-ppm-at-feed',
      title: '每分钟笔画数',
      subtitle: '进给与笔画长度估算',
      category: '计算工具',
      icon: Icons.speed,
      tone: TsigTone.tertiary,
      keywords: const ['每分钟笔画数', '进给与笔画长度估算'],
      builder: (_) => const PpmAtFeedToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-step-angle',
      title: '转角步数',
      subtitle: '角度除以步距角',
      category: '计算工具',
      icon: Icons.rotate_right,
      tone: TsigTone.primary,
      keywords: const ['转角步数', '角度除以步距角'],
      builder: (_) => const StepAngleToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-lead-screw',
      title: '丝杆导程换算',
      subtitle: '转数 × 导程 = 距离',
      category: '计算工具',
      icon: Icons.straighten,
      tone: TsigTone.secondary,
      keywords: const ['丝杆导程换算', '转数 × 导程 = 距离'],
      builder: (_) => const LeadScrewToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-belt-mm',
      title: '同步带节距',
      subtitle: '带轮齿数 × 节距',
      category: '计算工具',
      icon: Icons.settings_input_component,
      tone: TsigTone.tertiary,
      keywords: const ['同步带节距', '带轮齿数 × 节距'],
      builder: (_) => const BeltMmToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-voltage-drop',
      title: '线缆压降估算',
      subtitle: '电流 × 长度 × 电阻率',
      category: '计算工具',
      icon: Icons.electric_bolt_outlined,
      tone: TsigTone.primary,
      keywords: const ['线缆压降估算', '电流 × 长度 × 电阻率'],
      builder: (_) => const VoltageDropToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-power-need',
      title: '电源功率估算',
      subtitle: '电压 × 电流',
      category: '计算工具',
      icon: Icons.power_outlined,
      tone: TsigTone.secondary,
      keywords: const ['电源功率估算', '电压 × 电流'],
      builder: (_) => const PowerNeedToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-battery-hours',
      title: '电池续航',
      subtitle: '电池容量 ÷ 功耗',
      category: '计算工具',
      icon: Icons.battery_charging_full,
      tone: TsigTone.tertiary,
      keywords: const ['电池续航', '电池容量 ÷ 功耗'],
      builder: (_) => const BatteryHoursToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-usb-length',
      title: 'USB 线长建议',
      subtitle: '按速率与负载估算',
      category: '计算工具',
      icon: Icons.usb,
      tone: TsigTone.primary,
      keywords: const ['USB 线长建议', '按速率与负载估算'],
      builder: (_) => const UsbLengthToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-temp-rise',
      title: '连续作业温升估算',
      subtitle: '按时间估算电机温升',
      category: '计算工具',
      icon: Icons.thermostat,
      tone: TsigTone.tertiary,
      keywords: const ['连续作业温升估算', '按时间估算电机温升'],
      builder: (_) => const TempRiseToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-paper-moisture',
      title: '纸张含水估算',
      subtitle: '纸张暴露时间与湿度',
      category: '计算工具',
      icon: Icons.water_drop_outlined,
      tone: TsigTone.secondary,
      keywords: const ['纸张含水估算', '纸张暴露时间与湿度'],
      builder: (_) => const PaperMoistureToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-solve-rate',
      title: '完成率估算',
      subtitle: '已完成 ÷ 总数',
      category: '计算工具',
      icon: Icons.trending_up,
      tone: TsigTone.tertiary,
      keywords: const ['完成率估算', '已完成 ÷ 总数'],
      builder: (_) => const SolveRateToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-throughput',
      title: '吞吐率估算',
      subtitle: '总行数 ÷ 总耗时',
      category: '计算工具',
      icon: Icons.speed,
      tone: TsigTone.primary,
      keywords: const ['吞吐率估算', '总行数 ÷ 总耗时'],
      builder: (_) => const ThroughputToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-loss-rate',
      title: '重发率估算',
      subtitle: '重发次数 ÷ 发送行数',
      category: '计算工具',
      icon: Icons.replay,
      tone: TsigTone.secondary,
      keywords: const ['重发率估算', '重发次数 ÷ 发送行数'],
      builder: (_) => const LossRateToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-memory-font',
      title: '字库内存估算',
      subtitle: '字形数 × 每字平均点数',
      category: '计算工具',
      icon: Icons.memory,
      tone: TsigTone.tertiary,
      keywords: const ['字库内存估算', '字形数 × 每字平均点数'],
      builder: (_) => const MemoryFontToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-load-time',
      title: '字库加载时间',
      subtitle: '字节数 ÷ 读取速度',
      category: '计算工具',
      icon: Icons.hourglass_bottom,
      tone: TsigTone.primary,
      keywords: const ['字库加载时间', '字节数 ÷ 读取速度'],
      builder: (_) => const LoadTimeToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-jitter-flow',
      title: '抖动强度评估',
      subtitle: '抖动与字号的比值',
      category: '计算工具',
      icon: Icons.gesture,
      tone: TsigTone.secondary,
      keywords: const ['抖动强度评估', '抖动与字号的比值'],
      builder: (_) => const JitterFlowToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-line-speed',
      title: '每行耗时',
      subtitle: '行宽 ÷ 进给',
      category: '计算工具',
      icon: Icons.timer_outlined,
      tone: TsigTone.tertiary,
      keywords: const ['每行耗时', '行宽 ÷ 进给'],
      builder: (_) => const LineSpeedToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-page-speed',
      title: '整页耗时估算',
      subtitle: '每行耗时 × 行数',
      category: '计算工具',
      icon: Icons.schedule,
      tone: TsigTone.primary,
      keywords: const ['整页耗时估算', '每行耗时 × 行数'],
      builder: (_) => const PageSpeedToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-page-cost',
      title: '每页耗材成本',
      subtitle: '纸张 + 墨 + 电',
      category: '计算工具',
      icon: Icons.receipt_outlined,
      tone: TsigTone.secondary,
      keywords: const ['每页耗材成本', '纸张 + 墨 + 电'],
      builder: (_) => const PageCostToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-batch-cost',
      title: '批量成本',
      subtitle: '单页成本 × 份数',
      category: '计算工具',
      icon: Icons.storefront_outlined,
      tone: TsigTone.tertiary,
      keywords: const ['批量成本', '单页成本 × 份数'],
      builder: (_) => const BatchCostToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-font-coverage',
      title: '字体覆盖率',
      subtitle: '已覆盖 ÷ 总字符',
      category: '计算工具',
      icon: Icons.fact_check_outlined,
      tone: TsigTone.primary,
      keywords: const ['字体覆盖率', '已覆盖 ÷ 总字符'],
      builder: (_) => const FontCoverageToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-font-mix',
      title: '混排字库数',
      subtitle: '按覆盖率估算需几个字库',
      category: '计算工具',
      icon: Icons.font_download_outlined,
      tone: TsigTone.secondary,
      keywords: const ['混排字库数', '按覆盖率估算需几个字库'],
      builder: (_) => const FontMixToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-latin-width',
      title: '西文宽度估算',
      subtitle: '字符数 × 0.55 字宽',
      category: '计算工具',
      icon: Icons.text_fields,
      tone: TsigTone.tertiary,
      keywords: const ['西文宽度估算', '字符数 × 0.55 字宽'],
      builder: (_) => const LatinWidthToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-mixed-width',
      title: '中英混排宽度',
      subtitle: '汉字 + 空格 + 西文',
      category: '计算工具',
      icon: Icons.translate,
      tone: TsigTone.primary,
      keywords: const ['中英混排宽度', '汉字 + 空格 + 西文'],
      builder: (_) => const MixedWidthToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-quote-pages',
      title: '作品页数估算',
      subtitle: '按模板与文本量',
      category: '计算工具',
      icon: Icons.menu_book_outlined,
      tone: TsigTone.secondary,
      keywords: const ['作品页数估算', '按模板与文本量'],
      builder: (_) => const QuotePagesToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-ink-blend',
      title: '墨色混合估算',
      subtitle: '两种墨色比例',
      category: '计算工具',
      icon: Icons.palette_outlined,
      tone: TsigTone.tertiary,
      keywords: const ['墨色混合估算', '两种墨色比例'],
      builder: (_) => const InkBlendToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-gold-weight',
      title: '金箔重量估算',
      subtitle: '面积 × 面密度',
      category: '计算工具',
      icon: Icons.scale_outlined,
      tone: TsigTone.primary,
      keywords: const ['金箔重量估算', '面积 × 面密度'],
      builder: (_) => const GoldWeightToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-sun-glare',
      title: '光照角度估算',
      subtitle: '入射角与反射',
      category: '计算工具',
      icon: Icons.wb_sunny_outlined,
      tone: TsigTone.secondary,
      keywords: const ['光照角度估算', '入射角与反射'],
      builder: (_) => const SunGlareToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-orbit-time',
      title: '机械运动时间',
      subtitle: '角度 ÷ 角速度',
      category: '计算工具',
      icon: Icons.rotate_right,
      tone: TsigTone.tertiary,
      keywords: const ['机械运动时间', '角度 ÷ 角速度'],
      builder: (_) => const OrbitTimeToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-vibration-freq',
      title: '振动频率估算',
      subtitle: '转速换算频率',
      category: '计算工具',
      icon: Icons.vibration,
      tone: TsigTone.primary,
      keywords: const ['振动频率估算', '转速换算频率'],
      builder: (_) => const VibrationFreqToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-cable-capacity',
      title: '线束长度规划',
      subtitle: '各轴行程与线束余量',
      category: '计算工具',
      icon: Icons.cable_outlined,
      tone: TsigTone.secondary,
      keywords: const ['线束长度规划', '各轴行程与线束余量'],
      builder: (_) => const CableCapacityToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-maintenance',
      title: '维护周期估算',
      subtitle: '按日均使用量',
      category: '计算工具',
      icon: Icons.build_outlined,
      tone: TsigTone.tertiary,
      keywords: const ['维护周期估算', '按日均使用量'],
      builder: (_) => const MaintenanceToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-storage-days',
      title: '日志存储时长',
      subtitle: '日志日增量与容量',
      category: '计算工具',
      icon: Icons.storage_outlined,
      tone: TsigTone.primary,
      keywords: const ['日志存储时长', '日志日增量与容量'],
      builder: (_) => const StorageDaysToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-chunk-count',
      title: '分块数量',
      subtitle: '总字节 ÷ 块大小',
      category: '计算工具',
      icon: Icons.view_module_outlined,
      tone: TsigTone.secondary,
      keywords: const ['分块数量', '总字节 ÷ 块大小'],
      builder: (_) => const ChunkCountToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-checksum-rate',
      title: '校验开销',
      subtitle: 'CRC 计算时间估算',
      category: '计算工具',
      icon: Icons.fingerprint,
      tone: TsigTone.tertiary,
      keywords: const ['校验开销', 'CRC 计算时间估算'],
      builder: (_) => const ChecksumRateToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-frame-rate',
      title: '帧速率估算',
      subtitle: '帧数 ÷ 时间',
      category: '计算工具',
      icon: Icons.speed,
      tone: TsigTone.primary,
      keywords: const ['帧速率估算', '帧数 ÷ 时间'],
      builder: (_) => const FrameRateToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-retry-time',
      title: '重传时间估算',
      subtitle: '重发次数 × 超时',
      category: '计算工具',
      icon: Icons.replay,
      tone: TsigTone.secondary,
      keywords: const ['重传时间估算', '重发次数 × 超时'],
      builder: (_) => const RetryTimeToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-thermal-drift',
      title: '热膨胀误差',
      subtitle: '长度 × 温升 × 膨胀系数',
      category: '计算工具',
      icon: Icons.thermostat,
      tone: TsigTone.tertiary,
      keywords: const ['热膨胀误差', '长度 × 温升 × 膨胀系数'],
      builder: (_) => const ThermalDriftToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-calib-error',
      title: '校准误差估算',
      subtitle: '误差 ÷ 测量长度',
      category: '计算工具',
      icon: Icons.tune,
      tone: TsigTone.primary,
      keywords: const ['校准误差估算', '误差 ÷ 测量长度'],
      builder: (_) => const CalibErrorToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-motor-ref',
      title: '常见步进电机参考',
      subtitle: '步距角、电流与用途',
      category: '参考速查',
      icon: Icons.settings_input_component,
      tone: TsigTone.primary,
      keywords: const ['常见步进电机参考', '步距角、电流与用途'],
      builder: (_) => const MotorRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-servo-ref',
      title: '常见舵机参考',
      subtitle: '9g / MG996R 等',
      category: '参考速查',
      icon: Icons.settings_input_component,
      tone: TsigTone.secondary,
      keywords: const ['常见舵机参考', '9g / MG996R 等'],
      builder: (_) => const ServoRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-driver-ref',
      title: '步进驱动参考',
      subtitle: 'A4988 / DRV8825 / TMC',
      category: '参考速查',
      icon: Icons.memory,
      tone: TsigTone.tertiary,
      keywords: const ['步进驱动参考', 'A4988 / DRV8825 / TMC'],
      builder: (_) => const DriverRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-firmware-setting-ref',
      title: 'GRBL 常用设置',
      subtitle: '\$ 参数速查',
      category: '参考速查',
      icon: Icons.tune,
      tone: TsigTone.primary,
      keywords: const ['GRBL 常用设置', '\$ 参数速查'],
      builder: (_) => const FirmwareSettingRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-err-code-ref',
      title: 'GRBL 错误码',
      subtitle: 'error:N 常见错误',
      category: '参考速查',
      icon: Icons.error_outline,
      tone: TsigTone.danger,
      keywords: const ['GRBL 错误码', 'error:N 常见错误'],
      builder: (_) => const ErrCodeRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-alarm-ref',
      title: 'GRBL Alarm 码',
      subtitle: 'ALARM:N 常见原因',
      category: '参考速查',
      icon: Icons.warning_amber_rounded,
      tone: TsigTone.warning,
      keywords: const ['GRBL Alarm 码', 'ALARM:N 常见原因'],
      builder: (_) => const AlarmRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-paper-edge-ref',
      title: '纸张边缘处理',
      subtitle: '留白、裁切与装订',
      category: '参考速查',
      icon: Icons.content_cut,
      tone: TsigTone.secondary,
      keywords: const ['纸张边缘处理', '留白、裁切与装订'],
      builder: (_) => const PaperEdgeRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-tool-ref',
      title: '工具箱分类',
      subtitle: '按用途快速查找',
      category: '参考速查',
      icon: Icons.handyman_outlined,
      tone: TsigTone.primary,
      keywords: const ['工具箱分类', '按用途快速查找'],
      builder: (_) => const ToolRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-font-cmd-ref',
      title: '字形命令参考',
      subtitle: 'gfont 命令字节',
      category: '参考速查',
      icon: Icons.code,
      tone: TsigTone.tertiary,
      keywords: const ['字形命令参考', 'gfont 命令字节'],
      builder: (_) => const FontCmdRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-gesture-ref',
      title: '边缘手势参考',
      subtitle: '移动端手势',
      category: '参考速查',
      icon: Icons.touch_app_outlined,
      tone: TsigTone.primary,
      keywords: const ['边缘手势参考', '移动端手势'],
      builder: (_) => const GestureRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-shortcut-ref',
      title: '平台快捷键差异',
      subtitle: 'Windows / macOS / Linux',
      category: '参考速查',
      icon: Icons.keyboard_outlined,
      tone: TsigTone.secondary,
      keywords: const ['平台快捷键差异', 'Windows / macOS / Linux'],
      builder: (_) => const ShortcutRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-shipping',
      title: '寄送检查',
      subtitle: '作品打包与物流清单',
      category: '清单工具',
      icon: Icons.local_shipping_outlined,
      tone: TsigTone.primary,
      keywords: const ['寄送检查', '作品打包与物流清单'],
      builder: (_) => const ShippingToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-printer-setup',
      title: '新机首次安装',
      subtitle: '开箱与首次连线',
      category: '清单工具',
      icon: Icons.settings_outlined,
      tone: TsigTone.secondary,
      keywords: const ['新机首次安装', '开箱与首次连线'],
      builder: (_) => const PrinterSetupToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-firmware-update',
      title: '固件升级检查',
      subtitle: '升级前的数据与电力准备',
      category: '清单工具',
      icon: Icons.system_update_alt,
      tone: TsigTone.tertiary,
      keywords: const ['固件升级检查', '升级前的数据与电力准备'],
      builder: (_) => const FirmwareUpdateToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-font-import',
      title: '字库导入检查',
      subtitle: '导入 gfont/tfont 后核对',
      category: '清单工具',
      icon: Icons.file_open_outlined,
      tone: TsigTone.primary,
      keywords: const ['字库导入检查', '导入 gfont/tfont 后核对'],
      builder: (_) => const FontImportToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-theme-check',
      title: '主题检查',
      subtitle: '浅色与深色模式',
      category: '清单工具',
      icon: Icons.contrast,
      tone: TsigTone.secondary,
      keywords: const ['主题检查', '浅色与深色模式'],
      builder: (_) => const ThemeCheckToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-a11y-check',
      title: '无障碍检查',
      subtitle: '可访问性快速核对',
      category: '清单工具',
      icon: Icons.accessibility_new,
      tone: TsigTone.tertiary,
      keywords: const ['无障碍检查', '可访问性快速核对'],
      builder: (_) => const A11yCheckToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-data-backup',
      title: '数据备份检查',
      subtitle: '换机与恢复前',
      category: '清单工具',
      icon: Icons.backup_outlined,
      tone: TsigTone.primary,
      keywords: const ['数据备份检查', '换机与恢复前'],
      builder: (_) => const DataBackupToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-quality-gate',
      title: '交付质量门禁',
      subtitle: '作品交付前最终检查',
      category: '清单工具',
      icon: Icons.verified_outlined,
      tone: TsigTone.secondary,
      keywords: const ['交付质量门禁', '作品交付前最终检查'],
      builder: (_) => const QualityGateToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-gold-leaf',
      title: '金箔施工检查',
      subtitle: '贴金/描金前后',
      category: '清单工具',
      icon: Icons.auto_awesome,
      tone: TsigTone.tertiary,
      keywords: const ['金箔施工检查', '贴金/描金前后'],
      builder: (_) => const GoldLeafToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-event-live',
      title: '现场书写检查',
      subtitle: '活动或展览现场',
      category: '清单工具',
      icon: Icons.event_outlined,
      tone: TsigTone.primary,
      keywords: const ['现场书写检查', '活动或展览现场'],
      builder: (_) => const EventLiveToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-reading',
      title: '书写前品读',
      subtitle: '文本校对与断句',
      category: '清单工具',
      icon: Icons.menu_book_outlined,
      tone: TsigTone.secondary,
      keywords: const ['书写前品读', '文本校对与断句'],
      builder: (_) => const ReadingToolPage(),
    ),
    TsigToolEntry(
      id: 'gen2-safe-clean',
      title: '清洁与保养',
      subtitle: '导轨、笔尖与纸屑',
      category: '清单工具',
      icon: Icons.cleaning_services_outlined,
      tone: TsigTone.tertiary,
      keywords: const ['清洁与保养', '导轨、笔尖与纸屑'],
      builder: (_) => const SafeCleanToolPage(),
    ),
  ];
}

/// AUTO-GENERATED MD3E tools batch 4.
library;

import 'dart:math' show sin, cos, sqrt, pi;

import 'package:material_ui/material_ui.dart';

import '../../../view/foundation/tsig_surface.dart';
import '../../../view/inputs/tsig_inputs.dart';
import '../../../view/tokens/tsig_tokens.dart';
import '../../../view/tokens/tsig_tones.dart';
import '../tool_registry.dart';

double min_fn(double a, double b) => a < b ? a : b;
double max_fn(double a, double b) => a > b ? a : b;
double sin_fn(double x) => sin(x);
double cos_fn(double x) => cos(x);
double sqrt_fn(double x) => sqrt(x);

class RectPerimeterToolPage extends StatefulWidget {
  const RectPerimeterToolPage({super.key});
  @override
  State<RectPerimeterToolPage> createState() => _RectPerimeterToolPageState();
}

class _RectPerimeterToolPageState extends State<RectPerimeterToolPage> {
  double v0 = 210;
  double v1 = 297;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '矩形周长估算',
      subtitle: '宽高相加 × 2',
      icon: Icons.crop_free,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算矩形框、边框或画框的周长与对角线。'),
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
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '周长',
                value: ((v0 + v1) * 2).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '对角线',
                value: (sqrt_fn(v0 * v0 + v1 * v1)).toStringAsFixed(1),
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

class RectDiagonalToolPage extends StatefulWidget {
  const RectDiagonalToolPage({super.key});
  @override
  State<RectDiagonalToolPage> createState() => _RectDiagonalToolPageState();
}

class _RectDiagonalToolPageState extends State<RectDiagonalToolPage> {
  double v0 = 210;
  double v1 = 297;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '对角线长度',
      subtitle: '宽高勾股',
      icon: Icons.open_in_full,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '计算作品或屏幕的对角线尺寸。'),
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
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '对角线',
                value: (sqrt_fn(v0 * v0 + v1 * v1)).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '对角线(英寸)',
                value: (sqrt_fn(v0 * v0 + v1 * v1) / 25.4).toStringAsFixed(2),
                unit: 'in',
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

class CircleCircumferenceToolPage extends StatefulWidget {
  const CircleCircumferenceToolPage({super.key});
  @override
  State<CircleCircumferenceToolPage> createState() => _CircleCircumferenceToolPageState();
}

class _CircleCircumferenceToolPageState extends State<CircleCircumferenceToolPage> {
  double v0 = 80;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '圆周长',
      subtitle: '半径与直径',
      icon: Icons.circle_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算圆形作品、印章或杯垫的周长。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '直径',
                  value: v0.clamp(0.1, 10000).toDouble(),
                  min: 0.1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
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
                label: '周长',
                value: (v0 * 3.14159265).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '半径',
                value: (v0 / 2).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.circle_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CircleAreaToolPage extends StatefulWidget {
  const CircleAreaToolPage({super.key});
  @override
  State<CircleAreaToolPage> createState() => _CircleAreaToolPageState();
}

class _CircleAreaToolPageState extends State<CircleAreaToolPage> {
  double v0 = 40;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '圆面积',
      subtitle: '半径平方 × π',
      icon: Icons.radio_button_unchecked,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算圆形作品的面积。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '半径',
                  value: v0.clamp(0.1, 10000).toDouble(),
                  min: 0.1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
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
                label: '面积',
                value: (v0 * v0 * 3.14159265 / 100).toStringAsFixed(2),
                unit: 'cm²',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '直径',
                value: (v0 * 2).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.circle_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class EllipsePerimeterToolPage extends StatefulWidget {
  const EllipsePerimeterToolPage({super.key});
  @override
  State<EllipsePerimeterToolPage> createState() => _EllipsePerimeterToolPageState();
}

class _EllipsePerimeterToolPageState extends State<EllipsePerimeterToolPage> {
  double v0 = 80;
  double v1 = 50;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '椭圆周长近似',
      subtitle: '近似 Ramanujan',
      icon: Icons.egg_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '用近似公式估算椭圆周长。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '长半轴',
                  value: v0.clamp(0.1, 10000).toDouble(),
                  min: 0.1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '短半轴',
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
                label: '近似周长',
                value: (3.14159265 * (3 * (v0 + v1) - sqrt_fn((3 * v0 + v1) * (v0 + 3 * v1)))).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '面积',
                value: (v0 * v1 * 3.14159265 / 100).toStringAsFixed(2),
                unit: 'cm²',
                icon: Icons.crop_square,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TriangleAreaToolPage extends StatefulWidget {
  const TriangleAreaToolPage({super.key});
  @override
  State<TriangleAreaToolPage> createState() => _TriangleAreaToolPageState();
}

class _TriangleAreaToolPageState extends State<TriangleAreaToolPage> {
  double v0 = 100;
  double v1 = 80;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '三角形面积',
      subtitle: '底 × 高 ÷ 2',
      icon: Icons.change_history,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算三角形版面或装饰区域的面积。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '底',
                  value: v0.clamp(0.1, 10000).toDouble(),
                  min: 0.1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '高',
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
                label: '面积',
                value: (v0 * v1 / 2 / 100).toStringAsFixed(2),
                unit: 'cm²',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '斜边(等腰近似)',
                value: (sqrt_fn(v0 * v0 + v1 * v1 * 4) / 2).toStringAsFixed(1),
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

class PolarToXyToolPage extends StatefulWidget {
  const PolarToXyToolPage({super.key});
  @override
  State<PolarToXyToolPage> createState() => _PolarToXyToolPageState();
}

class _PolarToXyToolPageState extends State<PolarToXyToolPage> {
  double v0 = 100;
  double v1 = 30;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '极坐标转直角',
      subtitle: '半径与角度换算',
      icon: Icons.explore_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '把极坐标（半径+角度）转换为直角坐标，辅助扇形排版。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '半径',
                  value: v0.clamp(0, 10000).toDouble(),
                  min: 0,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '角度',
                  value: v1.clamp(0, 360).toDouble(),
                  min: 0,
                  max: 360,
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
                label: 'X',
                value: (v0 * cos_fn(v1 * 3.14159265 / 180)).toStringAsFixed(2),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: 'Y',
                value: (v0 * sin_fn(v1 * 3.14159265 / 180)).toStringAsFixed(2),
                unit: 'mm',
                icon: Icons.explore_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ArcLayoutToolPage extends StatefulWidget {
  const ArcLayoutToolPage({super.key});
  @override
  State<ArcLayoutToolPage> createState() => _ArcLayoutToolPageState();
}

class _ArcLayoutToolPageState extends State<ArcLayoutToolPage> {
  double v0 = 100;
  double v1 = 90;
  double v2 = 10;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '圆弧排布',
      subtitle: '按圆弧均分字符',
      icon: Icons.gesture,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算沿圆弧均匀排布 N 个字符时的步进角度与弧距。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '半径',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '总角度',
                  value: v1.clamp(1, 360).toDouble(),
                  min: 1,
                  max: 360,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} °',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '字符数',
                  value: v2.clamp(1, 1000).toDouble(),
                  min: 1,
                  max: 1000,
                  divisions: 200,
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
                label: '每字角度',
                value: (v1 / v2).toStringAsFixed(3),
                unit: '°',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '每字弧长',
                value: (v0 * (v1 / v2) * 3.14159265 / 180).toStringAsFixed(2),
                unit: 'mm',
                icon: Icons.straighten,
                tone: TsigTone.tertiary,
              ),
              TsigStatCard(
                label: '总弧长',
                value: (v0 * v1 * 3.14159265 / 180).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.timeline,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PaperSheetsToolPage extends StatefulWidget {
  const PaperSheetsToolPage({super.key});
  @override
  State<PaperSheetsToolPage> createState() => _PaperSheetsToolPageState();
}

class _PaperSheetsToolPageState extends State<PaperSheetsToolPage> {
  double v0 = 787;
  double v1 = 1092;
  double v2 = 210;
  double v3 = 297;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '裁切张数',
      subtitle: '大纸能裁多少张小纸',
      icon: Icons.content_cut,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按大纸与成品尺寸估算可裁出的数量（无刀口损耗）。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '大纸宽',
                  value: v0.clamp(10, 5000).toDouble(),
                  min: 10,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '大纸高',
                  value: v1.clamp(10, 5000).toDouble(),
                  min: 10,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '成品宽',
                  value: v2.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '成品高',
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
                label: '横向×纵向',
                value: ((v0 / v2).floor() * (v1 / v3).floor()).toStringAsFixed(0),
                unit: '张',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '旋转后',
                value: ((v0 / v3).floor() * (v1 / v2).floor()).toStringAsFixed(0),
                unit: '张',
                icon: Icons.rotate_90_degrees_cw,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '最佳张数',
                value: (max_fn(((v0 / v2).floor() * (v1 / v3).floor()).toDouble(), ((v0 / v3).floor() * (v1 / v2).floor()).toDouble())).toStringAsFixed(0),
                unit: '张',
                icon: Icons.content_cut,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PaperWasteToolPage extends StatefulWidget {
  const PaperWasteToolPage({super.key});
  @override
  State<PaperWasteToolPage> createState() => _PaperWasteToolPageState();
}

class _PaperWasteToolPageState extends State<PaperWasteToolPage> {
  double v0 = 787;
  double v1 = 1092;
  double v2 = 210;
  double v3 = 297;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '纸张利用率',
      subtitle: '成品面积 ÷ 原纸面积',
      icon: Icons.pie_chart_outline,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算裁切后的剩料比例。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '大纸宽',
                  value: v0.clamp(10, 5000).toDouble(),
                  min: 10,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '大纸高',
                  value: v1.clamp(10, 5000).toDouble(),
                  min: 10,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '已用宽',
                  value: v2.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '已用高',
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
                label: '利用率',
                value: (v2 * v3 / (v0 * v1) * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '剩余面积',
                value: ((v0 * v1 - v2 * v3) / 10000).toStringAsFixed(1),
                unit: 'dm²',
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

class MasterCopiesToolPage extends StatefulWidget {
  const MasterCopiesToolPage({super.key});
  @override
  State<MasterCopiesToolPage> createState() => _MasterCopiesToolPageState();
}

class _MasterCopiesToolPageState extends State<MasterCopiesToolPage> {
  double v0 = 500;
  double v1 = 9;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '母版份数',
      subtitle: '总份数 ÷ 每版份数',
      icon: Icons.copy_all_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按总份数和每版拼版数量估算制版数。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '总份数',
                  value: v0.clamp(1, 1000000).toDouble(),
                  min: 1,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 份',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每版份数',
                  value: v1.clamp(1, 1000).toDouble(),
                  min: 1,
                  max: 1000,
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
                label: '版数',
                value: ((v0 / v1).ceil()).toStringAsFixed(0),
                unit: '版',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '余量',
                value: ((v0 / v1).ceil() * v1 - v0).toStringAsFixed(0),
                unit: '份',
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

class PerHourToolPage extends StatefulWidget {
  const PerHourToolPage({super.key});
  @override
  State<PerHourToolPage> createState() => _PerHourToolPageState();
}

class _PerHourToolPageState extends State<PerHourToolPage> {
  double v0 = 90;
  double v1 = 50;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '每小时产量',
      subtitle: '3600 ÷ 单个耗时',
      icon: Icons.speed,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算每小时最多可完成的件数。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '单个耗时',
                  value: v0.clamp(0.1, 86400).toDouble(),
                  min: 0.1,
                  max: 86400,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} s',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '有效时间',
                  value: v1.clamp(1, 60).toDouble(),
                  min: 1,
                  max: 60,
                  divisions: 118,
                  format: (v) => '${v.toStringAsFixed(0)} min',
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
                label: '每小时件数',
                value: (v1 * 60 / v0).toStringAsFixed(1),
                unit: '件/小时',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '8 小时产量',
                value: (v1 * 60 / v0 * 8).toStringAsFixed(0),
                unit: '件',
                icon: Icons.trending_up,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DailyOutputToolPage extends StatefulWidget {
  const DailyOutputToolPage({super.key});
  @override
  State<DailyOutputToolPage> createState() => _DailyOutputToolPageState();
}

class _DailyOutputToolPageState extends State<DailyOutputToolPage> {
  double v0 = 20;
  double v1 = 8;
  double v2 = 22;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '日产能',
      subtitle: '小时产出 × 工时',
      icon: Icons.factory_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算每天或每月的产出数量。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '每小时件数',
                  value: v0.clamp(0.1, 100000).toDouble(),
                  min: 0.1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} 件/小时',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每日工时',
                  value: v1.clamp(0.5, 24).toDouble(),
                  min: 0.5,
                  max: 24,
                  divisions: 47,
                  format: (v) => '${v.toStringAsFixed(1)} h',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '工作日',
                  value: v2.clamp(1, 31).toDouble(),
                  min: 1,
                  max: 31,
                  divisions: 60,
                  format: (v) => '${v.toStringAsFixed(0)} 天',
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
                label: '日产量',
                value: (v0 * v1).toStringAsFixed(1),
                unit: '件',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '月产量',
                value: (v0 * v1 * v2).toStringAsFixed(0),
                unit: '件',
                icon: Icons.calendar_month_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BreakEvenToolPage extends StatefulWidget {
  const BreakEvenToolPage({super.key});
  @override
  State<BreakEvenToolPage> createState() => _BreakEvenToolPageState();
}

class _BreakEvenToolPageState extends State<BreakEvenToolPage> {
  double v0 = 3000;
  double v1 = 100;
  double v2 = 30;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '回本产量',
      subtitle: '固定成本 ÷ 单件利润',
      icon: Icons.balance_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '计算需要售出多少件作品才能覆盖设备或材料投入。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '固定投入',
                  value: v0.clamp(1, 10000000).toDouble(),
                  min: 1,
                  max: 10000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 元',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '单件售价',
                  value: v1.clamp(0.01, 100000).toDouble(),
                  min: 0.01,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '单件成本',
                  value: v2.clamp(0, 100000).toDouble(),
                  min: 0,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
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
                label: '单件利润',
                value: (v1 - v2).toStringAsFixed(2),
                unit: '元',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '回本件数',
                value: (v1 - v2 <= 0 ? 0 : (v0 / (v1 - v2)).ceil()).toStringAsFixed(0),
                unit: '件',
                icon: Icons.balance_outlined,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class GoldPriceCalcToolPage extends StatefulWidget {
  const GoldPriceCalcToolPage({super.key});
  @override
  State<GoldPriceCalcToolPage> createState() => _GoldPriceCalcToolPageState();
}

class _GoldPriceCalcToolPageState extends State<GoldPriceCalcToolPage> {
  double v0 = 30;
  double v1 = 3.5;
  double v2 = 10;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '金箔成本',
      subtitle: '金箔张数 × 单价',
      icon: Icons.auto_awesome,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按所需张数与单价估算金箔采购成本。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '所需张数',
                  value: v0.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 张',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每张单价',
                  value: v1.clamp(0.01, 10000).toDouble(),
                  min: 0.01,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '损耗率',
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
                label: '需采购张数',
                value: ((v0 * (1 + v2 / 100)).ceil()).toStringAsFixed(0),
                unit: '张',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总成本',
                value: ((v0 * (1 + v2 / 100)).ceil() * v1).toStringAsFixed(2),
                unit: '元',
                icon: Icons.payments_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class OrderTotalToolPage extends StatefulWidget {
  const OrderTotalToolPage({super.key});
  @override
  State<OrderTotalToolPage> createState() => _OrderTotalToolPageState();
}

class _OrderTotalToolPageState extends State<OrderTotalToolPage> {
  double v0 = 88;
  double v1 = 3;
  double v2 = 12;
  double v3 = 0;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '订单合计',
      subtitle: '单价 × 数量 + 运费',
      icon: Icons.shopping_cart_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '汇总多件商品或作品的订单金额。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '单价',
                  value: v0.clamp(0.01, 1000000).toDouble(),
                  min: 0.01,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '数量',
                  value: v1.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 件',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '运费',
                  value: v2.clamp(0, 100000).toDouble(),
                  min: 0,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '优惠',
                  value: v3.clamp(0, 100000).toDouble(),
                  min: 0,
                  max: 100000,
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
                label: '合计',
                value: (v0 * v1 + v2 - v3).toStringAsFixed(2),
                unit: '元',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '均价',
                value: ((v0 * v1 + v2 - v3) / v1).toStringAsFixed(2),
                unit: '元/件',
                icon: Icons.calculate_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DepositToolPage extends StatefulWidget {
  const DepositToolPage({super.key});
  @override
  State<DepositToolPage> createState() => _DepositToolPageState();
}

class _DepositToolPageState extends State<DepositToolPage> {
  double v0 = 5000;
  double v1 = 30;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '定金与尾款',
      subtitle: '按比例拆分',
      icon: Icons.payments_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按比例计算定金与尾款金额。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '订单金额',
                  value: v0.clamp(0.01, 10000000).toDouble(),
                  min: 0.01,
                  max: 10000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '定金比例',
                  value: v1.clamp(0, 100).toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 200,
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
                label: '定金',
                value: (v0 * v1 / 100).toStringAsFixed(2),
                unit: '元',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '尾款',
                value: (v0 * (1 - v1 / 100)).toStringAsFixed(2),
                unit: '元',
                icon: Icons.receipt_long_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class InstallmentToolPage extends StatefulWidget {
  const InstallmentToolPage({super.key});
  @override
  State<InstallmentToolPage> createState() => _InstallmentToolPageState();
}

class _InstallmentToolPageState extends State<InstallmentToolPage> {
  double v0 = 12000;
  double v1 = 12;
  double v2 = 0;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '分期金额',
      subtitle: '总价与期数',
      icon: Icons.credit_card_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算分期付款每期金额（不含手续费）。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '总金额',
                  value: v0.clamp(0.01, 10000000).toDouble(),
                  min: 0.01,
                  max: 10000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '期数',
                  value: v1.clamp(1, 120).toDouble(),
                  min: 1,
                  max: 120,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 期',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '手续费率',
                  value: v2.clamp(0, 50).toDouble(),
                  min: 0,
                  max: 50,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(2)} %',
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
                label: '每期',
                value: (v0 * (1 + v2 / 100) / v1).toStringAsFixed(2),
                unit: '元',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '手续费',
                value: (v0 * v2 / 100).toStringAsFixed(2),
                unit: '元',
                icon: Icons.percent,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MarginToolPage extends StatefulWidget {
  const MarginToolPage({super.key});
  @override
  State<MarginToolPage> createState() => _MarginToolPageState();
}

class _MarginToolPageState extends State<MarginToolPage> {
  double v0 = 100;
  double v1 = 60;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '毛利率',
      subtitle: '(售价-成本) ÷ 售价',
      icon: Icons.trending_up,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '计算单件毛利率与成本占比。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '售价',
                  value: v0.clamp(0.01, 1000000).toDouble(),
                  min: 0.01,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '成本',
                  value: v1.clamp(0, 1000000).toDouble(),
                  min: 0,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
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
                label: '毛利',
                value: (v0 - v1).toStringAsFixed(2),
                unit: '元',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '毛利率',
                value: ((v0 - v1) / v0 * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.percent,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '成本占比',
                value: (v1 / v0 * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.pie_chart_outline,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LeadTimeToolPage extends StatefulWidget {
  const LeadTimeToolPage({super.key});
  @override
  State<LeadTimeToolPage> createState() => _LeadTimeToolPageState();
}

class _LeadTimeToolPageState extends State<LeadTimeToolPage> {
  double v0 = 3;
  double v1 = 12;
  double v2 = 0.5;
  double v3 = 2;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '交期估算',
      subtitle: '制作 + 干燥 + 打包',
      icon: Icons.local_shipping_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算订单从开始到可发货的总时长。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '制作小时',
                  value: v0.clamp(0.1, 10000).toDouble(),
                  min: 0.1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} h',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '干燥小时',
                  value: v1.clamp(0, 10000).toDouble(),
                  min: 0,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} h',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '打包小时',
                  value: v2.clamp(0, 1000).toDouble(),
                  min: 0,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} h',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '运输天',
                  value: v3.clamp(0, 365).toDouble(),
                  min: 0,
                  max: 365,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 天',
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
                label: '制作天数',
                value: ((v0 + v1 + v2) / 24).toStringAsFixed(2),
                unit: '天',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总交期(天)',
                value: ((v0 + v1 + v2) / 24 + v3).toStringAsFixed(1),
                unit: '天',
                icon: Icons.local_shipping_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ScheduleSlotsToolPage extends StatefulWidget {
  const ScheduleSlotsToolPage({super.key});
  @override
  State<ScheduleSlotsToolPage> createState() => _ScheduleSlotsToolPageState();
}

class _ScheduleSlotsToolPageState extends State<ScheduleSlotsToolPage> {
  double v0 = 8;
  double v1 = 1.2;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '每日可排单',
      subtitle: '有效工时 ÷ 单件耗时',
      icon: Icons.calendar_today_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算每天可接的订单数量。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '每日工时',
                  value: v0.clamp(0.5, 24).toDouble(),
                  min: 0.5,
                  max: 24,
                  divisions: 47,
                  format: (v) => '${v.toStringAsFixed(1)} h',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '单件耗时',
                  value: v1.clamp(0.01, 100).toDouble(),
                  min: 0.01,
                  max: 100,
                  divisions: 199,
                  format: (v) => '${v.toStringAsFixed(2)} h',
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
                label: '每日单数',
                value: ((v0 / v1).floor()).toStringAsFixed(0),
                unit: '单',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '剩余工时',
                value: (v0 - (v0 / v1).floor() * v1).toStringAsFixed(2),
                unit: 'h',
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

class BatchDryToolPage extends StatefulWidget {
  const BatchDryToolPage({super.key});
  @override
  State<BatchDryToolPage> createState() => _BatchDryToolPageState();
}

class _BatchDryToolPageState extends State<BatchDryToolPage> {
  double v0 = 20;
  double v1 = 10;
  double v2 = 3;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '批量干燥时间',
      subtitle: '按层数与间隔',
      icon: Icons.dry_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算多张作品叠放晾干的总等待时间。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '张数',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 张',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每张干燥',
                  value: v1.clamp(0.1, 1000).toDouble(),
                  min: 0.1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} min',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '层数',
                  value: v2.clamp(1, 100).toDouble(),
                  min: 1,
                  max: 100,
                  divisions: 198,
                  format: (v) => '${v.toStringAsFixed(0)} 层',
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
                label: '总干燥时间',
                value: (v1 * (v0 / v2).ceil()).toStringAsFixed(1),
                unit: 'min',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总小时',
                value: (v1 * (v0 / v2).ceil() / 60).toStringAsFixed(2),
                unit: 'h',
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

class FiringKilnToolPage extends StatefulWidget {
  const FiringKilnToolPage({super.key});
  @override
  State<FiringKilnToolPage> createState() => _FiringKilnToolPageState();
}

class _FiringKilnToolPageState extends State<FiringKilnToolPage> {
  double v0 = 25;
  double v1 = 800;
  double v2 = 5;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '窑炉升温',
      subtitle: '升温速率与目标温度',
      icon: Icons.local_fire_department_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算烧制或烘烤升温时间。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '当前温度',
                  value: v0.clamp(0, 2000).toDouble(),
                  min: 0,
                  max: 2000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} °C',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '目标温度',
                  value: v1.clamp(1, 2000).toDouble(),
                  min: 1,
                  max: 2000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} °C',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '升温速率',
                  value: v2.clamp(0.1, 100).toDouble(),
                  min: 0.1,
                  max: 100,
                  divisions: 199,
                  format: (v) => '${v.toStringAsFixed(1)} °C/min',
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
                label: '升温时间',
                value: (max_fn(0, (v1 - v0) / v2)).toStringAsFixed(1),
                unit: 'min',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '升温时间(小时)',
                value: (max_fn(0, (v1 - v0) / v2) / 60).toStringAsFixed(2),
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

class DwellTotalToolPage extends StatefulWidget {
  const DwellTotalToolPage({super.key});
  @override
  State<DwellTotalToolPage> createState() => _DwellTotalToolPageState();
}

class _DwellTotalToolPageState extends State<DwellTotalToolPage> {
  double v0 = 20;
  double v1 = 0.1;
  double v2 = 1;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '全作业延时',
      subtitle: 'G4 次数与时长',
      icon: Icons.hourglass_empty,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '统计所有 G4 延时与抬落笔延时总和。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: 'G4 次数',
                  value: v0.clamp(0, 1000000).toDouble(),
                  min: 0,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 次',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每次 G4',
                  value: v1.clamp(0, 1000).toDouble(),
                  min: 0,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} s',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: 'G4 单位',
                  value: v2.clamp(1, 1000).toDouble(),
                  min: 1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} ms/s',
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
                label: '总延时',
                value: (v0 * v1 * v2 / 1000).toStringAsFixed(2),
                unit: 's',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总延时(分钟)',
                value: (v0 * v1 * v2 / 1000 / 60).toStringAsFixed(2),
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

class JobEtaToolPage extends StatefulWidget {
  const JobEtaToolPage({super.key});
  @override
  State<JobEtaToolPage> createState() => _JobEtaToolPageState();
}

class _JobEtaToolPageState extends State<JobEtaToolPage> {
  double v0 = 35000;
  double v1 = 12000;
  double v2 = 300;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '剩余时间',
      subtitle: '已完成行数推算',
      icon: Icons.hourglass_bottom,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按已完成行数与已用时间估算剩余时间。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '总行数',
                  value: v0.clamp(1, 1000000).toDouble(),
                  min: 1,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 行',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '已完成',
                  value: v1.clamp(0, 1000000).toDouble(),
                  min: 0,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 行',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '已用时',
                  value: v2.clamp(0.1, 1000000).toDouble(),
                  min: 0.1,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} s',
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
                label: '剩余时间',
                value: (v2 / max_fn(1, v1) * (v0 - v1)).toStringAsFixed(1),
                unit: 's',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '剩余时间(分钟)',
                value: (v2 / max_fn(1, v1) * (v0 - v1) / 60).toStringAsFixed(2),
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

class RetryBudgetToolPage extends StatefulWidget {
  const RetryBudgetToolPage({super.key});
  @override
  State<RetryBudgetToolPage> createState() => _RetryBudgetToolPageState();
}

class _RetryBudgetToolPageState extends State<RetryBudgetToolPage> {
  double v0 = 35000;
  double v1 = 1;
  double v2 = 12;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '重发预算',
      subtitle: '链路质量与耗时',
      icon: Icons.replay,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算重发占用的额外时间与可接受次数。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '总行数',
                  value: v0.clamp(1, 1000000).toDouble(),
                  min: 1,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 行',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '重发比例',
                  value: v1.clamp(0, 100).toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} %',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每行耗时',
                  value: v2.clamp(0.1, 10000).toDouble(),
                  min: 0.1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} ms',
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
                label: '重发行数',
                value: (v0 * v1 / 100).toStringAsFixed(0),
                unit: '行',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '额外时间',
                value: (v0 * v1 / 100 * v2 / 1000).toStringAsFixed(1),
                unit: 's',
                icon: Icons.timer_outlined,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SpeedMarginToolPage extends StatefulWidget {
  const SpeedMarginToolPage({super.key});
  @override
  State<SpeedMarginToolPage> createState() => _SpeedMarginToolPageState();
}

class _SpeedMarginToolPageState extends State<SpeedMarginToolPage> {
  double v0 = 1500;
  double v1 = 1450;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '余量估算',
      subtitle: '实际速度 ÷ 设定速度',
      icon: Icons.speed,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '对比设定速度与实测速度，评估滑动或丢步。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '设定速度',
                  value: v0.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm/min',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '实测速度',
                  value: v1.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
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
                label: '实际比例',
                value: (v1 / v0 * 100).toStringAsFixed(2),
                unit: '%',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '偏差',
                value: ((v1 - v0) / v0 * 100).toStringAsFixed(2),
                unit: '%',
                icon: Icons.trending_down,
                tone: TsigTone.tertiary,
              ),
              TsigStatCard(
                label: '建议 steps/mm 修正',
                value: (1 / (v1 / v0)).toStringAsFixed(0),
                unit: '',
                icon: Icons.tune,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class IsoRatio0ToolPage extends StatefulWidget {
  const IsoRatio0ToolPage({super.key});
  @override
  State<IsoRatio0ToolPage> createState() => _IsoRatio0ToolPageState();
}

class _IsoRatio0ToolPageState extends State<IsoRatio0ToolPage> {
  double v0 = 210;
  double v1 = 297;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: 'A4 换算参考',
      subtitle: 'A4 版面尺寸与比例',
      icon: Icons.aspect_ratio,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: 'A4 纸张的版面尺寸、比例与常见用途参考。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '成品宽',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '成品高',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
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
                label: '面积',
                value: (v0 * v1 / 100).toStringAsFixed(1),
                unit: 'cm²',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '比例',
                value: (v0 / v1).toStringAsFixed(3),
                unit: '',
                icon: Icons.aspect_ratio,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '像素@300dpi',
                value: (v0 / 25.4 * 300 * (v1 / 25.4 * 300) / 1000000).toStringAsFixed(2),
                unit: 'MP',
                icon: Icons.photo_size_select_large_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class IsoRatio1ToolPage extends StatefulWidget {
  const IsoRatio1ToolPage({super.key});
  @override
  State<IsoRatio1ToolPage> createState() => _IsoRatio1ToolPageState();
}

class _IsoRatio1ToolPageState extends State<IsoRatio1ToolPage> {
  double v0 = 297;
  double v1 = 420;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: 'A3 换算参考',
      subtitle: 'A3 版面尺寸与比例',
      icon: Icons.aspect_ratio,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: 'A3 纸张的版面尺寸、比例与常见用途参考。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '成品宽',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '成品高',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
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
                label: '面积',
                value: (v0 * v1 / 100).toStringAsFixed(1),
                unit: 'cm²',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '比例',
                value: (v0 / v1).toStringAsFixed(3),
                unit: '',
                icon: Icons.aspect_ratio,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '像素@300dpi',
                value: (v0 / 25.4 * 300 * (v1 / 25.4 * 300) / 1000000).toStringAsFixed(2),
                unit: 'MP',
                icon: Icons.photo_size_select_large_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class IsoRatio2ToolPage extends StatefulWidget {
  const IsoRatio2ToolPage({super.key});
  @override
  State<IsoRatio2ToolPage> createState() => _IsoRatio2ToolPageState();
}

class _IsoRatio2ToolPageState extends State<IsoRatio2ToolPage> {
  double v0 = 148;
  double v1 = 210;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: 'A5 换算参考',
      subtitle: 'A5 版面尺寸与比例',
      icon: Icons.aspect_ratio,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: 'A5 纸张的版面尺寸、比例与常见用途参考。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '成品宽',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '成品高',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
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
                label: '面积',
                value: (v0 * v1 / 100).toStringAsFixed(1),
                unit: 'cm²',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '比例',
                value: (v0 / v1).toStringAsFixed(3),
                unit: '',
                icon: Icons.aspect_ratio,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '像素@300dpi',
                value: (v0 / 25.4 * 300 * (v1 / 25.4 * 300) / 1000000).toStringAsFixed(2),
                unit: 'MP',
                icon: Icons.photo_size_select_large_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class IsoRatio3ToolPage extends StatefulWidget {
  const IsoRatio3ToolPage({super.key});
  @override
  State<IsoRatio3ToolPage> createState() => _IsoRatio3ToolPageState();
}

class _IsoRatio3ToolPageState extends State<IsoRatio3ToolPage> {
  double v0 = 420;
  double v1 = 594;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: 'A2 换算参考',
      subtitle: 'A2 版面尺寸与比例',
      icon: Icons.aspect_ratio,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: 'A2 纸张的版面尺寸、比例与常见用途参考。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '成品宽',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '成品高',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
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
                label: '面积',
                value: (v0 * v1 / 100).toStringAsFixed(1),
                unit: 'cm²',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '比例',
                value: (v0 / v1).toStringAsFixed(3),
                unit: '',
                icon: Icons.aspect_ratio,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '像素@300dpi',
                value: (v0 / 25.4 * 300 * (v1 / 25.4 * 300) / 1000000).toStringAsFixed(2),
                unit: 'MP',
                icon: Icons.photo_size_select_large_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class IsoRatio4ToolPage extends StatefulWidget {
  const IsoRatio4ToolPage({super.key});
  @override
  State<IsoRatio4ToolPage> createState() => _IsoRatio4ToolPageState();
}

class _IsoRatio4ToolPageState extends State<IsoRatio4ToolPage> {
  double v0 = 841;
  double v1 = 1189;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: 'A0 换算参考',
      subtitle: 'A0 版面尺寸与比例',
      icon: Icons.aspect_ratio,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: 'A0 纸张的版面尺寸、比例与常见用途参考。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '成品宽',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '成品高',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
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
                label: '面积',
                value: (v0 * v1 / 100).toStringAsFixed(1),
                unit: 'cm²',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '比例',
                value: (v0 / v1).toStringAsFixed(3),
                unit: '',
                icon: Icons.aspect_ratio,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '像素@300dpi',
                value: (v0 / 25.4 * 300 * (v1 / 25.4 * 300) / 1000000).toStringAsFixed(2),
                unit: 'MP',
                icon: Icons.photo_size_select_large_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class IsoRatio5ToolPage extends StatefulWidget {
  const IsoRatio5ToolPage({super.key});
  @override
  State<IsoRatio5ToolPage> createState() => _IsoRatio5ToolPageState();
}

class _IsoRatio5ToolPageState extends State<IsoRatio5ToolPage> {
  double v0 = 100;
  double v1 = 148;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '明信片 换算参考',
      subtitle: '明信片 版面尺寸与比例',
      icon: Icons.aspect_ratio,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '明信片 纸张的版面尺寸、比例与常见用途参考。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '成品宽',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '成品高',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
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
                label: '面积',
                value: (v0 * v1 / 100).toStringAsFixed(1),
                unit: 'cm²',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '比例',
                value: (v0 / v1).toStringAsFixed(3),
                unit: '',
                icon: Icons.aspect_ratio,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '像素@300dpi',
                value: (v0 / 25.4 * 300 * (v1 / 25.4 * 300) / 1000000).toStringAsFixed(2),
                unit: 'MP',
                icon: Icons.photo_size_select_large_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class IsoRatio6ToolPage extends StatefulWidget {
  const IsoRatio6ToolPage({super.key});
  @override
  State<IsoRatio6ToolPage> createState() => _IsoRatio6ToolPageState();
}

class _IsoRatio6ToolPageState extends State<IsoRatio6ToolPage> {
  double v0 = 105;
  double v1 = 148;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: 'A6 换算参考',
      subtitle: 'A6 版面尺寸与比例',
      icon: Icons.aspect_ratio,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: 'A6 纸张的版面尺寸、比例与常见用途参考。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '成品宽',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '成品高',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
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
                label: '面积',
                value: (v0 * v1 / 100).toStringAsFixed(1),
                unit: 'cm²',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '比例',
                value: (v0 / v1).toStringAsFixed(3),
                unit: '',
                icon: Icons.aspect_ratio,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '像素@300dpi',
                value: (v0 / 25.4 * 300 * (v1 / 25.4 * 300) / 1000000).toStringAsFixed(2),
                unit: 'MP',
                icon: Icons.photo_size_select_large_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class IsoRatio7ToolPage extends StatefulWidget {
  const IsoRatio7ToolPage({super.key});
  @override
  State<IsoRatio7ToolPage> createState() => _IsoRatio7ToolPageState();
}

class _IsoRatio7ToolPageState extends State<IsoRatio7ToolPage> {
  double v0 = 297;
  double v1 = 420;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: 'A3 横 换算参考',
      subtitle: 'A3 横 版面尺寸与比例',
      icon: Icons.aspect_ratio,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: 'A3 横 纸张的版面尺寸、比例与常见用途参考。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '成品宽',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '成品高',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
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
                label: '面积',
                value: (v0 * v1 / 100).toStringAsFixed(1),
                unit: 'cm²',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '比例',
                value: (v0 / v1).toStringAsFixed(3),
                unit: '',
                icon: Icons.aspect_ratio,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '像素@300dpi',
                value: (v0 / 25.4 * 300 * (v1 / 25.4 * 300) / 1000000).toStringAsFixed(2),
                unit: 'MP',
                icon: Icons.photo_size_select_large_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class Utf8BytesToolPage extends StatefulWidget {
  const Utf8BytesToolPage({super.key});
  @override
  State<Utf8BytesToolPage> createState() => _Utf8BytesToolPageState();
}

class _Utf8BytesToolPageState extends State<Utf8BytesToolPage> {
  double v0 = 100;
  double v1 = 50;
  double v2 = 2;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: 'UTF-8 字节数',
      subtitle: '字符数与字节估算',
      icon: Icons.data_object,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算不同文字在 UTF-8 编码下的字节数。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '汉字数',
                  value: v0.clamp(0, 1000000).toDouble(),
                  min: 0,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 个',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: 'ASCII 字符',
                  value: v1.clamp(0, 1000000).toDouble(),
                  min: 0,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 个',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '表情数',
                  value: v2.clamp(0, 1000000).toDouble(),
                  min: 0,
                  max: 1000000,
                  divisions: 200,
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
                label: '总字节',
                value: (v0 * 3 + v1 + v2 * 4).toStringAsFixed(0),
                unit: 'B',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总字节(KB)',
                value: ((v0 * 3 + v1 + v2 * 4) / 1024).toStringAsFixed(2),
                unit: 'KB',
                icon: Icons.storage_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: 'UTF-16 字节',
                value: ((v0 + v1 + v2) * 2).toStringAsFixed(0),
                unit: 'B',
                icon: Icons.data_object,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class Base64SizeToolPage extends StatefulWidget {
  const Base64SizeToolPage({super.key});
  @override
  State<Base64SizeToolPage> createState() => _Base64SizeToolPageState();
}

class _Base64SizeToolPageState extends State<Base64SizeToolPage> {
  double v0 = 1024;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: 'Base64 膨胀',
      subtitle: '原大小换算编码后',
      icon: Icons.code,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算 Base64 编码后的文本大小。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '原始字节',
                  value: v0.clamp(1, 100000000).toDouble(),
                  min: 1,
                  max: 100000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} B',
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
                label: 'Base64 长度',
                value: ((v0 + 2) / 3 * 4).toStringAsFixed(0),
                unit: 'B',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '增长比例',
                value: (((v0 + 2) / 3 * 4 - v0) / v0 * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.percent,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class HexSizeToolPage extends StatefulWidget {
  const HexSizeToolPage({super.key});
  @override
  State<HexSizeToolPage> createState() => _HexSizeToolPageState();
}

class _HexSizeToolPageState extends State<HexSizeToolPage> {
  double v0 = 512;
  double v1 = 16;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: 'HEX 文本大小',
      subtitle: '字节数 × 2+空格',
      icon: Icons.code,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算十六进制转储文本大小。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '字节数',
                  value: v0.clamp(1, 100000000).toDouble(),
                  min: 1,
                  max: 100000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} B',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每行字节',
                  value: v1.clamp(1, 1024).toDouble(),
                  min: 1,
                  max: 1024,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} B',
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
                label: '字符数',
                value: (v0 * 3).toStringAsFixed(0),
                unit: '字符',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '行数',
                value: ((v0 / v1).ceil()).toStringAsFixed(0),
                unit: '行',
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

class LineCountToolPage extends StatefulWidget {
  const LineCountToolPage({super.key});
  @override
  State<LineCountToolPage> createState() => _LineCountToolPageState();
}

class _LineCountToolPageState extends State<LineCountToolPage> {
  double v0 = 1000;
  double v1 = 20;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '文本行数估算',
      subtitle: '字符数与每行字数',
      icon: Icons.format_list_numbered,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算自动换行后的行数。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '字符数',
                  value: v0.clamp(1, 10000000).toDouble(),
                  min: 1,
                  max: 10000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 字',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每行字数',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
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
                label: '行数',
                value: ((v0 / v1).ceil()).toStringAsFixed(0),
                unit: '行',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '末行字数',
                value: (v0 % v1 == 0 ? v1 : v0 % v1).toStringAsFixed(0),
                unit: '字',
                icon: Icons.notes,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '行数(含段落)',
                value: ((v0 / v1).ceil() + 2).toStringAsFixed(0),
                unit: '行',
                icon: Icons.notes,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ReadingTimeToolPage extends StatefulWidget {
  const ReadingTimeToolPage({super.key});
  @override
  State<ReadingTimeToolPage> createState() => _ReadingTimeToolPageState();
}

class _ReadingTimeToolPageState extends State<ReadingTimeToolPage> {
  double v0 = 1200;
  double v1 = 300;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '阅读时长',
      subtitle: '字数 ÷ 阅读速度',
      icon: Icons.menu_book_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算文章或说明的阅读时间。'),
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
                  label: '每分钟字数',
                  value: v1.clamp(10, 10000).toDouble(),
                  min: 10,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 字/min',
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
                label: '分钟',
                value: (v0 / v1).toStringAsFixed(1),
                unit: 'min',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '秒',
                value: (v0 / v1 * 60).toStringAsFixed(0),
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

List<TsigToolEntry> buildGeneratedTools4() {
  return [
    TsigToolEntry(id: 'gen4-rect-perimeter', title: '矩形周长估算', subtitle: '宽高相加 × 2', category: '计算工具', icon: Icons.crop_free, tone: TsigTone.primary, keywords: const ['矩形周长估算', '宽高相加 × 2'], builder: (_) => const RectPerimeterToolPage()),
    TsigToolEntry(id: 'gen4-rect-diagonal', title: '对角线长度', subtitle: '宽高勾股', category: '计算工具', icon: Icons.open_in_full, tone: TsigTone.secondary, keywords: const ['对角线长度', '宽高勾股'], builder: (_) => const RectDiagonalToolPage()),
    TsigToolEntry(id: 'gen4-circle-circumference', title: '圆周长', subtitle: '半径与直径', category: '计算工具', icon: Icons.circle_outlined, tone: TsigTone.tertiary, keywords: const ['圆周长', '半径与直径'], builder: (_) => const CircleCircumferenceToolPage()),
    TsigToolEntry(id: 'gen4-circle-area', title: '圆面积', subtitle: '半径平方 × π', category: '计算工具', icon: Icons.radio_button_unchecked, tone: TsigTone.primary, keywords: const ['圆面积', '半径平方 × π'], builder: (_) => const CircleAreaToolPage()),
    TsigToolEntry(id: 'gen4-ellipse-perimeter', title: '椭圆周长近似', subtitle: '近似 Ramanujan', category: '计算工具', icon: Icons.egg_outlined, tone: TsigTone.secondary, keywords: const ['椭圆周长近似', '近似 Ramanujan'], builder: (_) => const EllipsePerimeterToolPage()),
    TsigToolEntry(id: 'gen4-triangle-area', title: '三角形面积', subtitle: '底 × 高 ÷ 2', category: '计算工具', icon: Icons.change_history, tone: TsigTone.tertiary, keywords: const ['三角形面积', '底 × 高 ÷ 2'], builder: (_) => const TriangleAreaToolPage()),
    TsigToolEntry(id: 'gen4-polar-to-xy', title: '极坐标转直角', subtitle: '半径与角度换算', category: '计算工具', icon: Icons.explore_outlined, tone: TsigTone.primary, keywords: const ['极坐标转直角', '半径与角度换算'], builder: (_) => const PolarToXyToolPage()),
    TsigToolEntry(id: 'gen4-arc-layout', title: '圆弧排布', subtitle: '按圆弧均分字符', category: '计算工具', icon: Icons.gesture, tone: TsigTone.secondary, keywords: const ['圆弧排布', '按圆弧均分字符'], builder: (_) => const ArcLayoutToolPage()),
    TsigToolEntry(id: 'gen4-paper-sheets', title: '裁切张数', subtitle: '大纸能裁多少张小纸', category: '计算工具', icon: Icons.content_cut, tone: TsigTone.primary, keywords: const ['裁切张数', '大纸能裁多少张小纸'], builder: (_) => const PaperSheetsToolPage()),
    TsigToolEntry(id: 'gen4-paper-waste', title: '纸张利用率', subtitle: '成品面积 ÷ 原纸面积', category: '计算工具', icon: Icons.pie_chart_outline, tone: TsigTone.secondary, keywords: const ['纸张利用率', '成品面积 ÷ 原纸面积'], builder: (_) => const PaperWasteToolPage()),
    TsigToolEntry(id: 'gen4-master-copies', title: '母版份数', subtitle: '总份数 ÷ 每版份数', category: '计算工具', icon: Icons.copy_all_outlined, tone: TsigTone.tertiary, keywords: const ['母版份数', '总份数 ÷ 每版份数'], builder: (_) => const MasterCopiesToolPage()),
    TsigToolEntry(id: 'gen4-per-hour', title: '每小时产量', subtitle: '3600 ÷ 单个耗时', category: '计算工具', icon: Icons.speed, tone: TsigTone.primary, keywords: const ['每小时产量', '3600 ÷ 单个耗时'], builder: (_) => const PerHourToolPage()),
    TsigToolEntry(id: 'gen4-daily-output', title: '日产能', subtitle: '小时产出 × 工时', category: '计算工具', icon: Icons.factory_outlined, tone: TsigTone.secondary, keywords: const ['日产能', '小时产出 × 工时'], builder: (_) => const DailyOutputToolPage()),
    TsigToolEntry(id: 'gen4-break-even', title: '回本产量', subtitle: '固定成本 ÷ 单件利润', category: '计算工具', icon: Icons.balance_outlined, tone: TsigTone.tertiary, keywords: const ['回本产量', '固定成本 ÷ 单件利润'], builder: (_) => const BreakEvenToolPage()),
    TsigToolEntry(id: 'gen4-gold-price-calc', title: '金箔成本', subtitle: '金箔张数 × 单价', category: '计算工具', icon: Icons.auto_awesome, tone: TsigTone.primary, keywords: const ['金箔成本', '金箔张数 × 单价'], builder: (_) => const GoldPriceCalcToolPage()),
    TsigToolEntry(id: 'gen4-order-total', title: '订单合计', subtitle: '单价 × 数量 + 运费', category: '计算工具', icon: Icons.shopping_cart_outlined, tone: TsigTone.secondary, keywords: const ['订单合计', '单价 × 数量 + 运费'], builder: (_) => const OrderTotalToolPage()),
    TsigToolEntry(id: 'gen4-deposit', title: '定金与尾款', subtitle: '按比例拆分', category: '计算工具', icon: Icons.payments_outlined, tone: TsigTone.tertiary, keywords: const ['定金与尾款', '按比例拆分'], builder: (_) => const DepositToolPage()),
    TsigToolEntry(id: 'gen4-installment', title: '分期金额', subtitle: '总价与期数', category: '计算工具', icon: Icons.credit_card_outlined, tone: TsigTone.primary, keywords: const ['分期金额', '总价与期数'], builder: (_) => const InstallmentToolPage()),
    TsigToolEntry(id: 'gen4-margin', title: '毛利率', subtitle: '(售价-成本) ÷ 售价', category: '计算工具', icon: Icons.trending_up, tone: TsigTone.secondary, keywords: const ['毛利率', '(售价-成本) ÷ 售价'], builder: (_) => const MarginToolPage()),
    TsigToolEntry(id: 'gen4-lead-time', title: '交期估算', subtitle: '制作 + 干燥 + 打包', category: '计算工具', icon: Icons.local_shipping_outlined, tone: TsigTone.primary, keywords: const ['交期估算', '制作 + 干燥 + 打包'], builder: (_) => const LeadTimeToolPage()),
    TsigToolEntry(id: 'gen4-schedule-slots', title: '每日可排单', subtitle: '有效工时 ÷ 单件耗时', category: '计算工具', icon: Icons.calendar_today_outlined, tone: TsigTone.secondary, keywords: const ['每日可排单', '有效工时 ÷ 单件耗时'], builder: (_) => const ScheduleSlotsToolPage()),
    TsigToolEntry(id: 'gen4-batch-dry', title: '批量干燥时间', subtitle: '按层数与间隔', category: '计算工具', icon: Icons.dry_outlined, tone: TsigTone.tertiary, keywords: const ['批量干燥时间', '按层数与间隔'], builder: (_) => const BatchDryToolPage()),
    TsigToolEntry(id: 'gen4-firing-kiln', title: '窑炉升温', subtitle: '升温速率与目标温度', category: '计算工具', icon: Icons.local_fire_department_outlined, tone: TsigTone.secondary, keywords: const ['窑炉升温', '升温速率与目标温度'], builder: (_) => const FiringKilnToolPage()),
    TsigToolEntry(id: 'gen4-dwell-total', title: '全作业延时', subtitle: 'G4 次数与时长', category: '计算工具', icon: Icons.hourglass_empty, tone: TsigTone.primary, keywords: const ['全作业延时', 'G4 次数与时长'], builder: (_) => const DwellTotalToolPage()),
    TsigToolEntry(id: 'gen4-job-eta', title: '剩余时间', subtitle: '已完成行数推算', category: '计算工具', icon: Icons.hourglass_bottom, tone: TsigTone.secondary, keywords: const ['剩余时间', '已完成行数推算'], builder: (_) => const JobEtaToolPage()),
    TsigToolEntry(id: 'gen4-retry-budget', title: '重发预算', subtitle: '链路质量与耗时', category: '计算工具', icon: Icons.replay, tone: TsigTone.tertiary, keywords: const ['重发预算', '链路质量与耗时'], builder: (_) => const RetryBudgetToolPage()),
    TsigToolEntry(id: 'gen4-speed-margin', title: '余量估算', subtitle: '实际速度 ÷ 设定速度', category: '计算工具', icon: Icons.speed, tone: TsigTone.primary, keywords: const ['余量估算', '实际速度 ÷ 设定速度'], builder: (_) => const SpeedMarginToolPage()),
    TsigToolEntry(id: 'gen4-iso-ratio-0', title: 'A4 换算参考', subtitle: 'A4 版面尺寸与比例', category: '计算工具', icon: Icons.aspect_ratio, tone: TsigTone.primary, keywords: const ['A4 换算参考', 'A4 版面尺寸与比例'], builder: (_) => const IsoRatio0ToolPage()),
    TsigToolEntry(id: 'gen4-iso-ratio-1', title: 'A3 换算参考', subtitle: 'A3 版面尺寸与比例', category: '计算工具', icon: Icons.aspect_ratio, tone: TsigTone.secondary, keywords: const ['A3 换算参考', 'A3 版面尺寸与比例'], builder: (_) => const IsoRatio1ToolPage()),
    TsigToolEntry(id: 'gen4-iso-ratio-2', title: 'A5 换算参考', subtitle: 'A5 版面尺寸与比例', category: '计算工具', icon: Icons.aspect_ratio, tone: TsigTone.tertiary, keywords: const ['A5 换算参考', 'A5 版面尺寸与比例'], builder: (_) => const IsoRatio2ToolPage()),
    TsigToolEntry(id: 'gen4-iso-ratio-3', title: 'A2 换算参考', subtitle: 'A2 版面尺寸与比例', category: '计算工具', icon: Icons.aspect_ratio, tone: TsigTone.primary, keywords: const ['A2 换算参考', 'A2 版面尺寸与比例'], builder: (_) => const IsoRatio3ToolPage()),
    TsigToolEntry(id: 'gen4-iso-ratio-4', title: 'A0 换算参考', subtitle: 'A0 版面尺寸与比例', category: '计算工具', icon: Icons.aspect_ratio, tone: TsigTone.secondary, keywords: const ['A0 换算参考', 'A0 版面尺寸与比例'], builder: (_) => const IsoRatio4ToolPage()),
    TsigToolEntry(id: 'gen4-iso-ratio-5', title: '明信片 换算参考', subtitle: '明信片 版面尺寸与比例', category: '计算工具', icon: Icons.aspect_ratio, tone: TsigTone.tertiary, keywords: const ['明信片 换算参考', '明信片 版面尺寸与比例'], builder: (_) => const IsoRatio5ToolPage()),
    TsigToolEntry(id: 'gen4-iso-ratio-6', title: 'A6 换算参考', subtitle: 'A6 版面尺寸与比例', category: '计算工具', icon: Icons.aspect_ratio, tone: TsigTone.primary, keywords: const ['A6 换算参考', 'A6 版面尺寸与比例'], builder: (_) => const IsoRatio6ToolPage()),
    TsigToolEntry(id: 'gen4-iso-ratio-7', title: 'A3 横 换算参考', subtitle: 'A3 横 版面尺寸与比例', category: '计算工具', icon: Icons.aspect_ratio, tone: TsigTone.secondary, keywords: const ['A3 横 换算参考', 'A3 横 版面尺寸与比例'], builder: (_) => const IsoRatio7ToolPage()),
    TsigToolEntry(id: 'gen4-utf8-bytes', title: 'UTF-8 字节数', subtitle: '字符数与字节估算', category: '计算工具', icon: Icons.data_object, tone: TsigTone.primary, keywords: const ['UTF-8 字节数', '字符数与字节估算'], builder: (_) => const Utf8BytesToolPage()),
    TsigToolEntry(id: 'gen4-base64-size', title: 'Base64 膨胀', subtitle: '原大小换算编码后', category: '计算工具', icon: Icons.code, tone: TsigTone.secondary, keywords: const ['Base64 膨胀', '原大小换算编码后'], builder: (_) => const Base64SizeToolPage()),
    TsigToolEntry(id: 'gen4-hex-size', title: 'HEX 文本大小', subtitle: '字节数 × 2+空格', category: '计算工具', icon: Icons.code, tone: TsigTone.tertiary, keywords: const ['HEX 文本大小', '字节数 × 2+空格'], builder: (_) => const HexSizeToolPage()),
    TsigToolEntry(id: 'gen4-line-count', title: '文本行数估算', subtitle: '字符数与每行字数', category: '计算工具', icon: Icons.format_list_numbered, tone: TsigTone.primary, keywords: const ['文本行数估算', '字符数与每行字数'], builder: (_) => const LineCountToolPage()),
    TsigToolEntry(id: 'gen4-reading-time', title: '阅读时长', subtitle: '字数 ÷ 阅读速度', category: '计算工具', icon: Icons.menu_book_outlined, tone: TsigTone.secondary, keywords: const ['阅读时长', '字数 ÷ 阅读速度'], builder: (_) => const ReadingTimeToolPage()),
  ];
}

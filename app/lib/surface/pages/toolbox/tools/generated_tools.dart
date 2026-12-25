/// AUTO-GENERATED MD3E calculator, reference and checklist tools.
/// Regenerate with tools/gen_ui_tools.py.
library;

import 'dart:math' show sin;

import 'package:material_ui/material_ui.dart';

import '../../../view/data/tsig_data.dart';
import '../../../view/foundation/tsig_surface.dart';
import '../../../view/inputs/tsig_inputs.dart';
import '../../../view/tokens/tsig_tokens.dart';
import '../../../view/tokens/tsig_tones.dart';
import '../tool_registry.dart';

double min_fn(double a, double b) => a < b ? a : b;
double sin_fn(double x) => sin(x);

class StepsDistanceToolPage extends StatefulWidget {
  const StepsDistanceToolPage({super.key});
  @override
  State<StepsDistanceToolPage> createState() => _StepsDistanceToolPageState();
}

class _StepsDistanceToolPageState extends State<StepsDistanceToolPage> {
  double _steps = 1600;
  double _spm = 80;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '步数 → 距离',
      subtitle: '步进脉冲换算移动距离',
      icon: Icons.straighten,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '把步进电机的脉冲数换算成毫米；常用于核对 G0 实际位移与 steps/mm 设置。',
            chips: [('步进', TsigTone.primary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '步数',
                  value: _steps.clamp(1, 200000).toDouble(),
                  min: 1,
                  max: 200000,
                  divisions: 1000,
                  format: (v) => '${v.toStringAsFixed(0)} steps',
                  onChanged: (v) => setState(() => _steps = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: 'steps/mm',
                  value: _spm.clamp(20, 400).toDouble(),
                  min: 20,
                  max: 400,
                  divisions: 76,
                  format: (v) => '${v.toStringAsFixed(0)} steps/mm',
                  onChanged: (v) => setState(() => _spm = v),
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
                value: (_steps / _spm).toStringAsFixed(2),
                unit: 'mm',
                icon: Icons.straighten,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '每脉冲',
                value: (1 / _spm).toStringAsFixed(4),
                unit: 'mm',
                icon: Icons.linear_scale,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '转数(200步/圈)',
                value: (_steps / 200).toStringAsFixed(2),
                unit: '圈',
                icon: Icons.rotate_right,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: '公式', value: '距离 = 步数 ÷ steps/mm'),
              TsigResultRow(label: '常见值', value: 'GRBL 100 → 1 mm = 100 步'),
            ],
          ),
        ],
      ),
    );
  }
}

class DistanceStepsToolPage extends StatefulWidget {
  const DistanceStepsToolPage({super.key});
  @override
  State<DistanceStepsToolPage> createState() => _DistanceStepsToolPageState();
}

class _DistanceStepsToolPageState extends State<DistanceStepsToolPage> {
  double _mm = 100;
  double _spm = 80;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '距离 → 步数',
      subtitle: 'mm 换算为步进脉冲',
      icon: Icons.calculate_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '输入移动距离与 steps/mm，得到需要发送的脉冲数，辅助校准与步进电机速度规划。',
            chips: [('步进', TsigTone.primary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '距离',
                  value: _mm.clamp(0.1, 1000).toDouble(),
                  min: 0.1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _mm = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: 'steps/mm',
                  value: _spm.clamp(20, 400).toDouble(),
                  min: 20,
                  max: 400,
                  divisions: 76,
                  format: (v) => '${v.toStringAsFixed(0)} steps/mm',
                  onChanged: (v) => setState(() => _spm = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '步数',
                value: (_mm * _spm).toStringAsFixed(0),
                unit: 'steps',
                icon: Icons.numbers,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '圈数',
                value: (_mm * _spm / 200).toStringAsFixed(2),
                unit: '圈',
                icon: Icons.rotate_right,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '每分钟步数(1500mm/min)',
                value: (_spm * 25).toStringAsFixed(0),
                unit: 'steps/min',
                icon: Icons.speed,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: '公式', value: '步数 = mm × steps/mm'),
              TsigResultRow(label: '提示', value: '实际脉冲会受固件取整影响'),
            ],
          ),
        ],
      ),
    );
  }
}

class FeedConvertToolPage extends StatefulWidget {
  const FeedConvertToolPage({super.key});
  @override
  State<FeedConvertToolPage> createState() => _FeedConvertToolPageState();
}

class _FeedConvertToolPageState extends State<FeedConvertToolPage> {
  double _mm = 1500;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '进给速度换算',
      subtitle: 'mm/min ↔ mm/s ↔ inch/min',
      icon: Icons.speed,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '在 KDraw、GRBL、Marlin 与切片软件之间转换进给速度单位。',
            chips: [('进给', TsigTone.primary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '进给速度',
                  value: _mm.clamp(60, 12000).toDouble(),
                  min: 60,
                  max: 12000,
                  divisions: 119,
                  format: (v) => '${v.toStringAsFixed(0)} mm/min',
                  onChanged: (v) => setState(() => _mm = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: 'mm/s',
                value: (_mm / 60).toStringAsFixed(2),
                unit: 'mm/s',
                icon: Icons.speed,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: 'inch/min',
                value: (_mm / 25.4).toStringAsFixed(1),
                unit: 'in/min',
                icon: Icons.swap_horiz,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '每周(1.8°)时间',
                value: (60 / _mm * 1000).toStringAsFixed(2),
                unit: 'ms',
                icon: Icons.timer_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: '换算', value: 'mm/s = mm/min ÷ 60'),
              TsigResultRow(label: '英寸', value: 'inch/min = mm/min ÷ 25.4'),
            ],
          ),
        ],
      ),
    );
  }
}

class JobTimeToolPage extends StatefulWidget {
  const JobTimeToolPage({super.key});
  @override
  State<JobTimeToolPage> createState() => _JobTimeToolPageState();
}

class _JobTimeToolPageState extends State<JobTimeToolPage> {
  double _draw = 1200;
  double _travel = 300;
  double _drawFeed = 1500;
  double _jogFeed = 3000;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '作业时长估算',
      subtitle: '按走笔/空走距离估算分钟',
      icon: Icons.timer_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '在没有实时发送作业时，按走笔、空走长度与进给速度快速估算作业耗时。',
            chips: [('估算', TsigTone.primary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '走笔长度',
                  value: _draw.clamp(0, 20000).toDouble(),
                  min: 0,
                  max: 20000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => _draw = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '空走长度',
                  value: _travel.clamp(0, 10000).toDouble(),
                  min: 0,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => _travel = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '走笔速度',
                  value: _drawFeed.clamp(100, 6000).toDouble(),
                  min: 100,
                  max: 6000,
                  divisions: 118,
                  format: (v) => '${v.toStringAsFixed(0)} mm/min',
                  onChanged: (v) => setState(() => _drawFeed = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '空走速度',
                  value: _jogFeed.clamp(500, 12000).toDouble(),
                  min: 500,
                  max: 12000,
                  divisions: 115,
                  format: (v) => '${v.toStringAsFixed(0)} mm/min',
                  onChanged: (v) => setState(() => _jogFeed = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '总时间',
                value: (_draw / _drawFeed * 60 + _travel / _jogFeed * 60).toStringAsFixed(1),
                unit: 's',
                icon: Icons.timer_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '分钟',
                value: ((_draw / _drawFeed * 60 + _travel / _jogFeed * 60) / 60).toStringAsFixed(2),
                unit: 'min',
                icon: Icons.schedule,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '空走占比',
                value: (_travel / _jogFeed / (_draw / _drawFeed + _travel / _jogFeed)).toStringAsFixed(3),
                unit: '',
                icon: Icons.pie_chart_outline,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: '公式', value: '走笔时间 = 距离 ÷ 速度 × 60'),
              TsigResultRow(label: '未计', value: '加减速、抬落笔延时与固件缓冲'),
            ],
          ),
        ],
      ),
    );
  }
}

class PaperWeightToolPage extends StatefulWidget {
  const PaperWeightToolPage({super.key});
  @override
  State<PaperWeightToolPage> createState() => _PaperWeightToolPageState();
}

class _PaperWeightToolPageState extends State<PaperWeightToolPage> {
  double _w = 210;
  double _h = 297;
  double _gsm = 80;
  double _sheets = 100;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '纸张克重',
      subtitle: '纸张面积 × 克重 = 单张重量',
      icon: Icons.scale_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '计算单张纸或整叠纸的重量，方便选择纸张与快递打包估算。',
            chips: [('纸张', TsigTone.secondary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '纸张宽',
                  value: _w.clamp(10, 1500).toDouble(),
                  min: 10,
                  max: 1500,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _w = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '纸张高',
                  value: _h.clamp(10, 1500).toDouble(),
                  min: 10,
                  max: 1500,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _h = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '克重',
                  value: _gsm.clamp(40, 400).toDouble(),
                  min: 40,
                  max: 400,
                  divisions: 72,
                  format: (v) => '${v.toStringAsFixed(0)} g/m²',
                  onChanged: (v) => setState(() => _gsm = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '张数',
                  value: _sheets.clamp(1, 2000).toDouble(),
                  min: 1,
                  max: 2000,
                  divisions: 199,
                  format: (v) => '${v.toStringAsFixed(0)} 张',
                  onChanged: (v) => setState(() => _sheets = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '单张重量',
                value: (_w * _h / 1000000 * _gsm).toStringAsFixed(2),
                unit: 'g',
                icon: Icons.scale_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总重量',
                value: (_w * _h / 1000000 * _gsm * _sheets).toStringAsFixed(1),
                unit: 'g',
                icon: Icons.inventory_2_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '总重量(kg)',
                value: (_w * _h / 1000000 * _gsm * _sheets / 1000).toStringAsFixed(3),
                unit: 'kg',
                icon: Icons.inventory_2_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: '公式', value: '重量(g) = 宽(m) × 高(m) × 克重(g/m²)'),
              TsigResultRow(label: '例', value: 'A4 80g 单张约 5 g'),
            ],
          ),
        ],
      ),
    );
  }
}

class LineWidthToolPage extends StatefulWidget {
  const LineWidthToolPage({super.key});
  @override
  State<LineWidthToolPage> createState() => _LineWidthToolPageState();
}

class _LineWidthToolPageState extends State<LineWidthToolPage> {
  double _content = 174;
  double _size = 12;
  double _spacing = 0;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '每行字数估算',
      subtitle: '页面可写宽度 ÷ 平均字宽',
      icon: Icons.wrap_text,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '输入页面可写宽度、字号与字距，估算一行大约可排多少个汉字，便于选择字号。',
            chips: [('排版', TsigTone.tertiary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '可写宽度',
                  value: _content.clamp(10, 1000).toDouble(),
                  min: 10,
                  max: 1000,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => _content = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '字号',
                  value: _size.clamp(3, 60).toDouble(),
                  min: 3,
                  max: 60,
                  divisions: 57,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _size = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '字距',
                  value: _spacing.clamp(-2, 10).toDouble(),
                  min: -2,
                  max: 10,
                  divisions: 60,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _spacing = v),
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
                value: (_content / (_size + _spacing)).toStringAsFixed(1),
                unit: '字',
                icon: Icons.wrap_text,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '每行字数(取整)',
                value: ((_content / (_size + _spacing)).floor()).toStringAsFixed(0),
                unit: '字',
                icon: Icons.format_list_numbered,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '10行容量',
                value: ((_content / (_size + _spacing)).floor() * 10).toStringAsFixed(0),
                unit: '字',
                icon: Icons.notes,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: '估算', value: '按等宽汉字方块估算'),
              TsigResultRow(label: '西文', value: '西文字符宽度较窄，实际会更多'),
            ],
          ),
        ],
      ),
    );
  }
}

class LinesPageToolPage extends StatefulWidget {
  const LinesPageToolPage({super.key});
  @override
  State<LinesPageToolPage> createState() => _LinesPageToolPageState();
}

class _LinesPageToolPageState extends State<LinesPageToolPage> {
  double _ph = 297;
  double _m = 40;
  double _size = 12;
  double _ls = 3;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '每页行数',
      subtitle: '页面可写高度 ÷ 行高',
      icon: Icons.view_agenda_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '根据页面高度、上下边距、字号与行距估算一页可排的行数。',
            chips: [('排版', TsigTone.primary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '页面高度',
                  value: _ph.clamp(20, 1500).toDouble(),
                  min: 20,
                  max: 1500,
                  divisions: 120,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => _ph = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '上下边距合计',
                  value: _m.clamp(0, 300).toDouble(),
                  min: 0,
                  max: 300,
                  divisions: 120,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => _m = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '字号',
                  value: _size.clamp(3, 60).toDouble(),
                  min: 3,
                  max: 60,
                  divisions: 57,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _size = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '行距',
                  value: _ls.clamp(0, 30).toDouble(),
                  min: 0,
                  max: 30,
                  divisions: 60,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _ls = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '每页行数',
                value: (((_ph - _m) / (_size + _ls)).floor()).toStringAsFixed(0),
                unit: '行',
                icon: Icons.view_agenda_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '行高',
                value: (_size + _ls).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.height,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '可写高度',
                value: (_ph - _m).toStringAsFixed(0),
                unit: 'mm',
                icon: Icons.vertical_align_center,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: '公式', value: '行数 = floor(可写高度 ÷ (字号 + 行距))'),
              TsigResultRow(label: '注意', value: '首行与末行可能因对齐微调'),
            ],
          ),
        ],
      ),
    );
  }
}

class PagesEstimateToolPage extends StatefulWidget {
  const PagesEstimateToolPage({super.key});
  @override
  State<PagesEstimateToolPage> createState() => _PagesEstimateToolPageState();
}

class _PagesEstimateToolPageState extends State<PagesEstimateToolPage> {
  double _chars = 500;
  double _perLine = 20;
  double _linesPerPage = 20;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '页数估算',
      subtitle: '按行数与文本长度估算页数',
      icon: Icons.menu_book_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '快速估算一段文字在当前字号与页面设置下大约需要多少页。',
            chips: [('排版', TsigTone.secondary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '字符数',
                  value: _chars.clamp(1, 50000).toDouble(),
                  min: 1,
                  max: 50000,
                  divisions: 400,
                  format: (v) => '${v.toStringAsFixed(0)} 字',
                  onChanged: (v) => setState(() => _chars = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每行字数',
                  value: _perLine.clamp(1, 200).toDouble(),
                  min: 1,
                  max: 200,
                  divisions: 199,
                  format: (v) => '${v.toStringAsFixed(0)} 字',
                  onChanged: (v) => setState(() => _perLine = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每页行数',
                  value: _linesPerPage.clamp(1, 200).toDouble(),
                  min: 1,
                  max: 200,
                  divisions: 199,
                  format: (v) => '${v.toStringAsFixed(0)} 行',
                  onChanged: (v) => setState(() => _linesPerPage = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '总行数',
                value: ((_chars / _perLine).ceil()).toStringAsFixed(0),
                unit: '行',
                icon: Icons.format_list_numbered,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '页数',
                value: (((_chars / _perLine).ceil() / _linesPerPage).ceil()).toStringAsFixed(0),
                unit: '页',
                icon: Icons.menu_book_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '末页行数',
                value: (((_chars / _perLine).ceil() % _linesPerPage)).toStringAsFixed(0),
                unit: '行',
                icon: Icons.last_page_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: '公式', value: '行数 = ceil(字符数 ÷ 每行字数)'),
              TsigResultRow(label: '页数', value: 'ceil(行数 ÷ 每页行数)'),
            ],
          ),
        ],
      ),
    );
  }
}

class ScaleFitToolPage extends StatefulWidget {
  const ScaleFitToolPage({super.key});
  @override
  State<ScaleFitToolPage> createState() => _ScaleFitToolPageState();
}

class _ScaleFitToolPageState extends State<ScaleFitToolPage> {
  double _cw = 100;
  double _ch = 50;
  double _pw = 174;
  double _ph = 250;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '缩放适配',
      subtitle: '把内容缩放到指定纸张',
      icon: Icons.aspect_ratio,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '计算页面尺寸变化时的缩放比例，保持内容完整落在纸张可写区域内。',
            chips: [('排版', TsigTone.tertiary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '内容宽',
                  value: _cw.clamp(1, 1000).toDouble(),
                  min: 1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _cw = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '内容高',
                  value: _ch.clamp(1, 1000).toDouble(),
                  min: 1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _ch = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '可写宽',
                  value: _pw.clamp(10, 1500).toDouble(),
                  min: 10,
                  max: 1500,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _pw = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '可写高',
                  value: _ph.clamp(10, 1500).toDouble(),
                  min: 10,
                  max: 1500,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _ph = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '宽度比例',
                value: (_pw / _cw * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.aspect_ratio,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '高度比例',
                value: (_ph / _ch * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.height,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '等比比例',
                value: (min_fn(_pw / _cw, _ph / _ch) * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.fit_screen,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: '建议', value: '保持比例时取宽高比例的较小值'),
              TsigResultRow(label: '换算', value: '目标字号 = 原字号 × 比例'),
            ],
          ),
        ],
      ),
    );
  }
}

class RotateFitToolPage extends StatefulWidget {
  const RotateFitToolPage({super.key});
  @override
  State<RotateFitToolPage> createState() => _RotateFitToolPageState();
}

class _RotateFitToolPageState extends State<RotateFitToolPage> {
  double _cw = 200;
  double _ch = 100;
  double _pw = 174;
  double _ph = 250;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '旋转适配',
      subtitle: '90° 旋转后是否适配页面',
      icon: Icons.rotate_90_degrees_cw,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '判断内容旋转 90 度后能否放入当前可写区域，并给出缩放比例。',
            chips: [('排版', TsigTone.primary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '内容宽',
                  value: _cw.clamp(1, 1000).toDouble(),
                  min: 1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _cw = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '内容高',
                  value: _ch.clamp(1, 1000).toDouble(),
                  min: 1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _ch = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '可写宽',
                  value: _pw.clamp(10, 1500).toDouble(),
                  min: 10,
                  max: 1500,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _pw = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '可写高',
                  value: _ph.clamp(10, 1500).toDouble(),
                  min: 10,
                  max: 1500,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _ph = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '不旋转比例',
                value: (min_fn(_pw / _cw, _ph / _ch)).toStringAsFixed(2),
                unit: '×',
                icon: Icons.crop_portrait,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '旋转 90° 比例',
                value: (min_fn(_pw / _ch, _ph / _cw)).toStringAsFixed(2),
                unit: '×',
                icon: Icons.rotate_90_degrees_cw,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '是否更适合旋转',
                value: (min_fn(_pw / _ch, _ph / _cw) > min_fn(_pw / _cw, _ph / _ch) ? 1 : 0).toStringAsFixed(0),
                unit: '',
                icon: Icons.compare,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: '判断', value: '旋转后比例更大就用旋转'),
              TsigResultRow(label: '说明', value: '1 表示更适合旋转，0 表示原方向更好'),
            ],
          ),
        ],
      ),
    );
  }
}

class BaudTimeToolPage extends StatefulWidget {
  const BaudTimeToolPage({super.key});
  @override
  State<BaudTimeToolPage> createState() => _BaudTimeToolPageState();
}

class _BaudTimeToolPageState extends State<BaudTimeToolPage> {
  double _bytes = 64;
  double _baud = 115200;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '串口传输时间',
      subtitle: '波特率与数据量估算传输耗时',
      icon: Icons.cable_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '按 8N1（每字节 10 bit）估算作业文本通过串口发送所需时间，含 10%/20% 协议余量。',
            chips: [('机器', TsigTone.secondary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '数据量',
                  value: _bytes.clamp(1, 10240).toDouble(),
                  min: 1,
                  max: 10240,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} KB',
                  onChanged: (v) => setState(() => _bytes = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '波特率',
                  value: _baud.clamp(9600, 921600).toDouble(),
                  min: 9600,
                  max: 921600,
                  divisions: 96,
                  format: (v) => '${v.toStringAsFixed(0)} bps',
                  onChanged: (v) => setState(() => _baud = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '原始时间',
                value: (_bytes * 1024 * 10 / _baud).toStringAsFixed(1),
                unit: 's',
                icon: Icons.timer_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '含 20% 余量',
                value: (_bytes * 1024 * 10 / _baud * 1.2).toStringAsFixed(1),
                unit: 's',
                icon: Icons.timer_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '有效速率',
                value: (_baud / 10 / 1024).toStringAsFixed(2),
                unit: 'KB/s',
                icon: Icons.speed,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: '串口帧', value: '8 数据位 + 1 起始 + 1 停止 = 10 bit/字节'),
              TsigResultRow(label: '实际叠加', value: '固件处理、ACK 等待与重发'),
            ],
          ),
        ],
      ),
    );
  }
}

class CharBudgetToolPage extends StatefulWidget {
  const CharBudgetToolPage({super.key});
  @override
  State<CharBudgetToolPage> createState() => _CharBudgetToolPageState();
}

class _CharBudgetToolPageState extends State<CharBudgetToolPage> {
  double _len = 28;
  double _budget = 127;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '字符计数预算',
      subtitle: 'GRBL 127 字节发送窗口',
      icon: Icons.memory,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '计算一行命令占用的 RX 缓冲字节数，以及 127 字节预算还能容纳多少行。',
            chips: [('GRBL', TsigTone.primary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '单行字符数',
                  value: _len.clamp(5, 120).toDouble(),
                  min: 5,
                  max: 120,
                  divisions: 115,
                  format: (v) => '${v.toStringAsFixed(0)} 字符',
                  onChanged: (v) => setState(() => _len = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '可用预算',
                  value: _budget.clamp(8, 256).toDouble(),
                  min: 8,
                  max: 256,
                  divisions: 124,
                  format: (v) => '${v.toStringAsFixed(0)} 字节',
                  onChanged: (v) => setState(() => _budget = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '单行占用',
                value: (_len + 1).toStringAsFixed(0),
                unit: 'B',
                icon: Icons.data_usage,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '可容纳行数',
                value: (_budget ~/ (_len + 1)).toStringAsFixed(0),
                unit: '行',
                icon: Icons.format_list_numbered,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '剩余预算',
                value: (_budget % (_len + 1)).toStringAsFixed(0),
                unit: 'B',
                icon: Icons.memory,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: 'GRBL 缓冲', value: '128 字节 RX，其中 1 字节保留'),
              TsigResultRow(label: '换行符', value: '每行 +1 字节计入预算'),
            ],
          ),
        ],
      ),
    );
  }
}

class DwellOverheadToolPage extends StatefulWidget {
  const DwellOverheadToolPage({super.key});
  @override
  State<DwellOverheadToolPage> createState() => _DwellOverheadToolPageState();
}

class _DwellOverheadToolPageState extends State<DwellOverheadToolPage> {
  double _strokes = 800;
  double _down = 200;
  double _up = 200;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '抬落笔延时开销',
      subtitle: '作业总延时与每百笔耗时',
      icon: Icons.hourglass_bottom,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '评估舵机/步进抬落笔延时对大幅面或手写字体作业的总耗时影响。',
            chips: [('笔控', TsigTone.primary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '笔画数',
                  value: _strokes.clamp(1, 50000).toDouble(),
                  min: 1,
                  max: 50000,
                  divisions: 500,
                  format: (v) => '${v.toStringAsFixed(0)} 笔',
                  onChanged: (v) => setState(() => _strokes = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '落笔延时',
                  value: _down.clamp(0, 1000).toDouble(),
                  min: 0,
                  max: 1000,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(0)} ms',
                  onChanged: (v) => setState(() => _down = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '抬笔延时',
                  value: _up.clamp(0, 1000).toDouble(),
                  min: 0,
                  max: 1000,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(0)} ms',
                  onChanged: (v) => setState(() => _up = v),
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
                value: ((_down + _up) * _strokes / 1000).toStringAsFixed(1),
                unit: 's',
                icon: Icons.hourglass_bottom,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '每百笔',
                value: ((_down + _up) * 100 / 1000).toStringAsFixed(1),
                unit: 's',
                icon: Icons.timer_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '占比(按600s作业)',
                value: ((_down + _up) * _strokes / 1000 / 600 * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.pie_chart_outline,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: 'GRBL G4 单位', value: '秒'),
              TsigResultRow(label: 'Marlin G4 单位', value: '毫秒'),
            ],
          ),
        ],
      ),
    );
  }
}

class SpeedOverrunToolPage extends StatefulWidget {
  const SpeedOverrunToolPage({super.key});
  @override
  State<SpeedOverrunToolPage> createState() => _SpeedOverrunToolPageState();
}

class _SpeedOverrunToolPageState extends State<SpeedOverrunToolPage> {
  double _dist = 300;
  double _feed = 3000;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '空走速度安全',
      subtitle: '空走距离与进给速度的关系',
      icon: Icons.speed,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '检查当前空走速度与距离的粗略耗时，提醒长距离高速空走可能超出结构稳定性。',
            chips: [('机器', TsigTone.secondary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '空走距离',
                  value: _dist.clamp(1, 3000).toDouble(),
                  min: 1,
                  max: 3000,
                  divisions: 300,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => _dist = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '空走速度',
                  value: _feed.clamp(100, 12000).toDouble(),
                  min: 100,
                  max: 12000,
                  divisions: 119,
                  format: (v) => '${v.toStringAsFixed(0)} mm/min',
                  onChanged: (v) => setState(() => _feed = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '空走耗时',
                value: (_dist / _feed * 60).toStringAsFixed(2),
                unit: 's',
                icon: Icons.timer_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '等效 mm/s',
                value: (_feed / 60).toStringAsFixed(1),
                unit: 'mm/s',
                icon: Icons.speed,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '400 mm 用时',
                value: (400 / _feed * 60).toStringAsFixed(2),
                unit: 's',
                icon: Icons.straighten,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: '建议', value: '大幅面空走速度先从 3000–6000 mm/min 试起'),
              TsigResultRow(label: '限制', value: '实际受固件最大加速度与机械刚性影响'),
            ],
          ),
        ],
      ),
    );
  }
}

class PenDelayImpactToolPage extends StatefulWidget {
  const PenDelayImpactToolPage({super.key});
  @override
  State<PenDelayImpactToolPage> createState() => _PenDelayImpactToolPageState();
}

class _PenDelayImpactToolPageState extends State<PenDelayImpactToolPage> {
  double _strokes = 1200;
  double _delay = 80;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '笔锋延时影响',
      subtitle: '延时对书写节奏的估算',
      icon: Icons.edit_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '估算抬落笔暂停对整篇作品节奏的影响，帮助寻找既清晰又流畅的延时值。',
            chips: [('笔控', TsigTone.tertiary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '笔画数',
                  value: _strokes.clamp(1, 50000).toDouble(),
                  min: 1,
                  max: 50000,
                  divisions: 500,
                  format: (v) => '${v.toStringAsFixed(0)} 笔',
                  onChanged: (v) => setState(() => _strokes = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '单次抬/落延时',
                  value: _delay.clamp(0, 500).toDouble(),
                  min: 0,
                  max: 500,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(0)} ms',
                  onChanged: (v) => setState(() => _delay = v),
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
                value: (_strokes * _delay * 2 / 1000).toStringAsFixed(1),
                unit: 's',
                icon: Icons.hourglass_bottom,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '每分钟笔数(含延时)',
                value: (_strokes / (_strokes * _delay * 2 / 1000 / 60 + 1)).toStringAsFixed(1),
                unit: '笔/min',
                icon: Icons.speed,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '每 100 笔延时',
                value: (100 * _delay * 2 / 1000).toStringAsFixed(2),
                unit: 's',
                icon: Icons.timer_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: '建议', value: '墨量足时可把延时降到 50–80 ms'),
              TsigResultRow(label: '过短', value: '可能出现起笔不实与断墨'),
            ],
          ),
        ],
      ),
    );
  }
}

class PaperMarginToolPage extends StatefulWidget {
  const PaperMarginToolPage({super.key});
  @override
  State<PaperMarginToolPage> createState() => _PaperMarginToolPageState();
}

class _PaperMarginToolPageState extends State<PaperMarginToolPage> {
  double _w = 210;
  double _h = 297;
  double _mx = 36;
  double _my = 40;
  double _cols = 1;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '可写区域',
      subtitle: '页面尺寸减去边距',
      icon: Icons.crop_free,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '计算给定页面、四边边距与分栏情况下的实际可写宽度与高度。',
            chips: [('页面', TsigTone.primary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '页面宽',
                  value: _w.clamp(10, 1500).toDouble(),
                  min: 10,
                  max: 1500,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => _w = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '页面高',
                  value: _h.clamp(10, 1500).toDouble(),
                  min: 10,
                  max: 1500,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => _h = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '左右边距合计',
                  value: _mx.clamp(0, 300).toDouble(),
                  min: 0,
                  max: 300,
                  divisions: 120,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => _mx = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '上下边距合计',
                  value: _my.clamp(0, 300).toDouble(),
                  min: 0,
                  max: 300,
                  divisions: 120,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => _my = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '分栏数',
                  value: _cols.clamp(1, 4).toDouble(),
                  min: 1,
                  max: 4,
                  divisions: 3,
                  format: (v) => '${v.toStringAsFixed(0)} 栏',
                  onChanged: (v) => setState(() => _cols = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '可写宽',
                value: (_w - _mx).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.swap_horiz,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '可写高',
                value: (_h - _my).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.swap_vert,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '单栏宽',
                value: ((_w - _mx) / _cols - (_cols - 1) * 8 / _cols).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.view_column_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: '栏距', value: '示例按 8 mm 栏距估算'),
              TsigResultRow(label: '边距', value: '建议保留至少 10 mm 握持边'),
            ],
          ),
        ],
      ),
    );
  }
}

class ArcLengthToolPage extends StatefulWidget {
  const ArcLengthToolPage({super.key});
  @override
  State<ArcLengthToolPage> createState() => _ArcLengthToolPageState();
}

class _ArcLengthToolPageState extends State<ArcLengthToolPage> {
  double _r = 20;
  double _deg = 90;
  double _feed = 1500;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '圆弧长度',
      subtitle: 'G2/G3 圆弧路径长度估算',
      icon: Icons.architecture,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '按圆弧半径与圆心角估算 G2/G3 路径长度和走笔时间。',
            chips: [('G-code', TsigTone.secondary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '半径',
                  value: _r.clamp(0.1, 500).toDouble(),
                  min: 0.1,
                  max: 500,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _r = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '圆心角',
                  value: _deg.clamp(1, 360).toDouble(),
                  min: 1,
                  max: 360,
                  divisions: 359,
                  format: (v) => '${v.toStringAsFixed(0)} 度',
                  onChanged: (v) => setState(() => _deg = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '进给速度',
                  value: _feed.clamp(60, 6000).toDouble(),
                  min: 60,
                  max: 6000,
                  divisions: 99,
                  format: (v) => '${v.toStringAsFixed(0)} mm/min',
                  onChanged: (v) => setState(() => _feed = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '弧长',
                value: (_r * _deg * 3.14159265 / 180).toStringAsFixed(2),
                unit: 'mm',
                icon: Icons.architecture,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '走笔时间',
                value: (_r * _deg * 3.14159265 / 180 / _feed * 60).toStringAsFixed(2),
                unit: 's',
                icon: Icons.timer_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '弦长',
                value: (2 * _r * sin_fn(_deg * 3.14159265 / 360)).toStringAsFixed(2),
                unit: 'mm',
                icon: Icons.straighten,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: '公式', value: '弧长 = r × θ(弧度)'),
              TsigResultRow(label: '弦长', value: '2r × sin(θ/2)'),
            ],
          ),
        ],
      ),
    );
  }
}

class FeedPerToothToolPage extends StatefulWidget {
  const FeedPerToothToolPage({super.key});
  @override
  State<FeedPerToothToolPage> createState() => _FeedPerToothToolPageState();
}

class _FeedPerToothToolPageState extends State<FeedPerToothToolPage> {
  double _feed = 1500;
  double _spm = 80;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '脉冲周期',
      subtitle: '每步耗时与步进频率',
      icon: Icons.graphic_eq,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '根据进给速度与 steps/mm 估算步进脉冲频率，检查是否超过驱动上限。',
            chips: [('步进', TsigTone.tertiary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '进给速度',
                  value: _feed.clamp(60, 12000).toDouble(),
                  min: 60,
                  max: 12000,
                  divisions: 119,
                  format: (v) => '${v.toStringAsFixed(0)} mm/min',
                  onChanged: (v) => setState(() => _feed = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: 'steps/mm',
                  value: _spm.clamp(20, 400).toDouble(),
                  min: 20,
                  max: 400,
                  divisions: 76,
                  format: (v) => '${v.toStringAsFixed(0)} steps/mm',
                  onChanged: (v) => setState(() => _spm = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '步频',
                value: (_feed / 60 * _spm).toStringAsFixed(1),
                unit: 'Hz',
                icon: Icons.graphic_eq,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '每步时间',
                value: (1000 / (_feed / 60 * _spm)).toStringAsFixed(3),
                unit: 'ms',
                icon: Icons.timer_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '1000Hz 上限速度',
                value: (1000 / _spm * 60).toStringAsFixed(1),
                unit: 'mm/min',
                icon: Icons.speed,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: '经验上限', value: '多数 GRBL 步进可到 1000–4000 Hz'),
              TsigResultRow(label: '注意', value: '细分越高步频越高'),
            ],
          ),
        ],
      ),
    );
  }
}

class VacuumFitToolPage extends StatefulWidget {
  const VacuumFitToolPage({super.key});
  @override
  State<VacuumFitToolPage> createState() => _VacuumFitToolPageState();
}

class _VacuumFitToolPageState extends State<VacuumFitToolPage> {
  double _w = 210;
  double _h = 297;
  double _cw = 180;
  double _ch = 240;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '版面留白',
      subtitle: '估算页面留白百分比',
      icon: Icons.space_dashboard_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '计算内容面积约占可写区域的比例，辅助判断版面呼吸感。',
            chips: [('版面', TsigTone.primary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '页面宽',
                  value: _w.clamp(10, 1500).toDouble(),
                  min: 10,
                  max: 1500,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => _w = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '页面高',
                  value: _h.clamp(10, 1500).toDouble(),
                  min: 10,
                  max: 1500,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => _h = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '内容总宽',
                  value: _cw.clamp(1, 1500).toDouble(),
                  min: 1,
                  max: 1500,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => _cw = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '内容总高',
                  value: _ch.clamp(1, 1500).toDouble(),
                  min: 1,
                  max: 1500,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => _ch = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '页面面积',
                value: (_w * _h / 100).toStringAsFixed(1),
                unit: 'cm²',
                icon: Icons.crop_square,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '内容面积',
                value: (_cw * _ch / 100).toStringAsFixed(1),
                unit: 'cm²',
                icon: Icons.crop_din,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '留白比例',
                value: ((1 - (_cw * _ch) / (_w * _h)) * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.space_bar,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: '经验', value: '留白 40–70% 通常更透气'),
              TsigResultRow(label: '注意', value: '内容超出页面时留白为负'),
            ],
          ),
        ],
      ),
    );
  }
}

class GcodeBytesToolPage extends StatefulWidget {
  const GcodeBytesToolPage({super.key});
  @override
  State<GcodeBytesToolPage> createState() => _GcodeBytesToolPageState();
}

class _GcodeBytesToolPageState extends State<GcodeBytesToolPage> {
  double _lines = 35000;
  double _avg = 28;
  double _ratio = 35;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: 'G-code 体积估算',
      subtitle: '行数与平均行长估算作业大小',
      icon: Icons.data_usage,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '按行数与平均字符数估算文本 G-code 大小，并对比压缩后体积。',
            chips: [('G-code', TsigTone.secondary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '命令行数',
                  value: _lines.clamp(100, 500000).toDouble(),
                  min: 100,
                  max: 500000,
                  divisions: 500,
                  format: (v) => '${v.toStringAsFixed(0)} 行',
                  onChanged: (v) => setState(() => _lines = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '平均行长',
                  value: _avg.clamp(8, 120).toDouble(),
                  min: 8,
                  max: 120,
                  divisions: 112,
                  format: (v) => '${v.toStringAsFixed(0)} 字符',
                  onChanged: (v) => setState(() => _avg = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '压缩后比例',
                  value: _ratio.clamp(5, 100).toDouble(),
                  min: 5,
                  max: 100,
                  divisions: 95,
                  format: (v) => '${v.toStringAsFixed(0)} %',
                  onChanged: (v) => setState(() => _ratio = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(
                label: '文本体积',
                value: (_lines * (_avg + 1) / 1024).toStringAsFixed(1),
                unit: 'KB',
                icon: Icons.data_usage,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '压缩后',
                value: (_lines * (_avg + 1) / 1024 * _ratio / 100).toStringAsFixed(1),
                unit: 'KB',
                icon: Icons.archive_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '发送时间(115200)',
                value: (_lines * (_avg + 1) * 10 / 115200).toStringAsFixed(1),
                unit: 's',
                icon: Icons.timer_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: '估算', value: '体积约等于 行数 × (行长 + 1)'),
              TsigResultRow(label: '压缩', value: 'TSIG-OFF 可配合 zlib / CRC32'),
            ],
          ),
        ],
      ),
    );
  }
}

class PageAreaToolPage extends StatefulWidget {
  const PageAreaToolPage({super.key});
  @override
  State<PageAreaToolPage> createState() => _PageAreaToolPageState();
}

class _PageAreaToolPageState extends State<PageAreaToolPage> {
  double _w = 148;
  double _h = 210;

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '页面面积与开本',
      subtitle: '计算页面面积、比例与面积占比',
      icon: Icons.crop_square,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(
            text: '计算任意宽高页面的面积、宽高比与相对 A4 的面积倍数。',
            chips: [('页面', TsigTone.tertiary)],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数后即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '页面宽',
                  value: _w.clamp(5, 1500).toDouble(),
                  min: 5,
                  max: 1500,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _w = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '页面高',
                  value: _h.clamp(5, 1500).toDouble(),
                  min: 5,
                  max: 1500,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _h = v),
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
                value: (_w * _h / 100).toStringAsFixed(1),
                unit: 'cm²',
                icon: Icons.crop_square,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '宽高比',
                value: (_w / _h).toStringAsFixed(3),
                unit: '',
                icon: Icons.aspect_ratio,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '相对 A4',
                value: (_w * _h / (210 * 297)).toStringAsFixed(2),
                unit: '×',
                icon: Icons.compare_arrows,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '计算口径',
            rows: [
              TsigResultRow(label: 'A4', value: '210 × 297 mm = 623.7 cm²'),
              TsigResultRow(label: '开本', value: '长边对折一次约为对开尺寸'),
            ],
          ),
        ],
      ),
    );
  }
}

class UnitsRefToolPage extends StatelessWidget {
  const UnitsRefToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '长度单位参考',
      subtitle: 'mm / inch / pt / px 常用换算表',
      icon: Icons.straighten,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '常用长度单位的定义与换算，便于在字库、排版与机器设置间切换。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['单位', '换算', '说明'],
            rows: const [
              ['1 mm', '0.03937 in', '毫米，机器与排版默认'],
              ['1 inch', '25.4 mm', '英寸'],
              ['1 pt', '0.3528 mm', '印刷点 = 1/72 inch'],
              ['1 px @96dpi', '0.2646 mm', '屏幕像素'],
              ['1 cm', '10 mm', '厘米'],
              ['1 m', '1000 mm', '米'],
              ['1 µm', '0.001 mm', '微米'],
              ['1 thou', '0.0254 mm', '1/1000 inch'],
            ],
          ),
        ],
      ),
    );
  }
}

class GcodeSecurityRefToolPage extends StatelessWidget {
  const GcodeSecurityRefToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '安全命令参考',
      subtitle: '回原点、解锁与复位命令',
      icon: Icons.shield_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '涉及机器动作的命令会改变位置或状态，发送前确认机械安全与笔尖高度。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['命令', '作用', '风险提示'],
            rows: const [
              ['G28', '回机械原点', '需要限位开关；行程大'],
              ['G92 X0 Y0', '设当前为工作原点', '仅改坐标偏移，不移动'],
              ['G0 X0 Y0', '空走到工作原点', '会移动，确认路径无遮挡'],
              ['M5 / M3', '抬笔 / 落笔', '确认笔尖高度与纸张'],
              ['\\\$X', 'GRBL 解锁 Alarm', '先排除限位/急停原因'],
              ['0x18', 'GRBL 软复位', '可能丢坐标与缓冲'],
              ['! / ~', '暂停 / 继续', '不会丢坐标系'],
              ['M84 / M18', '解除电机', '步进可能因重力下落'],
            ],
          ),
        ],
      ),
    );
  }
}

class PenKindRefToolPage extends StatelessWidget {
  const PenKindRefToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '笔控类型参考',
      subtitle: 'Servo / Laser / Stepper / Fan / EBB',
      icon: Icons.edit_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '不同笔控类型的典型命令与适用场景。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['类型', '典型命令', '场景'],
            rows: const [
              ['GRBL Servo', 'M3 S{down} / M5', '带舵机抬笔的写字机'],
              ['GRBL Laser', 'M3 S{power} / M5', '激光模组，注意功率'],
              ['GRBL Stepper', 'G1 G90 Z{z} F{feed}', '丝杆/步进笔架'],
              ['GRBL Servo_bachin', 'M3 S{up}/{down}', '部分改版固件'],
              ['Marlin Servo', 'M280 P0 S{angle}', 'Marlin 主板舵机'],
              ['Marlin Stepper', 'G1 G90 Z{z}', 'Z 轴步进'],
              ['Marlin EStepper', 'G1 G90 E{e}', '挤出轴笔控'],
              ['Marlin Fan', 'M106 S{speed} / M107', '风扇/气泵抬笔'],
              ['EBB', 'SP,0/1,{delay}', 'AxiDraw / EiBotBoard'],
            ],
          ),
        ],
      ),
    );
  }
}

class BaudRefToolPage extends StatelessWidget {
  const BaudRefToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '串口参数参考',
      subtitle: '波特率、帧格式与建议',
      icon: Icons.cable_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '常见写字机主板串口参数与吞吐参考。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['参数', '常见值', '说明'],
            rows: const [
              ['波特率', '115200', 'GRBL / Marlin 默认'],
              ['高速', '230400 / 250000 / 921600', '需固件与模块一致'],
              ['数据位', '8', '8N1'],
              ['校验位', 'N', '无校验'],
              ['停止位', '1', '1 位停止'],
              ['流控', 'None', '软件字符计数或逐行 ACK'],
              ['TX/RX', '交叉连接', 'USB 转 TTL 注意'],
              ['GND', '必须共地', '避免通信漂移'],
            ],
          ),
        ],
      ),
    );
  }
}

class PaperDensityRefToolPage extends StatelessWidget {
  const PaperDensityRefToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '纸张克重参考',
      subtitle: '常见纸张克重与用途',
      icon: Icons.layers_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '为书写与打印选择合适克重的纸张。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['克重', '类型', '特点'],
            rows: const [
              ['45–60 g/m²', '薄页纸 / 草稿纸', '易透墨，适合大字'],
              ['70–80 g/m²', '普通复印纸', '通用'],
              ['100–120 g/m²', '绘图纸 / 信纸', '手感更厚'],
              ['160 g/m²', '卡纸', '需确认机器进纸'],
              ['200–250 g/m²', '卡纸 / 明信片', '挺括'],
              ['300 g/m²', '厚卡纸', '不适合小压轮'],
              ['宣纸', '书法用纸', '吸墨强，笔压需调整'],
            ],
          ),
        ],
      ),
    );
  }
}

class InkDryRefToolPage extends StatelessWidget {
  const InkDryRefToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '墨干时间参考',
      subtitle: '不同纸张与墨水的大致干燥时间',
      icon: Icons.water_drop_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '落笔延时与作业后等待时间的经验参考；实际受环境湿度与墨量影响。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['纸 / 墨', '表干', '建议'],
            rows: const [
              ['普通纸 + 中性笔', '1–3 s', '延时 50–100 ms'],
              ['绘图纸 + 钢笔', '5–15 s', '延时 100–200 ms'],
              ['卡纸 + 墨汁', '10–30 s', '避免立即叠放'],
              ['宣纸 + 墨汁', '5–20 s', '注意洇墨与笔压'],
              ['中性笔快速书写', '<1 s', '连续书写优先'],
              ['金墨 / 银墨', '15–60 s', '充分干燥后再移动'],
            ],
          ),
        ],
      ),
    );
  }
}

class PlotterFirmwareRefToolPage extends StatelessWidget {
  const PlotterFirmwareRefToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '固件命令速查',
      subtitle: 'GRBL / Marlin / EBB 常用查询',
      icon: Icons.memory,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '握手与状态查询命令速查。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['固件', '握手', '状态/查询'],
            rows: const [
              ['GRBL', 'Grbl 横幅 + \\\$\\\$', '? 状态 / \\\$# 坐标 / \\\$G 模态'],
              ['Marlin', 'M115', 'M105 温度 / M114 位置'],
              ['K_AT', 'M115 (含 K_AT)', 'paper ready / Error:'],
              ['EBB', 'V / R', 'QS 查询 / XM 移动'],
              ['Raw', '自定义', '按机器配置'],
              ['Smoothieware', 'version / M115', 'get status'],
            ],
          ),
        ],
      ),
    );
  }
}

class FontVersionRefToolPage extends StatelessWidget {
  const FontVersionRefToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: 'gfont 版本对照',
      subtitle: 'v3–v8 与 enjoy 容器字段差异',
      icon: Icons.font_download_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: 'TSIG gfont 规范摘要；完整字段见 docs/whitepaper/gfont-format.md。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['版本', '头部', '新增字段'],
            rows: const [
              ['v3', '明文', '旧版头部'],
              ['v5', 'TEA-CBC 加密', '加密头 + ZIP 字形'],
              ['v6', 'TEA-CBC 加密', '本仓库样本版本'],
              ['v7', '加密', 'uuid 字段'],
              ['v8', '加密', '新版用户字库'],
              ['enjoy', '明文魔数 enjoy', '新版官方字库格式'],
            ],
          ),
        ],
      ),
    );
  }
}

class PenDelayRefToolPage extends StatelessWidget {
  const PenDelayRefToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '抬落笔延时参考',
      subtitle: '常见笔控延时经验值',
      icon: Icons.timer_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '延时取决于笔控类型、纸张与墨量，以下为起点参考。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['笔控', '落笔延时', '抬笔延时'],
            rows: const [
              ['GRBL Servo', '100–200 ms', '50–150 ms'],
              ['GRBL Laser', '0–20 ms', '0–20 ms'],
              ['GRBL Stepper', '50–150 ms', '50–150 ms'],
              ['Marlin Servo', '50–150 ms', '50–100 ms'],
              ['EBB', '0–100 ms', '0–100 ms'],
              ['Marking pen', '30–80 ms', '20–60 ms'],
            ],
          ),
        ],
      ),
    );
  }
}

class GlossaryRefToolPage extends StatelessWidget {
  const GlossaryRefToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '术语表',
      subtitle: 'TSIG 常用术语解释',
      icon: Icons.menu_book_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '阅读白皮书与工具界面时会遇到的术语。'),
          TsigSpace.vLg,
          TsigDataTable(
            columns: const ['术语', '解释'],
            rows: const [
              ['gfont', 'KDraw/奎享单线字库格式，TEA-CBC 加密头 + ZIP 字形'],
              ['tfont', 'TSIG 的随机访问轨迹字体'],
              ['字形', '一个 Unicode 码点对应的笔画集合'],
              ['笔画', '一次落笔到抬笔之间的连续折线'],
              ['空走', '抬笔状态下的快速移动'],
              ['笔控', '舵机/激光/步进/风扇/EBB 的抬落笔方式'],
              ['字符计数', 'GRBL 1.1 的 127 字节 RX 预算流控'],
              ['检查点', '流式发送已确认到的行号/字节偏移'],
              ['TSIG-OFF', 'TSIG 二进制帧扩展协议'],
              ['MD3E', 'Material Design 3 Expressive'],
            ],
          ),
        ],
      ),
    );
  }
}

class PreJobSafetyToolPage extends StatefulWidget {
  const PreJobSafetyToolPage({super.key});
  @override
  State<PreJobSafetyToolPage> createState() => _PreJobSafetyToolPageState();
}

class _PreJobSafetyToolPageState extends State<PreJobSafetyToolPage> {
  final Set<int> _done = <int>{};

  @override
  Widget build(BuildContext context) {
    final total = 8;
    return TsigToolScaffold(
      title: '作业前安全检查',
      subtitle: '开始书写前的机械与电气检查',
      icon: Icons.health_and_safety_outlined,
      tone: TsigTone.danger,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '每次开始真实机器作业前逐项确认，避免撞机、漏墨或断电。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / $total 项',
            trailing: TextButton(
              onPressed: () => setState(() => _done.clear()),
              child: const Text('重置'),
            ),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / total,
              trailing: '${(_done.length / total * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 8; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      _done.add(i);
                    } else {
                      _done.remove(i);
                    }
                  }),
                  title: Text(const ['确认机器行程内无遮挡物', '确认笔尖高度与纸张间隙合适', '确认原点与页面方向一致', '确认 USB / Wi-Fi 连接稳定', '确认急停或断电方式可立即使用', '确认作业速度适合当前纸张', '确认笔控测试抬落笔正常', '确认纸张固定不会移位'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class PenSetupToolPage extends StatefulWidget {
  const PenSetupToolPage({super.key});
  @override
  State<PenSetupToolPage> createState() => _PenSetupToolPageState();
}

class _PenSetupToolPageState extends State<PenSetupToolPage> {
  final Set<int> _done = <int>{};

  @override
  Widget build(BuildContext context) {
    final total = 8;
    return TsigToolScaffold(
      title: '笔控调节清单',
      subtitle: '调整笔架与延时',
      icon: Icons.edit_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '安装新笔或更换纸张后，按此清单调节笔控。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / $total 项',
            trailing: TextButton(
              onPressed: () => setState(() => _done.clear()),
              child: const Text('重置'),
            ),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / total,
              trailing: '${(_done.length / total * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 8; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      _done.add(i);
                    } else {
                      _done.remove(i);
                    }
                  }),
                  title: Text(const ['笔尖垂直且不晃动', '抬笔时笔尖离纸 1–3 mm', '落笔时笔尖轻触纸面不过压', '落笔延时足够形成清晰起笔', '抬笔延时足够避免拖线', '步进 Z 轴限位与方向正确', '舵机角度无顶死与抖动', '连续 20 次抬落笔无偏差'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class FontQaToolPage extends StatefulWidget {
  const FontQaToolPage({super.key});
  @override
  State<FontQaToolPage> createState() => _FontQaToolPageState();
}

class _FontQaToolPageState extends State<FontQaToolPage> {
  final Set<int> _done = <int>{};

  @override
  Widget build(BuildContext context) {
    final total = 8;
    return TsigToolScaffold(
      title: '字库上线检查',
      subtitle: '导入新字库后的质量核对',
      icon: Icons.fact_check_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '在正式使用新字库前检查覆盖、字形与版权信息。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / $total 项',
            trailing: TextButton(
              onPressed: () => setState(() => _done.clear()),
              child: const Text('重置'),
            ),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / total,
              trailing: '${(_done.length / total * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 8; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      _done.add(i);
                    } else {
                      _done.remove(i);
                    }
                  }),
                  title: Text(const ['字体名称 / 作者 / 描述正确', '当前文本缺字率可接受', '常用标点与数字完整', '随机抽取 20 字笔画正常', '贝塞尔/折线无异常跳点', '字号缩放后比例自然', '字库版权与授权明确', '已备份原始 gfont 文件'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class JobRecoveryToolPage extends StatefulWidget {
  const JobRecoveryToolPage({super.key});
  @override
  State<JobRecoveryToolPage> createState() => _JobRecoveryToolPageState();
}

class _JobRecoveryToolPageState extends State<JobRecoveryToolPage> {
  final Set<int> _done = <int>{};

  @override
  Widget build(BuildContext context) {
    final total = 8;
    return TsigToolScaffold(
      title: '断点恢复检查',
      subtitle: '作业中断后的恢复步骤',
      icon: Icons.restore_page_outlined,
      tone: TsigTone.warning,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '遇到断线、ALARM 或暂停后，按此顺序恢复作业。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / $total 项',
            trailing: TextButton(
              onPressed: () => setState(() => _done.clear()),
              child: const Text('重置'),
            ),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / total,
              trailing: '${(_done.length / total * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 8; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      _done.add(i);
                    } else {
                      _done.remove(i);
                    }
                  }),
                  title: Text(const ['记录已确认行号 / 检查点', '抬起笔并确认当前位置', '排除限位 / 缺纸 / 串口错误', '重新连接并完成握手', '必要时发送 \\\$X 解锁 Alarm', '核对坐标与原点', '从检查点或关键帧继续发送', '观察前 20 行无异常后再离开'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class OfflineUploadToolPage extends StatefulWidget {
  const OfflineUploadToolPage({super.key});
  @override
  State<OfflineUploadToolPage> createState() => _OfflineUploadToolPageState();
}

class _OfflineUploadToolPageState extends State<OfflineUploadToolPage> {
  final Set<int> _done = <int>{};

  @override
  Widget build(BuildContext context) {
    final total = 8;
    return TsigToolScaffold(
      title: '脱机主板上传检查',
      subtitle: 'ESP / SD 主板脱机书写',
      icon: Icons.sd_storage_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '向支持脱机书写的 ESP 主板传输作业前的核对清单。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / $total 项',
            trailing: TextButton(
              onPressed: () => setState(() => _done.clear()),
              child: const Text('重置'),
            ),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / total,
              trailing: '${(_done.length / total * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 8; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      _done.add(i);
                    } else {
                      _done.remove(i);
                    }
                  }),
                  title: Text(const ['作业已分块并核对总字节数', '总 CRC32 已计算', '设备剩余存储空间足够', 'HELLO 协商支持上传', '作业名称与编号清晰', '上传完成后执行 JOB_END 校验', '启动 JOB_START 并观察状态', '确认主板脱机供电稳定'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class PenMaintenanceToolPage extends StatefulWidget {
  const PenMaintenanceToolPage({super.key});
  @override
  State<PenMaintenanceToolPage> createState() => _PenMaintenanceToolPageState();
}

class _PenMaintenanceToolPageState extends State<PenMaintenanceToolPage> {
  final Set<int> _done = <int>{};

  @override
  Widget build(BuildContext context) {
    final total = 8;
    return TsigToolScaffold(
      title: '笔与导轨维护',
      subtitle: '日常维护要点',
      icon: Icons.build_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '延长笔尖与导轨寿命，保持书写质量稳定。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / $total 项',
            trailing: TextButton(
              onPressed: () => setState(() => _done.clear()),
              child: const Text('重置'),
            ),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / total,
              trailing: '${(_done.length / total * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 8; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      _done.add(i);
                    } else {
                      _done.remove(i);
                    }
                  }),
                  title: Text(const ['清理导轨灰尘与纸屑', '检查同步带张力', '确认笔尖无明显磨损', '舵机螺丝无松动', '线缆无拉扯与卡滞', '定期涂抹少量润滑', '长期不用时抬笔断电', '记录上次维护日期'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class GiftPackagingToolPage extends StatefulWidget {
  const GiftPackagingToolPage({super.key});
  @override
  State<GiftPackagingToolPage> createState() => _GiftPackagingToolPageState();
}

class _GiftPackagingToolPageState extends State<GiftPackagingToolPage> {
  final Set<int> _done = <int>{};

  @override
  Widget build(BuildContext context) {
    final total = 8;
    return TsigToolScaffold(
      title: '作品包装检查',
      subtitle: '春联 / 卡片 / 奖状交付前',
      icon: Icons.redeem_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '书写作品交付或寄送前的包装清单。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / $total 项',
            trailing: TextButton(
              onPressed: () => setState(() => _done.clear()),
              child: const Text('重置'),
            ),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / total,
              trailing: '${(_done.length / total * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 8; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      _done.add(i);
                    } else {
                      _done.remove(i);
                    }
                  }),
                  title: Text(const ['墨迹完全干燥（金墨需更久）', '作品无折痕与污点', '落款与印章位置正确', '装入保护袋或卷筒', '附上作者 / 祝福说明', '快递盒内加硬纸板支撑', '确认收件地址与联系人', '拍照留存交付记录'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class CalibrationCheckToolPage extends StatefulWidget {
  const CalibrationCheckToolPage({super.key});
  @override
  State<CalibrationCheckToolPage> createState() => _CalibrationCheckToolPageState();
}

class _CalibrationCheckToolPageState extends State<CalibrationCheckToolPage> {
  final Set<int> _done = <int>{};

  @override
  Widget build(BuildContext context) {
    final total = 8;
    return TsigToolScaffold(
      title: '轴校准检查',
      subtitle: 'steps/mm 与方向核对',
      icon: Icons.tune,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '怀疑尺寸偏差或方向不对时的校准清单。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / $total 项',
            trailing: TextButton(
              onPressed: () => setState(() => _done.clear()),
              child: const Text('重置'),
            ),
            child: TsigProgressRow(
              label: '核对清单',
              value: _done.length / total,
              trailing: '${(_done.length / total * 100).toStringAsFixed(0)}%',
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 8; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      _done.add(i);
                    } else {
                      _done.remove(i);
                    }
                  }),
                  title: Text(const ['确认机器未设置反向/缩放', '发送 G0 X100 Y0 测实际位移', '记录偏差比例', '按公式更新 steps/mm', '重复测试确认误差 < 0.5%', '分别校准 X 与 Y', '校准后保存机器设置', '检查原点与限位逻辑'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

List<TsigToolEntry> buildGeneratedTools() {
  return [
    TsigToolEntry(
      id: 'gen-steps-distance',
      title: '步数 → 距离',
      subtitle: '步进脉冲换算移动距离',
      category: '计算工具',
      icon: Icons.straighten,
      tone: TsigTone.primary,
      keywords: const ['步数 → 距离', '步进脉冲换算移动距离', '把步进电机的脉冲数换算成毫米；常用于核对', 'G0', '实际位移与', 'steps/mm', '设置。'],
      builder: (_) => const StepsDistanceToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-distance-steps',
      title: '距离 → 步数',
      subtitle: 'mm 换算为步进脉冲',
      category: '计算工具',
      icon: Icons.calculate_outlined,
      tone: TsigTone.secondary,
      keywords: const ['距离 → 步数', 'mm 换算为步进脉冲', '输入移动距离与', 'steps/mm，得到需要发送的脉冲数，辅助校准与步进电机速度规划。'],
      builder: (_) => const DistanceStepsToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-feed-convert',
      title: '进给速度换算',
      subtitle: 'mm/min ↔ mm/s ↔ inch/min',
      category: '计算工具',
      icon: Icons.speed,
      tone: TsigTone.tertiary,
      keywords: const ['进给速度换算', 'mm/min ↔ mm/s ↔ inch/min', '在', 'KDraw、GRBL、Marlin', '与切片软件之间转换进给速度单位。'],
      builder: (_) => const FeedConvertToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-job-time',
      title: '作业时长估算',
      subtitle: '按走笔/空走距离估算分钟',
      category: '计算工具',
      icon: Icons.timer_outlined,
      tone: TsigTone.primary,
      keywords: const ['作业时长估算', '按走笔/空走距离估算分钟', '在没有实时发送作业时，按走笔、空走长度与进给速度快速估算作业耗时。'],
      builder: (_) => const JobTimeToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-paper-weight',
      title: '纸张克重',
      subtitle: '纸张面积 × 克重 = 单张重量',
      category: '计算工具',
      icon: Icons.scale_outlined,
      tone: TsigTone.secondary,
      keywords: const ['纸张克重', '纸张面积 × 克重 = 单张重量', '计算单张纸或整叠纸的重量，方便选择纸张与快递打包估算。'],
      builder: (_) => const PaperWeightToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-line-width',
      title: '每行字数估算',
      subtitle: '页面可写宽度 ÷ 平均字宽',
      category: '计算工具',
      icon: Icons.wrap_text,
      tone: TsigTone.tertiary,
      keywords: const ['每行字数估算', '页面可写宽度 ÷ 平均字宽', '输入页面可写宽度、字号与字距，估算一行大约可排多少个汉字，便于选择字号。'],
      builder: (_) => const LineWidthToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-lines-page',
      title: '每页行数',
      subtitle: '页面可写高度 ÷ 行高',
      category: '计算工具',
      icon: Icons.view_agenda_outlined,
      tone: TsigTone.primary,
      keywords: const ['每页行数', '页面可写高度 ÷ 行高', '根据页面高度、上下边距、字号与行距估算一页可排的行数。'],
      builder: (_) => const LinesPageToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-pages-estimate',
      title: '页数估算',
      subtitle: '按行数与文本长度估算页数',
      category: '计算工具',
      icon: Icons.menu_book_outlined,
      tone: TsigTone.secondary,
      keywords: const ['页数估算', '按行数与文本长度估算页数', '快速估算一段文字在当前字号与页面设置下大约需要多少页。'],
      builder: (_) => const PagesEstimateToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-scale-fit',
      title: '缩放适配',
      subtitle: '把内容缩放到指定纸张',
      category: '计算工具',
      icon: Icons.aspect_ratio,
      tone: TsigTone.tertiary,
      keywords: const ['缩放适配', '把内容缩放到指定纸张', '计算页面尺寸变化时的缩放比例，保持内容完整落在纸张可写区域内。'],
      builder: (_) => const ScaleFitToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-rotate-fit',
      title: '旋转适配',
      subtitle: '90° 旋转后是否适配页面',
      category: '计算工具',
      icon: Icons.rotate_90_degrees_cw,
      tone: TsigTone.primary,
      keywords: const ['旋转适配', '90° 旋转后是否适配页面', '判断内容旋转', '90', '度后能否放入当前可写区域，并给出缩放比例。'],
      builder: (_) => const RotateFitToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-baud-time',
      title: '串口传输时间',
      subtitle: '波特率与数据量估算传输耗时',
      category: '计算工具',
      icon: Icons.cable_outlined,
      tone: TsigTone.secondary,
      keywords: const ['串口传输时间', '波特率与数据量估算传输耗时', '按', '8N1（每字节', '10', 'bit）估算作业文本通过串口发送所需时间，含', '10%/20%', '协议余量。'],
      builder: (_) => const BaudTimeToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-char-budget',
      title: '字符计数预算',
      subtitle: 'GRBL 127 字节发送窗口',
      category: '计算工具',
      icon: Icons.memory,
      tone: TsigTone.tertiary,
      keywords: const ['字符计数预算', 'GRBL 127 字节发送窗口', '计算一行命令占用的', 'RX', '缓冲字节数，以及', '127', '字节预算还能容纳多少行。'],
      builder: (_) => const CharBudgetToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-dwell-overhead',
      title: '抬落笔延时开销',
      subtitle: '作业总延时与每百笔耗时',
      category: '计算工具',
      icon: Icons.hourglass_bottom,
      tone: TsigTone.primary,
      keywords: const ['抬落笔延时开销', '作业总延时与每百笔耗时', '评估舵机/步进抬落笔延时对大幅面或手写字体作业的总耗时影响。'],
      builder: (_) => const DwellOverheadToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-speed-overrun',
      title: '空走速度安全',
      subtitle: '空走距离与进给速度的关系',
      category: '计算工具',
      icon: Icons.speed,
      tone: TsigTone.secondary,
      keywords: const ['空走速度安全', '空走距离与进给速度的关系', '检查当前空走速度与距离的粗略耗时，提醒长距离高速空走可能超出结构稳定性。'],
      builder: (_) => const SpeedOverrunToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-pen-delay-impact',
      title: '笔锋延时影响',
      subtitle: '延时对书写节奏的估算',
      category: '计算工具',
      icon: Icons.edit_outlined,
      tone: TsigTone.tertiary,
      keywords: const ['笔锋延时影响', '延时对书写节奏的估算', '估算抬落笔暂停对整篇作品节奏的影响，帮助寻找既清晰又流畅的延时值。'],
      builder: (_) => const PenDelayImpactToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-paper-margin',
      title: '可写区域',
      subtitle: '页面尺寸减去边距',
      category: '计算工具',
      icon: Icons.crop_free,
      tone: TsigTone.primary,
      keywords: const ['可写区域', '页面尺寸减去边距', '计算给定页面、四边边距与分栏情况下的实际可写宽度与高度。'],
      builder: (_) => const PaperMarginToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-arc-length',
      title: '圆弧长度',
      subtitle: 'G2/G3 圆弧路径长度估算',
      category: '计算工具',
      icon: Icons.architecture,
      tone: TsigTone.secondary,
      keywords: const ['圆弧长度', 'G2/G3 圆弧路径长度估算', '按圆弧半径与圆心角估算', 'G2/G3', '路径长度和走笔时间。'],
      builder: (_) => const ArcLengthToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-feed-per-tooth',
      title: '脉冲周期',
      subtitle: '每步耗时与步进频率',
      category: '计算工具',
      icon: Icons.graphic_eq,
      tone: TsigTone.tertiary,
      keywords: const ['脉冲周期', '每步耗时与步进频率', '根据进给速度与', 'steps/mm', '估算步进脉冲频率，检查是否超过驱动上限。'],
      builder: (_) => const FeedPerToothToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-vacuum-fit',
      title: '版面留白',
      subtitle: '估算页面留白百分比',
      category: '计算工具',
      icon: Icons.space_dashboard_outlined,
      tone: TsigTone.primary,
      keywords: const ['版面留白', '估算页面留白百分比', '计算内容面积约占可写区域的比例，辅助判断版面呼吸感。'],
      builder: (_) => const VacuumFitToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-gcode-bytes',
      title: 'G-code 体积估算',
      subtitle: '行数与平均行长估算作业大小',
      category: '计算工具',
      icon: Icons.data_usage,
      tone: TsigTone.secondary,
      keywords: const ['G-code 体积估算', '行数与平均行长估算作业大小', '按行数与平均字符数估算文本', 'G-code', '大小，并对比压缩后体积。'],
      builder: (_) => const GcodeBytesToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-page-area',
      title: '页面面积与开本',
      subtitle: '计算页面面积、比例与面积占比',
      category: '计算工具',
      icon: Icons.crop_square,
      tone: TsigTone.tertiary,
      keywords: const ['页面面积与开本', '计算页面面积、比例与面积占比', '计算任意宽高页面的面积、宽高比与相对', 'A4', '的面积倍数。'],
      builder: (_) => const PageAreaToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-units-ref',
      title: '长度单位参考',
      subtitle: 'mm / inch / pt / px 常用换算表',
      category: '参考速查',
      icon: Icons.straighten,
      tone: TsigTone.primary,
      keywords: const ['长度单位参考', 'mm / inch / pt / px 常用换算表'],
      builder: (_) => const UnitsRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-gcode-security-ref',
      title: '安全命令参考',
      subtitle: '回原点、解锁与复位命令',
      category: '参考速查',
      icon: Icons.shield_outlined,
      tone: TsigTone.tertiary,
      keywords: const ['安全命令参考', '回原点、解锁与复位命令'],
      builder: (_) => const GcodeSecurityRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-pen-kind-ref',
      title: '笔控类型参考',
      subtitle: 'Servo / Laser / Stepper / Fan / EBB',
      category: '参考速查',
      icon: Icons.edit_outlined,
      tone: TsigTone.secondary,
      keywords: const ['笔控类型参考', 'Servo / Laser / Stepper / Fan / EBB'],
      builder: (_) => const PenKindRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-baud-ref',
      title: '串口参数参考',
      subtitle: '波特率、帧格式与建议',
      category: '参考速查',
      icon: Icons.cable_outlined,
      tone: TsigTone.primary,
      keywords: const ['串口参数参考', '波特率、帧格式与建议'],
      builder: (_) => const BaudRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-paper-density-ref',
      title: '纸张克重参考',
      subtitle: '常见纸张克重与用途',
      category: '参考速查',
      icon: Icons.layers_outlined,
      tone: TsigTone.secondary,
      keywords: const ['纸张克重参考', '常见纸张克重与用途'],
      builder: (_) => const PaperDensityRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-ink-dry-ref',
      title: '墨干时间参考',
      subtitle: '不同纸张与墨水的大致干燥时间',
      category: '参考速查',
      icon: Icons.water_drop_outlined,
      tone: TsigTone.tertiary,
      keywords: const ['墨干时间参考', '不同纸张与墨水的大致干燥时间'],
      builder: (_) => const InkDryRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-plotter-firmware-ref',
      title: '固件命令速查',
      subtitle: 'GRBL / Marlin / EBB 常用查询',
      category: '参考速查',
      icon: Icons.memory,
      tone: TsigTone.primary,
      keywords: const ['固件命令速查', 'GRBL / Marlin / EBB 常用查询'],
      builder: (_) => const PlotterFirmwareRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-font-version-ref',
      title: 'gfont 版本对照',
      subtitle: 'v3–v8 与 enjoy 容器字段差异',
      category: '参考速查',
      icon: Icons.font_download_outlined,
      tone: TsigTone.secondary,
      keywords: const ['gfont 版本对照', 'v3–v8 与 enjoy 容器字段差异'],
      builder: (_) => const FontVersionRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-pen-delay-ref',
      title: '抬落笔延时参考',
      subtitle: '常见笔控延时经验值',
      category: '参考速查',
      icon: Icons.timer_outlined,
      tone: TsigTone.tertiary,
      keywords: const ['抬落笔延时参考', '常见笔控延时经验值'],
      builder: (_) => const PenDelayRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-glossary-ref',
      title: '术语表',
      subtitle: 'TSIG 常用术语解释',
      category: '参考速查',
      icon: Icons.menu_book_outlined,
      tone: TsigTone.primary,
      keywords: const ['术语表', 'TSIG 常用术语解释'],
      builder: (_) => const GlossaryRefToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-pre-job-safety',
      title: '作业前安全检查',
      subtitle: '开始书写前的机械与电气检查',
      category: '清单工具',
      icon: Icons.health_and_safety_outlined,
      tone: TsigTone.danger,
      keywords: const ['作业前安全检查', '开始书写前的机械与电气检查'],
      builder: (_) => const PreJobSafetyToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-pen-setup',
      title: '笔控调节清单',
      subtitle: '调整笔架与延时',
      category: '清单工具',
      icon: Icons.edit_outlined,
      tone: TsigTone.primary,
      keywords: const ['笔控调节清单', '调整笔架与延时'],
      builder: (_) => const PenSetupToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-font-qa',
      title: '字库上线检查',
      subtitle: '导入新字库后的质量核对',
      category: '清单工具',
      icon: Icons.fact_check_outlined,
      tone: TsigTone.secondary,
      keywords: const ['字库上线检查', '导入新字库后的质量核对'],
      builder: (_) => const FontQaToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-job-recovery',
      title: '断点恢复检查',
      subtitle: '作业中断后的恢复步骤',
      category: '清单工具',
      icon: Icons.restore_page_outlined,
      tone: TsigTone.warning,
      keywords: const ['断点恢复检查', '作业中断后的恢复步骤'],
      builder: (_) => const JobRecoveryToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-offline-upload',
      title: '脱机主板上传检查',
      subtitle: 'ESP / SD 主板脱机书写',
      category: '清单工具',
      icon: Icons.sd_storage_outlined,
      tone: TsigTone.tertiary,
      keywords: const ['脱机主板上传检查', 'ESP / SD 主板脱机书写'],
      builder: (_) => const OfflineUploadToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-pen-maintenance',
      title: '笔与导轨维护',
      subtitle: '日常维护要点',
      category: '清单工具',
      icon: Icons.build_outlined,
      tone: TsigTone.primary,
      keywords: const ['笔与导轨维护', '日常维护要点'],
      builder: (_) => const PenMaintenanceToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-gift-packaging',
      title: '作品包装检查',
      subtitle: '春联 / 卡片 / 奖状交付前',
      category: '清单工具',
      icon: Icons.redeem_outlined,
      tone: TsigTone.secondary,
      keywords: const ['作品包装检查', '春联 / 卡片 / 奖状交付前'],
      builder: (_) => const GiftPackagingToolPage(),
    ),
    TsigToolEntry(
      id: 'gen-calibration-check',
      title: '轴校准检查',
      subtitle: 'steps/mm 与方向核对',
      category: '清单工具',
      icon: Icons.tune,
      tone: TsigTone.tertiary,
      keywords: const ['轴校准检查', 'steps/mm 与方向核对'],
      builder: (_) => const CalibrationCheckToolPage(),
    ),
  ];
}

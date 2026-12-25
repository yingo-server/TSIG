/// AUTO-GENERATED MD3E tools batch 3.
library;

import 'dart:math' show pow;

import 'package:material_ui/material_ui.dart';

import '../../../view/foundation/tsig_surface.dart';
import '../../../view/inputs/tsig_inputs.dart';
import '../../../view/tokens/tsig_tokens.dart';
import '../../../view/tokens/tsig_tones.dart';
import '../tool_registry.dart';

double min_fn(double a, double b) => a < b ? a : b;
double max_fn(double a, double b) => a > b ? a : b;
double pow_fn(double a, double b) => pow(a, b).toDouble();

class PricePerPieceToolPage extends StatefulWidget {
  const PricePerPieceToolPage({super.key});
  @override
  State<PricePerPieceToolPage> createState() => _PricePerPieceToolPageState();
}

class _PricePerPieceToolPageState extends State<PricePerPieceToolPage> {
  double v0 = 100;
  double v1 = 20;
  double v2 = 30;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '单件报价',
      subtitle: '总成本 ÷ 数量 × 利润',
      icon: Icons.sell_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '根据总成本、数量与目标利润率计算单件报价。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '总成本',
                  value: v0.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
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
                  label: '利润率',
                  value: v2.clamp(0, 500).toDouble(),
                  min: 0,
                  max: 500,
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
                label: '总销售额',
                value: (v0 * (1 + v2 / 100)).toStringAsFixed(2),
                unit: '元',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '单件报价',
                value: (v0 * (1 + v2 / 100) / v1).toStringAsFixed(2),
                unit: '元',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总利润',
                value: (v0 * v2 / 100).toStringAsFixed(2),
                unit: '元',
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

class DiscountToolPage extends StatefulWidget {
  const DiscountToolPage({super.key});
  @override
  State<DiscountToolPage> createState() => _DiscountToolPageState();
}

class _DiscountToolPageState extends State<DiscountToolPage> {
  double v0 = 199;
  double v1 = 85;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '折扣计算',
      subtitle: '原价与折扣',
      icon: Icons.percent,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '计算折后价与节省金额。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '原价',
                  value: v0.clamp(0.01, 1000000).toDouble(),
                  min: 0.01,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '折扣',
                  value: v1.clamp(1, 100).toDouble(),
                  min: 1,
                  max: 100,
                  divisions: 198,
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
                label: '折后价',
                value: (v0 * v1 / 100).toStringAsFixed(2),
                unit: '元',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '节省',
                value: (v0 * (1 - v1 / 100)).toStringAsFixed(2),
                unit: '元',
                icon: Icons.savings_outlined,
                tone: TsigTone.tertiary,
              ),
              TsigStatCard(
                label: '折扣率',
                value: ((100 - v1)).toStringAsFixed(0),
                unit: '%',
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

class TaxToolPage extends StatefulWidget {
  const TaxToolPage({super.key});
  @override
  State<TaxToolPage> createState() => _TaxToolPageState();
}

class _TaxToolPageState extends State<TaxToolPage> {
  double v0 = 100;
  double v1 = 13;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '含税价',
      subtitle: '未税价与税率',
      icon: Icons.receipt_long_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按税率计算含税价与税额。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '未税价',
                  value: v0.clamp(0.01, 1000000).toDouble(),
                  min: 0.01,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '税率',
                  value: v1.clamp(0, 100).toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 200,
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
                label: '税额',
                value: (v0 * v1 / 100).toStringAsFixed(2),
                unit: '元',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '含税价',
                value: (v0 * (1 + v1 / 100)).toStringAsFixed(2),
                unit: '元',
                icon: Icons.receipt_outlined,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class UnitPriceToolPage extends StatefulWidget {
  const UnitPriceToolPage({super.key});
  @override
  State<UnitPriceToolPage> createState() => _UnitPriceToolPageState();
}

class _UnitPriceToolPageState extends State<UnitPriceToolPage> {
  double v0 = 12;
  double v1 = 10;
  double v2 = 20;
  double v3 = 20;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '单价比较',
      subtitle: '总价 ÷ 数量',
      icon: Icons.compare_arrows,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '比较两种包装的单价，选择更划算的一方。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: 'A 总价',
                  value: v0.clamp(0.01, 10000).toDouble(),
                  min: 0.01,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: 'A 数量',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 件',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: 'B 总价',
                  value: v2.clamp(0.01, 10000).toDouble(),
                  min: 0.01,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: 'B 数量',
                  value: v3.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 件',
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
                label: 'A 单价',
                value: (v0 / v1).toStringAsFixed(3),
                unit: '元/件',
                icon: Icons.looks_one_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: 'B 单价',
                value: (v2 / v3).toStringAsFixed(3),
                unit: '元/件',
                icon: Icons.looks_two_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '更划算',
                value: (v0 / v1 < v2 / v3 ? 1 : 2).toStringAsFixed(0),
                unit: 'A/B',
                icon: Icons.compare_arrows,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CompoundGrowthToolPage extends StatefulWidget {
  const CompoundGrowthToolPage({super.key});
  @override
  State<CompoundGrowthToolPage> createState() => _CompoundGrowthToolPageState();
}

class _CompoundGrowthToolPageState extends State<CompoundGrowthToolPage> {
  double v0 = 10000;
  double v1 = 5;
  double v2 = 10;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '复利增长',
      subtitle: '本金、利率与期数',
      icon: Icons.trending_up,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按复利公式估算本息合计。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '本金',
                  value: v0.clamp(1, 100000000).toDouble(),
                  min: 1,
                  max: 100000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 元',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '年利率',
                  value: v1.clamp(0, 100).toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} %',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '年数',
                  value: v2.clamp(0, 100).toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} 年',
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
                label: '本息合计',
                value: (v0 * pow_fn(1 + v1 / 100, v2)).toStringAsFixed(2),
                unit: '元',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '收益',
                value: (v0 * (pow_fn(1 + v1 / 100, v2) - 1)).toStringAsFixed(2),
                unit: '元',
                icon: Icons.savings_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SaveGoalToolPage extends StatefulWidget {
  const SaveGoalToolPage({super.key});
  @override
  State<SaveGoalToolPage> createState() => _SaveGoalToolPageState();
}

class _SaveGoalToolPageState extends State<SaveGoalToolPage> {
  double v0 = 50000;
  double v1 = 2000;
  double v2 = 5000;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '储蓄目标',
      subtitle: '每月储蓄与目标',
      icon: Icons.savings_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算达到储蓄目标所需月数。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '目标金额',
                  value: v0.clamp(1, 100000000).toDouble(),
                  min: 1,
                  max: 100000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 元',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每月储蓄',
                  value: v1.clamp(1, 1000000).toDouble(),
                  min: 1,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 元',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '已有储蓄',
                  value: v2.clamp(0, 100000000).toDouble(),
                  min: 0,
                  max: 100000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 元',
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
                label: '所需月数',
                value: (max_fn(0, (v0 - v2) / v1)).toStringAsFixed(1),
                unit: '月',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '所需年数',
                value: (max_fn(0, (v0 - v2) / v1) / 12).toStringAsFixed(2),
                unit: '年',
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

class LoanPaymentToolPage extends StatefulWidget {
  const LoanPaymentToolPage({super.key});
  @override
  State<LoanPaymentToolPage> createState() => _LoanPaymentToolPageState();
}

class _LoanPaymentToolPageState extends State<LoanPaymentToolPage> {
  double v0 = 500000;
  double v1 = 4.2;
  double v2 = 20;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '等额本息',
      subtitle: '月供估算',
      icon: Icons.account_balance_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按贷款本金、月利率与期数估算月供。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '贷款金额',
                  value: v0.clamp(1, 100000000).toDouble(),
                  min: 1,
                  max: 100000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 元',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '年利率',
                  value: v1.clamp(0, 50).toDouble(),
                  min: 0,
                  max: 50,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(2)} %',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '年限',
                  value: v2.clamp(1, 50).toDouble(),
                  min: 1,
                  max: 50,
                  divisions: 98,
                  format: (v) => '${v.toStringAsFixed(0)} 年',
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
                label: '月供',
                value: (v0 * (v1 / 1200) * pow_fn(1 + v1 / 1200, v2 * 12) / (pow_fn(1 + v1 / 1200, v2 * 12) - 1)).toStringAsFixed(2),
                unit: '元',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总还款',
                value: (v0 * (v1 / 1200) * pow_fn(1 + v1 / 1200, v2 * 12) / (pow_fn(1 + v1 / 1200, v2 * 12) - 1) * v2 * 12).toStringAsFixed(2),
                unit: '元',
                icon: Icons.payments_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '总利息',
                value: (v0 * (v1 / 1200) * pow_fn(1 + v1 / 1200, v2 * 12) / (pow_fn(1 + v1 / 1200, v2 * 12) - 1) * v2 * 12 - v0).toStringAsFixed(2),
                unit: '元',
                icon: Icons.trending_up,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TimeAddToolPage extends StatefulWidget {
  const TimeAddToolPage({super.key});
  @override
  State<TimeAddToolPage> createState() => _TimeAddToolPageState();
}

class _TimeAddToolPageState extends State<TimeAddToolPage> {
  double v0 = 1;
  double v1 = 45;
  double v2 = 30;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '时间叠加',
      subtitle: '小时分钟相加',
      icon: Icons.schedule,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '把多个时长相加，换算成小时与分钟。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '小时',
                  value: v0.clamp(0, 1000).toDouble(),
                  min: 0,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} h',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '分钟',
                  value: v1.clamp(0, 10000).toDouble(),
                  min: 0,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} min',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '加分钟',
                  value: v2.clamp(0, 10000).toDouble(),
                  min: 0,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} min',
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
                label: '总分钟',
                value: (v0 * 60 + v1 + v2).toStringAsFixed(0),
                unit: 'min',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总小时',
                value: ((v0 * 60 + v1 + v2) / 60).toStringAsFixed(2),
                unit: 'h',
                icon: Icons.schedule,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '余分钟',
                value: ((v0 * 60 + v1 + v2) % 60).toStringAsFixed(0),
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

class DateDiffToolPage extends StatefulWidget {
  const DateDiffToolPage({super.key});
  @override
  State<DateDiffToolPage> createState() => _DateDiffToolPageState();
}

class _DateDiffToolPageState extends State<DateDiffToolPage> {
  double v0 = 1;
  double v1 = 1;
  double v2 = 12;
  double v3 = 31;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '日期间隔',
      subtitle: '两个日期的天数',
      icon: Icons.calendar_month_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '计算两个日期之间相差的天数（按 30 天月近似）。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '开始月',
                  value: v0.clamp(1, 12).toDouble(),
                  min: 1,
                  max: 12,
                  divisions: 22,
                  format: (v) => '${v.toStringAsFixed(0)} 月',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '开始日',
                  value: v1.clamp(1, 31).toDouble(),
                  min: 1,
                  max: 31,
                  divisions: 60,
                  format: (v) => '${v.toStringAsFixed(0)} 日',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '结束月',
                  value: v2.clamp(1, 12).toDouble(),
                  min: 1,
                  max: 12,
                  divisions: 22,
                  format: (v) => '${v.toStringAsFixed(0)} 月',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '结束日',
                  value: v3.clamp(1, 31).toDouble(),
                  min: 1,
                  max: 31,
                  divisions: 60,
                  format: (v) => '${v.toStringAsFixed(0)} 日',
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
                label: '近似天数',
                value: ((v2 - v0) * 30 + (v3 - v1)).toStringAsFixed(0),
                unit: '天',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '周数',
                value: (((v2 - v0) * 30 + (v3 - v1)) / 7).toStringAsFixed(1),
                unit: '周',
                icon: Icons.date_range_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AgeDaysToolPage extends StatefulWidget {
  const AgeDaysToolPage({super.key});
  @override
  State<AgeDaysToolPage> createState() => _AgeDaysToolPageState();
}

class _AgeDaysToolPageState extends State<AgeDaysToolPage> {
  double v0 = 1;
  double v1 = 2;
  double v2 = 3;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '纪念日天数',
      subtitle: '从某日到今天的天数近似',
      icon: Icons.cake_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '粗略计算纪念日到指定日期的天数。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '经过年',
                  value: v0.clamp(0, 100).toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} 年',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '经过月',
                  value: v1.clamp(0, 11).toDouble(),
                  min: 0,
                  max: 11,
                  divisions: 22,
                  format: (v) => '${v.toStringAsFixed(0)} 月',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '经过日',
                  value: v2.clamp(0, 30).toDouble(),
                  min: 0,
                  max: 30,
                  divisions: 60,
                  format: (v) => '${v.toStringAsFixed(0)} 日',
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
                label: '近似总天数',
                value: (v0 * 365 + v1 * 30 + v2).toStringAsFixed(0),
                unit: '天',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '周年数',
                value: (v0).toStringAsFixed(1),
                unit: '年',
                icon: Icons.cake_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class RecipeToolPage extends StatefulWidget {
  const RecipeToolPage({super.key});
  @override
  State<RecipeToolPage> createState() => _RecipeToolPageState();
}

class _RecipeToolPageState extends State<RecipeToolPage> {
  double v0 = 100;
  double v1 = 2;
  double v2 = 5;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '材料配比',
      subtitle: '按比例缩放配方',
      icon: Icons.restaurant_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '把材料用量按份数或比例缩放。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '原用量',
                  value: v0.clamp(0.1, 100000).toDouble(),
                  min: 0.1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} g',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '原份数',
                  value: v1.clamp(0.1, 10000).toDouble(),
                  min: 0.1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} 份',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '目标份数',
                  value: v2.clamp(0.1, 10000).toDouble(),
                  min: 0.1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} 份',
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
                label: '目标用量',
                value: (v0 * v2 / v1).toStringAsFixed(1),
                unit: 'g',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '缩放比例',
                value: (v2 / v1).toStringAsFixed(2),
                unit: '×',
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

class DilutionToolPage extends StatefulWidget {
  const DilutionToolPage({super.key});
  @override
  State<DilutionToolPage> createState() => _DilutionToolPageState();
}

class _DilutionToolPageState extends State<DilutionToolPage> {
  double v0 = 10;
  double v1 = 10;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '稀释比例',
      subtitle: '原液与水',
      icon: Icons.water_drop_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按比例计算原液与水的用量。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '原液',
                  value: v0.clamp(0.01, 100000).toDouble(),
                  min: 0.01,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} ml',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '稀释倍数',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} 倍',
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
                label: '总液量',
                value: (v0 * v1).toStringAsFixed(2),
                unit: 'ml',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '需加水',
                value: (v0 * (v1 - 1)).toStringAsFixed(2),
                unit: 'ml',
                icon: Icons.water_drop_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SpeedDistanceToolPage extends StatefulWidget {
  const SpeedDistanceToolPage({super.key});
  @override
  State<SpeedDistanceToolPage> createState() => _SpeedDistanceToolPageState();
}

class _SpeedDistanceToolPageState extends State<SpeedDistanceToolPage> {
  double v0 = 10;
  double v1 = 60;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '速度距离时间',
      subtitle: '已知速度与距离求时间',
      icon: Icons.route_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按平均速度与距离估算所需时间。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '距离',
                  value: v0.clamp(0.01, 10000).toDouble(),
                  min: 0.01,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} km',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '速度',
                  value: v1.clamp(0.1, 1000).toDouble(),
                  min: 0.1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} km/h',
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
                label: '所需时间',
                value: (v0 / v1).toStringAsFixed(2),
                unit: 'h',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '分钟',
                value: (v0 / v1 * 60).toStringAsFixed(1),
                unit: 'min',
                icon: Icons.timer_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '每秒距离',
                value: (v1 / 3.6).toStringAsFixed(2),
                unit: 'm/s',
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

class WalkCalorieToolPage extends StatefulWidget {
  const WalkCalorieToolPage({super.key});
  @override
  State<WalkCalorieToolPage> createState() => _WalkCalorieToolPageState();
}

class _WalkCalorieToolPageState extends State<WalkCalorieToolPage> {
  double v0 = 8000;
  double v1 = 60;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '步行消耗',
      subtitle: '步数与卡路里',
      icon: Icons.directions_walk,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按步数估算大致消耗热量。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '步数',
                  value: v0.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 步',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '体重',
                  value: v1.clamp(20, 300).toDouble(),
                  min: 20,
                  max: 300,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} kg',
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
                label: '消耗热量',
                value: (v0 * 0.0005 * v1).toStringAsFixed(1),
                unit: 'kcal',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '距离',
                value: (v0 * 0.7 / 1000).toStringAsFixed(2),
                unit: 'km',
                icon: Icons.route_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class WaterIntakeToolPage extends StatefulWidget {
  const WaterIntakeToolPage({super.key});
  @override
  State<WaterIntakeToolPage> createState() => _WaterIntakeToolPageState();
}

class _WaterIntakeToolPageState extends State<WaterIntakeToolPage> {
  double v0 = 60;
  double v1 = 1;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '饮水量',
      subtitle: '按体重估算每日饮水',
      icon: Icons.water_drop_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按体重估算每日建议饮水量。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '体重',
                  value: v0.clamp(10, 300).toDouble(),
                  min: 10,
                  max: 300,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} kg',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '活动量',
                  value: v1.clamp(0.8, 2).toDouble(),
                  min: 0.8,
                  max: 2,
                  divisions: 2,
                  format: (v) => '${v.toStringAsFixed(1)} 系数',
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
                label: '每日饮水',
                value: (v0 * 35 * v1).toStringAsFixed(0),
                unit: 'ml',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '杯数(250ml)',
                value: (v0 * 35 * v1 / 250).toStringAsFixed(1),
                unit: '杯',
                icon: Icons.local_drink_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SleepCycleToolPage extends StatefulWidget {
  const SleepCycleToolPage({super.key});
  @override
  State<SleepCycleToolPage> createState() => _SleepCycleToolPageState();
}

class _SleepCycleToolPageState extends State<SleepCycleToolPage> {
  double v0 = 23;
  double v1 = 0;
  double v2 = 5;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '睡眠周期',
      subtitle: '按 90 分钟周期',
      icon: Icons.bedtime_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按 90 分钟睡眠周期估算起床时间。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '入睡小时',
                  value: v0.clamp(0, 23).toDouble(),
                  min: 0,
                  max: 23,
                  divisions: 46,
                  format: (v) => '${v.toStringAsFixed(0)} h',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '入睡分钟',
                  value: v1.clamp(0, 59).toDouble(),
                  min: 0,
                  max: 59,
                  divisions: 118,
                  format: (v) => '${v.toStringAsFixed(0)} min',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '周期数',
                  value: v2.clamp(1, 10).toDouble(),
                  min: 1,
                  max: 10,
                  divisions: 18,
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
                label: '总分钟',
                value: (v0 * 60 + v1 + v2 * 90).toStringAsFixed(0),
                unit: 'min',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '起床小时',
                value: ((v0 * 60 + v1 + v2 * 90) / 60 % 24).toStringAsFixed(2),
                unit: 'h',
                icon: Icons.wb_sunny_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '起床分钟',
                value: ((v0 * 60 + v1 + v2 * 90) % 60).toStringAsFixed(0),
                unit: 'min',
                icon: Icons.alarm_on_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TypingSpeedToolPage extends StatefulWidget {
  const TypingSpeedToolPage({super.key});
  @override
  State<TypingSpeedToolPage> createState() => _TypingSpeedToolPageState();
}

class _TypingSpeedToolPageState extends State<TypingSpeedToolPage> {
  double v0 = 2000;
  double v1 = 10;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '打字速度',
      subtitle: '字符数与时间',
      icon: Icons.keyboard_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按字符数与耗时估算打字速度。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '字符数',
                  value: v0.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 字符',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '时间',
                  value: v1.clamp(0.1, 1000).toDouble(),
                  min: 0.1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} min',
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
                label: '字符/分钟',
                value: (v0 / v1).toStringAsFixed(1),
                unit: '字符/分',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '约合每分钟词数',
                value: (v0 / v1 / 5).toStringAsFixed(1),
                unit: '词/分',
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

class ReadingSpeedToolPage extends StatefulWidget {
  const ReadingSpeedToolPage({super.key});
  @override
  State<ReadingSpeedToolPage> createState() => _ReadingSpeedToolPageState();
}

class _ReadingSpeedToolPageState extends State<ReadingSpeedToolPage> {
  double v0 = 50;
  double v1 = 2;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '阅读速度',
      subtitle: '页数与时间',
      icon: Icons.menu_book_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算阅读页数与所需时间。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '页数',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 页',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每页分钟',
                  value: v1.clamp(0.1, 120).toDouble(),
                  min: 0.1,
                  max: 120,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} min',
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
                label: '总时间',
                value: (v0 * v1).toStringAsFixed(1),
                unit: 'min',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总小时',
                value: (v0 * v1 / 60).toStringAsFixed(2),
                unit: 'h',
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

class CanvasSizeToolPage extends StatefulWidget {
  const CanvasSizeToolPage({super.key});
  @override
  State<CanvasSizeToolPage> createState() => _CanvasSizeToolPageState();
}

class _CanvasSizeToolPageState extends State<CanvasSizeToolPage> {
  double v0 = 210;
  double v1 = 297;
  double v2 = 148;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '画布缩放',
      subtitle: '按目标尺寸缩放',
      icon: Icons.aspect_ratio,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按原尺寸与目标尺寸求缩放比例与像素尺寸（按 300dpi 估算）。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '原宽',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '原高',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '目标宽',
                  value: v2.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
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
                label: '缩放比例',
                value: (v2 / v0).toStringAsFixed(3),
                unit: '×',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '目标高',
                value: (v1 * v2 / v0).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.height,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '300dpi 像素宽',
                value: (v2 / 25.4 * 300).toStringAsFixed(0),
                unit: 'px',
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

class DpiPxToolPage extends StatefulWidget {
  const DpiPxToolPage({super.key});
  @override
  State<DpiPxToolPage> createState() => _DpiPxToolPageState();
}

class _DpiPxToolPageState extends State<DpiPxToolPage> {
  double v0 = 2400;
  double v1 = 300;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '像素与尺寸',
      subtitle: '像素 → 毫米',
      icon: Icons.photo_size_select_large_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按 DPI 把像素换算成毫米。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '像素',
                  value: v0.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} px',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: 'DPI',
                  value: v1.clamp(36, 2400).toDouble(),
                  min: 36,
                  max: 2400,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} dpi',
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
                label: '宽度',
                value: (v0 / v1 * 25.4).toStringAsFixed(2),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '宽度(英寸)',
                value: (v0 / v1).toStringAsFixed(3),
                unit: 'in',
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

class AspectRatioCalcToolPage extends StatefulWidget {
  const AspectRatioCalcToolPage({super.key});
  @override
  State<AspectRatioCalcToolPage> createState() => _AspectRatioCalcToolPageState();
}

class _AspectRatioCalcToolPageState extends State<AspectRatioCalcToolPage> {
  double v0 = 16;
  double v1 = 9;
  double v2 = 1920;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '宽高比换算',
      subtitle: '按比例求另一边',
      icon: Icons.aspect_ratio,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '已知宽高比与一边，求另一边长度。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '比例宽',
                  value: v0.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 份',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '比例高',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 份',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '已知宽',
                  value: v2.clamp(1, 1000000).toDouble(),
                  min: 1,
                  max: 1000000,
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
                label: '对应高',
                value: (v2 * v1 / v0).toStringAsFixed(2),
                unit: '',
                icon: Icons.height,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '比例值',
                value: (v0 / v1).toStringAsFixed(3),
                unit: '',
                icon: Icons.aspect_ratio,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TilingToolPage extends StatefulWidget {
  const TilingToolPage({super.key});
  @override
  State<TilingToolPage> createState() => _TilingToolPageState();
}

class _TilingToolPageState extends State<TilingToolPage> {
  double v0 = 841;
  double v1 = 1189;
  double v2 = 210;
  double v3 = 297;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '拼版数量',
      subtitle: '按页面计算可拼版数',
      icon: Icons.grid_view_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算一张大纸能拼多少张小页面（不考虑间距）。'),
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
                  label: '小页宽',
                  value: v2.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '小页高',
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
                label: '横向数量',
                value: ((v0 / v2).floor()).toStringAsFixed(0),
                unit: '个',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '纵向数量',
                value: ((v1 / v3).floor()).toStringAsFixed(0),
                unit: '个',
                icon: Icons.grid_view_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '总数量',
                value: ((v0 / v2).floor() * (v1 / v3).floor()).toStringAsFixed(0),
                unit: '个',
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

class EdgeBleedToolPage extends StatefulWidget {
  const EdgeBleedToolPage({super.key});
  @override
  State<EdgeBleedToolPage> createState() => _EdgeBleedToolPageState();
}

class _EdgeBleedToolPageState extends State<EdgeBleedToolPage> {
  double v0 = 210;
  double v1 = 3;
  double v2 = 5;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '出血与裁切',
      subtitle: '裁切线距离',
      icon: Icons.content_cut,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算裁切线内缩与出血尺寸。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '成品宽',
                  value: v0.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '出血',
                  value: v1.clamp(0, 20).toDouble(),
                  min: 0,
                  max: 20,
                  divisions: 40,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '裁切标记',
                  value: v2.clamp(0, 50).toDouble(),
                  min: 0,
                  max: 50,
                  divisions: 100,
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
                label: '含出血宽',
                value: (v0 + v1 * 2).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '含标记宽',
                value: (v0 + v1 * 2 + v2 * 2).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.crop_free,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class StampSizeToolPage extends StatefulWidget {
  const StampSizeToolPage({super.key});
  @override
  State<StampSizeToolPage> createState() => _StampSizeToolPageState();
}

class _StampSizeToolPageState extends State<StampSizeToolPage> {
  double v0 = 210;
  double v1 = 60;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '印章尺寸',
      subtitle: '印章与落款位置',
      icon: Icons.approval_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按纸张与落款位置估算印章尺寸建议。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '页面宽',
                  value: v0.clamp(10, 5000).toDouble(),
                  min: 10,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '落款区宽',
                  value: v1.clamp(5, 5000).toDouble(),
                  min: 5,
                  max: 5000,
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
                label: '印章最大宽',
                value: (v1 * 0.6).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '建议边距',
                value: (v0 * 0.05).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.space_bar,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class EnvelopeFoldToolPage extends StatefulWidget {
  const EnvelopeFoldToolPage({super.key});
  @override
  State<EnvelopeFoldToolPage> createState() => _EnvelopeFoldToolPageState();
}

class _EnvelopeFoldToolPageState extends State<EnvelopeFoldToolPage> {
  double v0 = 210;
  double v1 = 297;
  double v2 = 15;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '信封折叠',
      subtitle: '纸张折成信封',
      icon: Icons.mail_outline,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按纸张尺寸估算可折出的信封尺寸（简单比例）。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '纸张宽',
                  value: v0.clamp(10, 1000).toDouble(),
                  min: 10,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '纸张高',
                  value: v1.clamp(10, 1000).toDouble(),
                  min: 10,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '折边',
                  value: v2.clamp(0, 100).toDouble(),
                  min: 0,
                  max: 100,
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
                label: '信封宽',
                value: (v0 - v2 * 2).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '信封高',
                value: (v1 / 2 - v2).toStringAsFixed(1),
                unit: 'mm',
                icon: Icons.mail_outline,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '折叠比',
                value: ((v0 - v2 * 2) / (v1 / 2 - v2)).toStringAsFixed(2),
                unit: '',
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

class BookSpineToolPage extends StatefulWidget {
  const BookSpineToolPage({super.key});
  @override
  State<BookSpineToolPage> createState() => _BookSpineToolPageState();
}

class _BookSpineToolPageState extends State<BookSpineToolPage> {
  double v0 = 100;
  double v1 = 0.1;
  double v2 = 1.2;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '书脊宽度',
      subtitle: '页数与纸张厚度',
      icon: Icons.menu_book_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算骑马钉/胶装书脊厚度。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '页数',
                  value: v0.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 页',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '单张厚度',
                  value: v1.clamp(0.01, 2).toDouble(),
                  min: 0.01,
                  max: 2,
                  divisions: 3,
                  format: (v) => '${v.toStringAsFixed(2)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '封面系数',
                  value: v2.clamp(1, 3).toDouble(),
                  min: 1,
                  max: 3,
                  divisions: 4,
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
                label: '书脊厚度',
                value: (v0 / 2 * v1 * v2).toStringAsFixed(2),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '书脊(厘米)',
                value: (v0 / 2 * v1 * v2 / 10).toStringAsFixed(2),
                unit: 'cm',
                icon: Icons.menu_book_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LaminateToolPage extends StatefulWidget {
  const LaminateToolPage({super.key});
  @override
  State<LaminateToolPage> createState() => _LaminateToolPageState();
}

class _LaminateToolPageState extends State<LaminateToolPage> {
  double v0 = 210;
  double v1 = 297;
  double v2 = 10;
  double v3 = 1;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '覆膜用量',
      subtitle: '面积与损耗',
      icon: Icons.layers_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算覆膜或装裱膜的用量面积。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '作品宽',
                  value: v0.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '作品高',
                  value: v1.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '损耗',
                  value: v2.clamp(0, 100).toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} %',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '张数',
                  value: v3.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 张',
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
                label: '单张面积',
                value: (v0 * v1 / 1000000).toStringAsFixed(3),
                unit: 'm²',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总面积',
                value: (v0 * v1 / 1000000 * (1 + v2 / 100) * v3).toStringAsFixed(3),
                unit: 'm²',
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

class TapeToolPage extends StatefulWidget {
  const TapeToolPage({super.key});
  @override
  State<TapeToolPage> createState() => _TapeToolPageState();
}

class _TapeToolPageState extends State<TapeToolPage> {
  double v0 = 300;
  double v1 = 4;
  double v2 = 10;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '胶带长度',
      subtitle: '按周长与边数',
      icon: Icons.straighten,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算封箱或固定作品的胶带长度。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '周长',
                  value: v0.clamp(10, 10000).toDouble(),
                  min: 10,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '条数',
                  value: v1.clamp(1, 100).toDouble(),
                  min: 1,
                  max: 100,
                  divisions: 198,
                  format: (v) => '${v.toStringAsFixed(0)} 条',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '重叠',
                  value: v2.clamp(0, 100).toDouble(),
                  min: 0,
                  max: 100,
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
                label: '总长度',
                value: ((v0 / v1 + v2) * v1 / 1000).toStringAsFixed(3),
                unit: 'm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总长度(厘米)',
                value: ((v0 / v1 + v2) * v1 / 10).toStringAsFixed(1),
                unit: 'cm',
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

class RopeToolPage extends StatefulWidget {
  const RopeToolPage({super.key});
  @override
  State<RopeToolPage> createState() => _RopeToolPageState();
}

class _RopeToolPageState extends State<RopeToolPage> {
  double v0 = 300;
  double v1 = 2;
  double v2 = 150;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '捆扎长度',
      subtitle: '周长与打结余量',
      icon: Icons.link,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算捆扎作品或包装所需的绳长。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '周长',
                  value: v0.clamp(10, 10000).toDouble(),
                  min: 10,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '圈数',
                  value: v1.clamp(1, 20).toDouble(),
                  min: 1,
                  max: 20,
                  divisions: 38,
                  format: (v) => '${v.toStringAsFixed(0)} 圈',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '打结余量',
                  value: v2.clamp(0, 1000).toDouble(),
                  min: 0,
                  max: 1000,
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
                label: '绳长',
                value: (v0 * v1 + v2).toStringAsFixed(0),
                unit: 'mm',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '绳长(米)',
                value: ((v0 * v1 + v2) / 1000).toStringAsFixed(2),
                unit: 'm',
                icon: Icons.link,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class VolumeBoxToolPage extends StatefulWidget {
  const VolumeBoxToolPage({super.key});
  @override
  State<VolumeBoxToolPage> createState() => _VolumeBoxToolPageState();
}

class _VolumeBoxToolPageState extends State<VolumeBoxToolPage> {
  double v0 = 300;
  double v1 = 200;
  double v2 = 100;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '包装盒体积',
      subtitle: '长宽高体积',
      icon: Icons.inventory_2_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '计算包装盒体积并估算可装作品尺寸。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '长',
                  value: v0.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '宽',
                  value: v1.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '高',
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
                label: '体积',
                value: (v0 * v1 * v2 / 1000).toStringAsFixed(2),
                unit: 'cm³',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '体积(升)',
                value: (v0 * v1 * v2 / 1000000).toStringAsFixed(2),
                unit: 'L',
                icon: Icons.inventory_2_outlined,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '容积比(长宽高)',
                value: (v0 / v1).toStringAsFixed(2),
                unit: '',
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

class ShippingWeightToolPage extends StatefulWidget {
  const ShippingWeightToolPage({super.key});
  @override
  State<ShippingWeightToolPage> createState() => _ShippingWeightToolPageState();
}

class _ShippingWeightToolPageState extends State<ShippingWeightToolPage> {
  double v0 = 300;
  double v1 = 200;
  double v2 = 100;
  double v3 = 6000;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '体积重量',
      subtitle: '快递体积重',
      icon: Icons.local_shipping_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按快递体积重公式估算计费重量。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '长',
                  value: v0.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '宽',
                  value: v1.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '高',
                  value: v2.clamp(1, 5000).toDouble(),
                  min: 1,
                  max: 5000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '体积重系数',
                  value: v3.clamp(1000, 12000).toDouble(),
                  min: 1000,
                  max: 12000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)}',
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
                label: '体积重',
                value: (v0 * v1 * v2 / v3).toStringAsFixed(2),
                unit: 'kg',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '体积重(克)',
                value: (v0 * v1 * v2 / v3 * 1000).toStringAsFixed(0),
                unit: 'g',
                icon: Icons.scale_outlined,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PostageToolPage extends StatefulWidget {
  const PostageToolPage({super.key});
  @override
  State<PostageToolPage> createState() => _PostageToolPageState();
}

class _PostageToolPageState extends State<PostageToolPage> {
  double v0 = 1.5;
  double v1 = 1;
  double v2 = 12;
  double v3 = 5;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '快递费用估算',
      subtitle: '首重与续重',
      icon: Icons.local_shipping_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按首重、续重与重量估算快递费。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '重量',
                  value: v0.clamp(0.1, 1000).toDouble(),
                  min: 0.1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} kg',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '首重',
                  value: v1.clamp(0.1, 100).toDouble(),
                  min: 0.1,
                  max: 100,
                  divisions: 199,
                  format: (v) => '${v.toStringAsFixed(1)} kg',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '首重费',
                  value: v2.clamp(0, 1000).toDouble(),
                  min: 0,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} 元',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '续重费',
                  value: v3.clamp(0, 1000).toDouble(),
                  min: 0,
                  max: 1000,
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
                label: '快递费',
                value: (v2 + max_fn(0, (v0 - v1) / 0.5) * v3).toStringAsFixed(2),
                unit: '元',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '续重次数',
                value: (max_fn(0, (v0 - v1) / 0.5)).toStringAsFixed(2),
                unit: '次',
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

class PixelAreaToolPage extends StatefulWidget {
  const PixelAreaToolPage({super.key});
  @override
  State<PixelAreaToolPage> createState() => _PixelAreaToolPageState();
}

class _PixelAreaToolPageState extends State<PixelAreaToolPage> {
  double v0 = 4000;
  double v1 = 3000;
  double v2 = 10;
  double v3 = 3;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '像素面积',
      subtitle: '分辨率与数量',
      icon: Icons.grid_on,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算多张图片的像素总量与存储。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '宽',
                  value: v0.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} px',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '高',
                  value: v1.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} px',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '张数',
                  value: v2.clamp(1, 100000).toDouble(),
                  min: 1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 张',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每像素字节',
                  value: v3.clamp(1, 8).toDouble(),
                  min: 1,
                  max: 8,
                  divisions: 14,
                  format: (v) => '${v.toStringAsFixed(0)} B',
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
                label: '单张像素',
                value: (v0 * v1 / 1000000).toStringAsFixed(2),
                unit: 'MP',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '总体积',
                value: (v0 * v1 * v2 * v3 / 1048576).toStringAsFixed(1),
                unit: 'MB',
                icon: Icons.storage_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AudioLengthToolPage extends StatefulWidget {
  const AudioLengthToolPage({super.key});
  @override
  State<AudioLengthToolPage> createState() => _AudioLengthToolPageState();
}

class _AudioLengthToolPageState extends State<AudioLengthToolPage> {
  double v0 = 10;
  double v1 = 44100;
  double v2 = 16;
  double v3 = 2;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '音频时长',
      subtitle: '采样率与文件大小',
      icon: Icons.music_note_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按采样率、位深、声道与文件大小估算音频时长。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '文件大小',
                  value: v0.clamp(0.1, 100000).toDouble(),
                  min: 0.1,
                  max: 100000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} MB',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '采样率',
                  value: v1.clamp(8000, 192000).toDouble(),
                  min: 8000,
                  max: 192000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} Hz',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '位深',
                  value: v2.clamp(8, 32).toDouble(),
                  min: 8,
                  max: 32,
                  divisions: 48,
                  format: (v) => '${v.toStringAsFixed(0)} bit',
                  onChanged: (v) => setState(() => v2 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '声道',
                  value: v3.clamp(1, 8).toDouble(),
                  min: 1,
                  max: 8,
                  divisions: 14,
                  format: (v) => '${v.toStringAsFixed(0)} ch',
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
                label: '时长',
                value: (v0 * 1048576 * 8 / (v1 * v2 * v3)).toStringAsFixed(1),
                unit: 's',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '时长(分钟)',
                value: (v0 * 1048576 * 8 / (v1 * v2 * v3) / 60).toStringAsFixed(2),
                unit: 'min',
                icon: Icons.music_note_outlined,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class VideoSizeToolPage extends StatefulWidget {
  const VideoSizeToolPage({super.key});
  @override
  State<VideoSizeToolPage> createState() => _VideoSizeToolPageState();
}

class _VideoSizeToolPageState extends State<VideoSizeToolPage> {
  double v0 = 60;
  double v1 = 8000;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '视频大小估算',
      subtitle: '码率 × 时长',
      icon: Icons.movie_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按码率与时长估算视频体积。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '时长',
                  value: v0.clamp(1, 1000000).toDouble(),
                  min: 1,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} s',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '码率',
                  value: v1.clamp(1, 1000000).toDouble(),
                  min: 1,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} kbps',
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
                label: '体积',
                value: (v0 * v1 / 8 / 1024).toStringAsFixed(2),
                unit: 'MB',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '体积(GB)',
                value: (v0 * v1 / 8 / 1024 / 1024).toStringAsFixed(3),
                unit: 'GB',
                icon: Icons.movie_outlined,
                tone: TsigTone.tertiary,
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
  double v0 = 30;
  double v1 = 60;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '帧数估算',
      subtitle: '帧率 × 时长',
      icon: Icons.movie_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算动画或视频总帧数。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '帧率',
                  value: v0.clamp(1, 240).toDouble(),
                  min: 1,
                  max: 240,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} fps',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '时长',
                  value: v1.clamp(0.1, 1000000).toDouble(),
                  min: 0.1,
                  max: 1000000,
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
                label: '总帧数',
                value: (v0 * v1).toStringAsFixed(0),
                unit: '帧',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '分钟',
                value: (v1 / 60).toStringAsFixed(2),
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

class DpiPixelToolPage extends StatefulWidget {
  const DpiPixelToolPage({super.key});
  @override
  State<DpiPixelToolPage> createState() => _DpiPixelToolPageState();
}

class _DpiPixelToolPageState extends State<DpiPixelToolPage> {
  double v0 = 210;
  double v1 = 297;
  double v2 = 300;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '分辨率换算',
      subtitle: '尺寸 + DPI → 像素',
      icon: Icons.photo_size_select_large_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算印刷尺寸对应的像素尺寸。'),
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
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '高度',
                  value: v1.clamp(1, 10000).toDouble(),
                  min: 1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => v1 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: 'DPI',
                  value: v2.clamp(36, 2400).toDouble(),
                  min: 36,
                  max: 2400,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} dpi',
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
                label: '宽像素',
                value: (v0 / 25.4 * v2).toStringAsFixed(0),
                unit: 'px',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '高像素',
                value: (v1 / 25.4 * v2).toStringAsFixed(0),
                unit: 'px',
                icon: Icons.height,
                tone: TsigTone.secondary,
              ),
              TsigStatCard(
                label: '总像素',
                value: ((v0 / 25.4 * v2) * (v1 / 25.4 * v2) / 1000000).toStringAsFixed(2),
                unit: 'MP',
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

class HashBitsToolPage extends StatefulWidget {
  const HashBitsToolPage({super.key});
  @override
  State<HashBitsToolPage> createState() => _HashBitsToolPageState();
}

class _HashBitsToolPageState extends State<HashBitsToolPage> {
  double v0 = 1000000;
  double v1 = 32;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '哈希位数估算',
      subtitle: '数据量与碰撞概率',
      icon: Icons.fingerprint,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算一定数量对象在给定哈希位数下的碰撞概率（简化）。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '对象数',
                  value: v0.clamp(1, 100000000).toDouble(),
                  min: 1,
                  max: 100000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 个',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '哈希位数',
                  value: v1.clamp(8, 128).toDouble(),
                  min: 8,
                  max: 128,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} bit',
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
                label: '空间大小',
                value: (pow_fn(2, v1)).toStringAsFixed(0),
                unit: '',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '碰撞概率近似',
                value: (v0 * v0 / (2 * pow_fn(2, v1))).toStringAsFixed(4),
                unit: '',
                icon: Icons.fingerprint,
                tone: TsigTone.tertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CacheHitToolPage extends StatefulWidget {
  const CacheHitToolPage({super.key});
  @override
  State<CacheHitToolPage> createState() => _CacheHitToolPageState();
}

class _CacheHitToolPageState extends State<CacheHitToolPage> {
  double v0 = 1000;
  double v1 = 850;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '缓存命中率',
      subtitle: '命中次数 ÷ 总次数',
      icon: Icons.memory,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '计算缓存命中率与未命中次数。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '总请求',
                  value: v0.clamp(1, 100000000).toDouble(),
                  min: 1,
                  max: 100000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(0)} 次',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '命中',
                  value: v1.clamp(0, 100000000).toDouble(),
                  min: 0,
                  max: 100000000,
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
                label: '命中率',
                value: (v1 / v0 * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '未命中',
                value: (v0 - v1).toStringAsFixed(0),
                unit: '次',
                icon: Icons.error_outline,
                tone: TsigTone.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CompressionRatioToolPage extends StatefulWidget {
  const CompressionRatioToolPage({super.key});
  @override
  State<CompressionRatioToolPage> createState() => _CompressionRatioToolPageState();
}

class _CompressionRatioToolPageState extends State<CompressionRatioToolPage> {
  double v0 = 100;
  double v1 = 35;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '压缩率',
      subtitle: '原始大小与压缩后大小',
      icon: Icons.archive_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '计算压缩率与节省空间。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '原始大小',
                  value: v0.clamp(0.1, 1000000).toDouble(),
                  min: 0.1,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} MB',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '压缩后',
                  value: v1.clamp(0.1, 1000000).toDouble(),
                  min: 0.1,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(2)} MB',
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
                label: '压缩率',
                value: (v1 / v0 * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '节省空间',
                value: (v0 - v1).toStringAsFixed(2),
                unit: 'MB',
                icon: Icons.savings_outlined,
                tone: TsigTone.tertiary,
              ),
              TsigStatCard(
                label: '压缩比',
                value: (v0 / v1).toStringAsFixed(2),
                unit: '×',
                icon: Icons.archive_outlined,
                tone: TsigTone.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BandwidthToolPage extends StatefulWidget {
  const BandwidthToolPage({super.key});
  @override
  State<BandwidthToolPage> createState() => _BandwidthToolPageState();
}

class _BandwidthToolPageState extends State<BandwidthToolPage> {
  double v0 = 100;
  double v1 = 60;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '网络带宽',
      subtitle: '数据量与时间',
      icon: Icons.network_cell_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '按传输量与时间估算平均带宽。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: '数据量',
                  value: v0.clamp(0.1, 1000000).toDouble(),
                  min: 0.1,
                  max: 1000000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} MB',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '时间',
                  value: v1.clamp(0.1, 1000000).toDouble(),
                  min: 0.1,
                  max: 1000000,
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
                label: '带宽',
                value: (v0 * 8 / v1).toStringAsFixed(2),
                unit: 'Mbps',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '速度',
                value: (v0 / v1).toStringAsFixed(2),
                unit: 'MB/s',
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

class LatencyShareToolPage extends StatefulWidget {
  const LatencyShareToolPage({super.key});
  @override
  State<LatencyShareToolPage> createState() => _LatencyShareToolPageState();
}

class _LatencyShareToolPageState extends State<LatencyShareToolPage> {
  double v0 = 20;
  double v1 = 12;
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '延迟占比',
      subtitle: 'RTT 与命令间隔',
      icon: Icons.timer_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '估算链路 RTT 在每行总耗时中的占比。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '输入',
            subtitle: '调整参数即时计算',
            child: Column(
              children: [
                TsigSliderField(
                  label: 'RTT',
                  value: v0.clamp(0.1, 10000).toDouble(),
                  min: 0.1,
                  max: 10000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} ms',
                  onChanged: (v) => setState(() => v0 = v),
                ),
                TsigSpace.vSm,
                TsigSliderField(
                  label: '每行耗时',
                  value: v1.clamp(0.1, 10000).toDouble(),
                  min: 0.1,
                  max: 10000,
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
                label: '延迟占比',
                value: (v0 / (v0 + v1) * 100).toStringAsFixed(1),
                unit: '%',
                icon: Icons.calculate_outlined,
                tone: TsigTone.primary,
              ),
              TsigStatCard(
                label: '理论吞吐',
                value: (1000 / (v0 + v1)).toStringAsFixed(1),
                unit: '行/秒',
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

class PressCheckToolPage extends StatefulWidget {
  const PressCheckToolPage({super.key});
  @override
  State<PressCheckToolPage> createState() => _PressCheckToolPageState();
}

class _PressCheckToolPageState extends State<PressCheckToolPage> {
  final Set<int> _done = <int>{};
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '出版前校对',
      subtitle: '文字、版式与输出',
      icon: Icons.fact_check_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '作品正式书写或发布前的校对清单。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / 8 项',
            trailing: TextButton(onPressed: () => setState(() => _done.clear()), child: const Text('重置')),
            child: TsigProgressRow(label: '核对清单', value: _done.length / 8, trailing: '${(_done.length / 8 * 100).toStringAsFixed(0)}%'),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 8; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() { if (v == true) { _done.add(i); } else { _done.remove(i); } }),
                  title: Text(const ['逐字校对文本', '核对标点与空格', '检查段落缩进', '确认字体授权', '检查缺字与替换字', '确认页边距与出血', '输出 G-code 预览', '保存工程备份'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class CardCheckToolPage extends StatefulWidget {
  const CardCheckToolPage({super.key});
  @override
  State<CardCheckToolPage> createState() => _CardCheckToolPageState();
}

class _CardCheckToolPageState extends State<CardCheckToolPage> {
  final Set<int> _done = <int>{};
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '卡片制作检查',
      subtitle: '尺寸、方向与落款',
      icon: Icons.style_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '卡片类作品制作前检查。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / 8 项',
            trailing: TextButton(onPressed: () => setState(() => _done.clear()), child: const Text('重置')),
            child: TsigProgressRow(label: '核对清单', value: _done.length / 8, trailing: '${(_done.length / 8 * 100).toStringAsFixed(0)}%'),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 8; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() { if (v == true) { _done.add(i); } else { _done.remove(i); } }),
                  title: Text(const ['确认横版/竖版', '确认卡片尺寸', '预留出血', '检查字号是否适配', '落款位置正确', '纸张克重合适', '墨干后再叠放', '装入保护袋'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class SaleCheckToolPage extends StatefulWidget {
  const SaleCheckToolPage({super.key});
  @override
  State<SaleCheckToolPage> createState() => _SaleCheckToolPageState();
}

class _SaleCheckToolPageState extends State<SaleCheckToolPage> {
  final Set<int> _done = <int>{};
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '售卖前检查',
      subtitle: '作品与商品信息',
      icon: Icons.storefront_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '把作品作为商品交付前的检查。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / 8 项',
            trailing: TextButton(onPressed: () => setState(() => _done.clear()), child: const Text('重置')),
            child: TsigProgressRow(label: '核对清单', value: _done.length / 8, trailing: '${(_done.length / 8 * 100).toStringAsFixed(0)}%'),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 8; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() { if (v == true) { _done.add(i); } else { _done.remove(i); } }),
                  title: Text(const ['作品无瑕疵', '标签信息正确', '价格与 SKU 核对', '包装完好', '附感谢卡', '物流信息确认', '上传作品照片', '记录库存'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class ExhibitionCheckToolPage extends StatefulWidget {
  const ExhibitionCheckToolPage({super.key});
  @override
  State<ExhibitionCheckToolPage> createState() => _ExhibitionCheckToolPageState();
}

class _ExhibitionCheckToolPageState extends State<ExhibitionCheckToolPage> {
  final Set<int> _done = <int>{};
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '展览布展',
      subtitle: '作品与现场',
      icon: Icons.museum_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '展览或展示布展检查。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / 8 项',
            trailing: TextButton(onPressed: () => setState(() => _done.clear()), child: const Text('重置')),
            child: TsigProgressRow(label: '核对清单', value: _done.length / 8, trailing: '${(_done.length / 8 * 100).toStringAsFixed(0)}%'),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 8; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() { if (v == true) { _done.add(i); } else { _done.remove(i); } }),
                  title: Text(const ['作品清单核对', '运输包装完好', '展签文字正确', '灯光不反光', '固定方式安全', '现场清洁', '讲解资料准备', '撤展包装计划'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class CollabCheckToolPage extends StatefulWidget {
  const CollabCheckToolPage({super.key});
  @override
  State<CollabCheckToolPage> createState() => _CollabCheckToolPageState();
}

class _CollabCheckToolPageState extends State<CollabCheckToolPage> {
  final Set<int> _done = <int>{};
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '协作交付',
      subtitle: '多人协作时的交接',
      icon: Icons.group_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '与排版、书写、装裱等伙伴协作时的交接清单。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / 8 项',
            trailing: TextButton(onPressed: () => setState(() => _done.clear()), child: const Text('重置')),
            child: TsigProgressRow(label: '核对清单', value: _done.length / 8, trailing: '${(_done.length / 8 * 100).toStringAsFixed(0)}%'),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 8; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() { if (v == true) { _done.add(i); } else { _done.remove(i); } }),
                  title: Text(const ['版本号统一', '文件命名规范', '字体与源文件齐全', '尺寸与材料确认', '交付时间确认', '修改反馈渠道', '验收标准明确', '最终文件归档'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class DigitalArchiveToolPage extends StatefulWidget {
  const DigitalArchiveToolPage({super.key});
  @override
  State<DigitalArchiveToolPage> createState() => _DigitalArchiveToolPageState();
}

class _DigitalArchiveToolPageState extends State<DigitalArchiveToolPage> {
  final Set<int> _done = <int>{};
  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: '数字归档',
      subtitle: '扫描与备份',
      icon: Icons.archive_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TsigToolIntro(text: '作品完成后的数字归档检查。'),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '完成进度',
            subtitle: '${_done.length} / 8 项',
            trailing: TextButton(onPressed: () => setState(() => _done.clear()), child: const Text('重置')),
            child: TsigProgressRow(label: '核对清单', value: _done.length / 8, trailing: '${(_done.length / 8 * 100).toStringAsFixed(0)}%'),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (var i = 0; i < 8; i++)
                CheckboxListTile(
                  value: _done.contains(i),
                  onChanged: (v) => setState(() { if (v == true) { _done.add(i); } else { _done.remove(i); } }),
                  title: Text(const ['正面高清扫描', '细节局部照片', '记录尺寸与材料', '记录字体与参数', '保存源工程文件', '云端/移动硬盘双备份', '命名含日期与版本', '更新作品目录'][i]),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

List<TsigToolEntry> buildGeneratedTools3() {
  return [
    TsigToolEntry(id: 'gen3-price-per-piece', title: '单件报价', subtitle: '总成本 ÷ 数量 × 利润', category: '计算工具', icon: Icons.sell_outlined, tone: TsigTone.primary, keywords: const ['单件报价', '总成本 ÷ 数量 × 利润'], builder: (_) => const PricePerPieceToolPage()),
    TsigToolEntry(id: 'gen3-discount', title: '折扣计算', subtitle: '原价与折扣', category: '计算工具', icon: Icons.percent, tone: TsigTone.secondary, keywords: const ['折扣计算', '原价与折扣'], builder: (_) => const DiscountToolPage()),
    TsigToolEntry(id: 'gen3-tax', title: '含税价', subtitle: '未税价与税率', category: '计算工具', icon: Icons.receipt_long_outlined, tone: TsigTone.tertiary, keywords: const ['含税价', '未税价与税率'], builder: (_) => const TaxToolPage()),
    TsigToolEntry(id: 'gen3-unit-price', title: '单价比较', subtitle: '总价 ÷ 数量', category: '计算工具', icon: Icons.compare_arrows, tone: TsigTone.primary, keywords: const ['单价比较', '总价 ÷ 数量'], builder: (_) => const UnitPriceToolPage()),
    TsigToolEntry(id: 'gen3-compound-growth', title: '复利增长', subtitle: '本金、利率与期数', category: '计算工具', icon: Icons.trending_up, tone: TsigTone.secondary, keywords: const ['复利增长', '本金、利率与期数'], builder: (_) => const CompoundGrowthToolPage()),
    TsigToolEntry(id: 'gen3-save-goal', title: '储蓄目标', subtitle: '每月储蓄与目标', category: '计算工具', icon: Icons.savings_outlined, tone: TsigTone.tertiary, keywords: const ['储蓄目标', '每月储蓄与目标'], builder: (_) => const SaveGoalToolPage()),
    TsigToolEntry(id: 'gen3-loan-payment', title: '等额本息', subtitle: '月供估算', category: '计算工具', icon: Icons.account_balance_outlined, tone: TsigTone.primary, keywords: const ['等额本息', '月供估算'], builder: (_) => const LoanPaymentToolPage()),
    TsigToolEntry(id: 'gen3-time-add', title: '时间叠加', subtitle: '小时分钟相加', category: '计算工具', icon: Icons.schedule, tone: TsigTone.secondary, keywords: const ['时间叠加', '小时分钟相加'], builder: (_) => const TimeAddToolPage()),
    TsigToolEntry(id: 'gen3-date-diff', title: '日期间隔', subtitle: '两个日期的天数', category: '计算工具', icon: Icons.calendar_month_outlined, tone: TsigTone.tertiary, keywords: const ['日期间隔', '两个日期的天数'], builder: (_) => const DateDiffToolPage()),
    TsigToolEntry(id: 'gen3-age-days', title: '纪念日天数', subtitle: '从某日到今天的天数近似', category: '计算工具', icon: Icons.cake_outlined, tone: TsigTone.primary, keywords: const ['纪念日天数', '从某日到今天的天数近似'], builder: (_) => const AgeDaysToolPage()),
    TsigToolEntry(id: 'gen3-recipe', title: '材料配比', subtitle: '按比例缩放配方', category: '计算工具', icon: Icons.restaurant_outlined, tone: TsigTone.secondary, keywords: const ['材料配比', '按比例缩放配方'], builder: (_) => const RecipeToolPage()),
    TsigToolEntry(id: 'gen3-dilution', title: '稀释比例', subtitle: '原液与水', category: '计算工具', icon: Icons.water_drop_outlined, tone: TsigTone.tertiary, keywords: const ['稀释比例', '原液与水'], builder: (_) => const DilutionToolPage()),
    TsigToolEntry(id: 'gen3-speed-distance', title: '速度距离时间', subtitle: '已知速度与距离求时间', category: '计算工具', icon: Icons.route_outlined, tone: TsigTone.primary, keywords: const ['速度距离时间', '已知速度与距离求时间'], builder: (_) => const SpeedDistanceToolPage()),
    TsigToolEntry(id: 'gen3-walk-calorie', title: '步行消耗', subtitle: '步数与卡路里', category: '计算工具', icon: Icons.directions_walk, tone: TsigTone.secondary, keywords: const ['步行消耗', '步数与卡路里'], builder: (_) => const WalkCalorieToolPage()),
    TsigToolEntry(id: 'gen3-water-intake', title: '饮水量', subtitle: '按体重估算每日饮水', category: '计算工具', icon: Icons.water_drop_outlined, tone: TsigTone.tertiary, keywords: const ['饮水量', '按体重估算每日饮水'], builder: (_) => const WaterIntakeToolPage()),
    TsigToolEntry(id: 'gen3-sleep-cycle', title: '睡眠周期', subtitle: '按 90 分钟周期', category: '计算工具', icon: Icons.bedtime_outlined, tone: TsigTone.primary, keywords: const ['睡眠周期', '按 90 分钟周期'], builder: (_) => const SleepCycleToolPage()),
    TsigToolEntry(id: 'gen3-typing-speed', title: '打字速度', subtitle: '字符数与时间', category: '计算工具', icon: Icons.keyboard_outlined, tone: TsigTone.secondary, keywords: const ['打字速度', '字符数与时间'], builder: (_) => const TypingSpeedToolPage()),
    TsigToolEntry(id: 'gen3-reading-speed', title: '阅读速度', subtitle: '页数与时间', category: '计算工具', icon: Icons.menu_book_outlined, tone: TsigTone.tertiary, keywords: const ['阅读速度', '页数与时间'], builder: (_) => const ReadingSpeedToolPage()),
    TsigToolEntry(id: 'gen3-canvas-size', title: '画布缩放', subtitle: '按目标尺寸缩放', category: '计算工具', icon: Icons.aspect_ratio, tone: TsigTone.primary, keywords: const ['画布缩放', '按目标尺寸缩放'], builder: (_) => const CanvasSizeToolPage()),
    TsigToolEntry(id: 'gen3-dpi-px', title: '像素与尺寸', subtitle: '像素 → 毫米', category: '计算工具', icon: Icons.photo_size_select_large_outlined, tone: TsigTone.secondary, keywords: const ['像素与尺寸', '像素 → 毫米'], builder: (_) => const DpiPxToolPage()),
    TsigToolEntry(id: 'gen3-aspect-ratio-calc', title: '宽高比换算', subtitle: '按比例求另一边', category: '计算工具', icon: Icons.aspect_ratio, tone: TsigTone.tertiary, keywords: const ['宽高比换算', '按比例求另一边'], builder: (_) => const AspectRatioCalcToolPage()),
    TsigToolEntry(id: 'gen3-tiling', title: '拼版数量', subtitle: '按页面计算可拼版数', category: '计算工具', icon: Icons.grid_view_outlined, tone: TsigTone.primary, keywords: const ['拼版数量', '按页面计算可拼版数'], builder: (_) => const TilingToolPage()),
    TsigToolEntry(id: 'gen3-edge-bleed', title: '出血与裁切', subtitle: '裁切线距离', category: '计算工具', icon: Icons.content_cut, tone: TsigTone.secondary, keywords: const ['出血与裁切', '裁切线距离'], builder: (_) => const EdgeBleedToolPage()),
    TsigToolEntry(id: 'gen3-stamp-size', title: '印章尺寸', subtitle: '印章与落款位置', category: '计算工具', icon: Icons.approval_outlined, tone: TsigTone.tertiary, keywords: const ['印章尺寸', '印章与落款位置'], builder: (_) => const StampSizeToolPage()),
    TsigToolEntry(id: 'gen3-envelope-fold', title: '信封折叠', subtitle: '纸张折成信封', category: '计算工具', icon: Icons.mail_outline, tone: TsigTone.primary, keywords: const ['信封折叠', '纸张折成信封'], builder: (_) => const EnvelopeFoldToolPage()),
    TsigToolEntry(id: 'gen3-book-spine', title: '书脊宽度', subtitle: '页数与纸张厚度', category: '计算工具', icon: Icons.menu_book_outlined, tone: TsigTone.secondary, keywords: const ['书脊宽度', '页数与纸张厚度'], builder: (_) => const BookSpineToolPage()),
    TsigToolEntry(id: 'gen3-laminate', title: '覆膜用量', subtitle: '面积与损耗', category: '计算工具', icon: Icons.layers_outlined, tone: TsigTone.tertiary, keywords: const ['覆膜用量', '面积与损耗'], builder: (_) => const LaminateToolPage()),
    TsigToolEntry(id: 'gen3-tape', title: '胶带长度', subtitle: '按周长与边数', category: '计算工具', icon: Icons.straighten, tone: TsigTone.secondary, keywords: const ['胶带长度', '按周长与边数'], builder: (_) => const TapeToolPage()),
    TsigToolEntry(id: 'gen3-rope', title: '捆扎长度', subtitle: '周长与打结余量', category: '计算工具', icon: Icons.link, tone: TsigTone.tertiary, keywords: const ['捆扎长度', '周长与打结余量'], builder: (_) => const RopeToolPage()),
    TsigToolEntry(id: 'gen3-volume-box', title: '包装盒体积', subtitle: '长宽高体积', category: '计算工具', icon: Icons.inventory_2_outlined, tone: TsigTone.primary, keywords: const ['包装盒体积', '长宽高体积'], builder: (_) => const VolumeBoxToolPage()),
    TsigToolEntry(id: 'gen3-shipping-weight', title: '体积重量', subtitle: '快递体积重', category: '计算工具', icon: Icons.local_shipping_outlined, tone: TsigTone.secondary, keywords: const ['体积重量', '快递体积重'], builder: (_) => const ShippingWeightToolPage()),
    TsigToolEntry(id: 'gen3-postage', title: '快递费用估算', subtitle: '首重与续重', category: '计算工具', icon: Icons.local_shipping_outlined, tone: TsigTone.tertiary, keywords: const ['快递费用估算', '首重与续重'], builder: (_) => const PostageToolPage()),
    TsigToolEntry(id: 'gen3-pixel-area', title: '像素面积', subtitle: '分辨率与数量', category: '计算工具', icon: Icons.grid_on, tone: TsigTone.tertiary, keywords: const ['像素面积', '分辨率与数量'], builder: (_) => const PixelAreaToolPage()),
    TsigToolEntry(id: 'gen3-audio-length', title: '音频时长', subtitle: '采样率与文件大小', category: '计算工具', icon: Icons.music_note_outlined, tone: TsigTone.primary, keywords: const ['音频时长', '采样率与文件大小'], builder: (_) => const AudioLengthToolPage()),
    TsigToolEntry(id: 'gen3-video-size', title: '视频大小估算', subtitle: '码率 × 时长', category: '计算工具', icon: Icons.movie_outlined, tone: TsigTone.secondary, keywords: const ['视频大小估算', '码率 × 时长'], builder: (_) => const VideoSizeToolPage()),
    TsigToolEntry(id: 'gen3-frame-count', title: '帧数估算', subtitle: '帧率 × 时长', category: '计算工具', icon: Icons.movie_outlined, tone: TsigTone.tertiary, keywords: const ['帧数估算', '帧率 × 时长'], builder: (_) => const FrameCountToolPage()),
    TsigToolEntry(id: 'gen3-dpi-pixel', title: '分辨率换算', subtitle: '尺寸 + DPI → 像素', category: '计算工具', icon: Icons.photo_size_select_large_outlined, tone: TsigTone.primary, keywords: const ['分辨率换算', '尺寸 + DPI → 像素'], builder: (_) => const DpiPixelToolPage()),
    TsigToolEntry(id: 'gen3-hash-bits', title: '哈希位数估算', subtitle: '数据量与碰撞概率', category: '计算工具', icon: Icons.fingerprint, tone: TsigTone.tertiary, keywords: const ['哈希位数估算', '数据量与碰撞概率'], builder: (_) => const HashBitsToolPage()),
    TsigToolEntry(id: 'gen3-cache-hit', title: '缓存命中率', subtitle: '命中次数 ÷ 总次数', category: '计算工具', icon: Icons.memory, tone: TsigTone.primary, keywords: const ['缓存命中率', '命中次数 ÷ 总次数'], builder: (_) => const CacheHitToolPage()),
    TsigToolEntry(id: 'gen3-compression-ratio', title: '压缩率', subtitle: '原始大小与压缩后大小', category: '计算工具', icon: Icons.archive_outlined, tone: TsigTone.secondary, keywords: const ['压缩率', '原始大小与压缩后大小'], builder: (_) => const CompressionRatioToolPage()),
    TsigToolEntry(id: 'gen3-bandwidth', title: '网络带宽', subtitle: '数据量与时间', category: '计算工具', icon: Icons.network_cell_outlined, tone: TsigTone.tertiary, keywords: const ['网络带宽', '数据量与时间'], builder: (_) => const BandwidthToolPage()),
    TsigToolEntry(id: 'gen3-latency-share', title: '延迟占比', subtitle: 'RTT 与命令间隔', category: '计算工具', icon: Icons.timer_outlined, tone: TsigTone.primary, keywords: const ['延迟占比', 'RTT 与命令间隔'], builder: (_) => const LatencyShareToolPage()),
    TsigToolEntry(id: 'gen3-press-check', title: '出版前校对', subtitle: '文字、版式与输出', category: '清单工具', icon: Icons.fact_check_outlined, tone: TsigTone.primary, keywords: const ['出版前校对', '文字、版式与输出'], builder: (_) => const PressCheckToolPage()),
    TsigToolEntry(id: 'gen3-card-check', title: '卡片制作检查', subtitle: '尺寸、方向与落款', category: '清单工具', icon: Icons.style_outlined, tone: TsigTone.secondary, keywords: const ['卡片制作检查', '尺寸、方向与落款'], builder: (_) => const CardCheckToolPage()),
    TsigToolEntry(id: 'gen3-sale-check', title: '售卖前检查', subtitle: '作品与商品信息', category: '清单工具', icon: Icons.storefront_outlined, tone: TsigTone.tertiary, keywords: const ['售卖前检查', '作品与商品信息'], builder: (_) => const SaleCheckToolPage()),
    TsigToolEntry(id: 'gen3-exhibition-check', title: '展览布展', subtitle: '作品与现场', category: '清单工具', icon: Icons.museum_outlined, tone: TsigTone.primary, keywords: const ['展览布展', '作品与现场'], builder: (_) => const ExhibitionCheckToolPage()),
    TsigToolEntry(id: 'gen3-collab-check', title: '协作交付', subtitle: '多人协作时的交接', category: '清单工具', icon: Icons.group_outlined, tone: TsigTone.secondary, keywords: const ['协作交付', '多人协作时的交接'], builder: (_) => const CollabCheckToolPage()),
    TsigToolEntry(id: 'gen3-digital-archive', title: '数字归档', subtitle: '扫描与备份', category: '清单工具', icon: Icons.archive_outlined, tone: TsigTone.tertiary, keywords: const ['数字归档', '扫描与备份'], builder: (_) => const DigitalArchiveToolPage()),
  ];
}

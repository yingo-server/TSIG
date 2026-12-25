/// Machine & reference tools: units, coordinates, firmware, shortcuts, FAQ,
/// calibration and pen presets.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../controller/workspace_controller.dart';
import '../../../../domain/protocol/machine_models.dart';
import '../../../view/catalogs/faq_catalog.dart';
import '../../../view/catalogs/firmware_catalog.dart';
import '../../../view/catalogs/shortcut_catalog.dart';
import '../../../view/data/tsig_data.dart';
import '../../../view/feedback/tsig_feedback.dart';
import '../../../view/foundation/tsig_buttons.dart';
import '../../../view/foundation/tsig_surface.dart';
import '../../../view/inputs/tsig_inputs.dart';
import '../../../view/tokens/tsig_tokens.dart';
import '../../../view/tokens/tsig_tones.dart';
import '../tool_registry.dart';

// ---------------------------------------------------------------------------
// Units
// ---------------------------------------------------------------------------

class UnitToolPage extends StatefulWidget {
  const UnitToolPage({super.key});

  @override
  State<UnitToolPage> createState() => _UnitToolPageState();
}

class _UnitToolPageState extends State<UnitToolPage> {
  double _mm = 25.4;
  double _feed = 1500;
  double _stepsPerMm = 100;
  double _distance = 100;
  int _baud = 115200;

  @override
  Widget build(BuildContext context) {
    final inches = _mm / 25.4;
    final points = _mm / 25.4 * 72;
    final cm = _mm / 10;
    final steps = _distance * _stepsPerMm;
    final bytesPerSec = _baud / 10; // 8N1 = 10 bits per byte
    return TsigToolScaffold(
      title: '单位换算',
      subtitle: '长度、进给、步进与串口时间换算',
      icon: Icons.calculate_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigSectionCard(
            title: '长度',
            subtitle: 'mm / cm / inch / pt',
            child: Column(
              children: [
                TsigSliderField(
                  label: '毫米',
                  value: _mm.clamp(0.1, 1000).toDouble(),
                  min: 0.1,
                  max: 1000,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _mm = v),
                ),
                TsigSpace.vMd,
                Wrap(
                  spacing: TsigSpace.sm,
                  runSpacing: TsigSpace.sm,
                  children: [
                    TsigPill('${cm.toStringAsFixed(2)} cm', tone: TsigTone.primary),
                    TsigPill('${inches.toStringAsFixed(4)} inch', tone: TsigTone.secondary),
                    TsigPill('${points.toStringAsFixed(2)} pt', tone: TsigTone.tertiary),
                    TsigPill('${(_mm * 1000).toStringAsFixed(0)} µm', tone: TsigTone.neutral),
                  ],
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '进给速度',
            subtitle: 'mm/min ↔ mm/s ↔ inch/min',
            child: Column(
              children: [
                TsigSliderField(
                  label: 'mm/min',
                  value: _feed.clamp(60, 12000).toDouble(),
                  min: 60,
                  max: 12000,
                  divisions: 119,
                  format: (v) => '${v.toStringAsFixed(0)} mm/min',
                  onChanged: (v) => setState(() => _feed = v),
                ),
                TsigSpace.vMd,
                Wrap(
                  spacing: TsigSpace.sm,
                  runSpacing: TsigSpace.sm,
                  children: [
                    TsigPill('${(_feed / 60).toStringAsFixed(2)} mm/s', tone: TsigTone.primary),
                    TsigPill('${(_feed / 25.4).toStringAsFixed(1)} inch/min', tone: TsigTone.secondary),
                    TsigPill('10 mm 耗时 ${(10 / _feed * 60).toStringAsFixed(2)} s', tone: TsigTone.tertiary),
                  ],
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '步进换算',
            subtitle: '距离 × steps/mm = 步数；GRBL 默认常见 80–200',
            child: Column(
              children: [
                TsigSliderField(
                  label: 'steps/mm',
                  value: _stepsPerMm.clamp(20, 400).toDouble(),
                  min: 20,
                  max: 400,
                  divisions: 76,
                  format: (v) => '${v.toStringAsFixed(0)} steps/mm',
                  onChanged: (v) => setState(() => _stepsPerMm = v),
                ),
                TsigSliderField(
                  label: '移动距离',
                  value: _distance.clamp(1, 500).toDouble(),
                  min: 1,
                  max: 500,
                  divisions: 100,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => _distance = v),
                ),
                TsigSpace.vSm,
                Wrap(
                  spacing: TsigSpace.sm,
                  runSpacing: TsigSpace.sm,
                  children: [
                    TsigPill('${steps.toStringAsFixed(0)} steps', tone: TsigTone.primary),
                    TsigPill('一圈 200 步约 ${(200 / _stepsPerMm).toStringAsFixed(2)} mm', tone: TsigTone.secondary),
                    TsigPill('0.01 mm = ${(0.01 * _stepsPerMm).toStringAsFixed(2)} 步', tone: TsigTone.tertiary),
                  ],
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '串口时间',
            subtitle: '8N1 每字节 10 bit（含起始/停止位）',
            child: Column(
              children: [
                TsigSliderField(
                  label: '波特率',
                  value: _baud.toDouble(),
                  min: 9600,
                  max: 921600,
                  divisions: 4,
                  format: (v) => v >= 115200 ? '${(v / 1000).toStringAsFixed(0)}k' : '${v.toStringAsFixed(0)}',
                  onChanged: (v) => setState(() => _baud = v.round()),
                ),
                TsigSpace.vMd,
                Wrap(
                  spacing: TsigSpace.sm,
                  runSpacing: TsigSpace.sm,
                  children: [
                    TsigPill('${bytesPerSec.toStringAsFixed(1)} B/s', tone: TsigTone.primary),
                    TsigPill('1 KB ≈ ${(1024 / bytesPerSec * 1000).toStringAsFixed(0)} ms', tone: TsigTone.secondary),
                    TsigPill('1 万行 30B ≈ ${(300000 / bytesPerSec).toStringAsFixed(1)} s', tone: TsigTone.tertiary),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Coordinate transform
// ---------------------------------------------------------------------------

class CoordinateToolPage extends StatelessWidget {
  const CoordinateToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final profile = state.profile;
    void update(MachineProfile p) => context.read<WorkspaceController>().setProfile(p);
    return TsigToolScaffold(
      title: '坐标与轴变换',
      subtitle: '翻转、交换与偏移在生成路径时生效',
      icon: Icons.transform,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigSectionCard(
            title: '轴变换',
            subtitle: '对应 KDraw 的坐标系设置',
            child: Column(
              children: [
                TsigSwitchField(
                  title: '翻转 X 轴',
                  subtitle: '页面宽度 - x',
                  value: profile.invertX,
                  icon: Icons.swap_horiz,
                  onChanged: (v) => update(profile.copyWith(invertX: v)),
                ),
                const Divider(),
                TsigSwitchField(
                  title: '翻转 Y 轴',
                  subtitle: '页面高度 - y',
                  value: profile.invertY,
                  icon: Icons.swap_vert,
                  onChanged: (v) => update(profile.copyWith(invertY: v)),
                ),
                const Divider(),
                TsigSwitchField(
                  title: '交换 X / Y 轴',
                  subtitle: '适合横置机器或特殊装夹',
                  value: profile.swapXY,
                  icon: Icons.open_with,
                  onChanged: (v) => update(profile.copyWith(swapXY: v)),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '原点偏移',
            subtitle: '在页面坐标基础上额外平移（mm）',
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TsigNumberField(
                        label: 'X 偏移',
                        value: profile.offsetX,
                        prefixIcon: Icons.swap_horiz,
                        onChanged: (v) => update(profile.copyWith(offsetX: v)),
                      ),
                    ),
                    TsigSpace.hMd,
                    Expanded(
                      child: TsigNumberField(
                        label: 'Y 偏移',
                        value: profile.offsetY,
                        prefixIcon: Icons.swap_vert,
                        onChanged: (v) => update(profile.copyWith(offsetY: v)),
                      ),
                    ),
                  ],
                ),
                TsigSpace.vMd,
                Wrap(
                  spacing: TsigSpace.sm,
                  runSpacing: TsigSpace.sm,
                  children: [
                    TsigPill('X ${profile.invertX ? '翻转' : '正常'}', tone: TsigTone.primary),
                    TsigPill('Y ${profile.invertY ? '翻转' : '正常'}', tone: TsigTone.secondary),
                    TsigPill(profile.swapXY ? 'XY 交换' : 'XY 不交换', tone: TsigTone.tertiary),
                    TsigPill('偏移 (${profile.offsetX.toStringAsFixed(1)}, ${profile.offsetY.toStringAsFixed(1)}) mm', tone: TsigTone.neutral),
                  ],
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '原点策略',
            child: Column(
              children: [
                TsigSwitchField(
                  title: '作业开始时设置 G92 X0 Y0',
                  subtitle: '把当前机器位置设为工作原点',
                  value: profile.autoZero,
                  icon: Icons.my_location,
                  onChanged: (v) => update(profile.copyWith(autoZero: v)),
                ),
                const Divider(),
                TsigSwitchField(
                  title: '作业结束后回到原点',
                  subtitle: '发送 G0 X0 Y0',
                  value: profile.endHoming,
                  icon: Icons.home_outlined,
                  onChanged: (v) => update(profile.copyWith(endHoming: v)),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          const TsigToolIntro(
            text: '所有变换只作用于路径生成，不会修改页面、字库或预览本身。若机器方向与预期相反，优先尝试翻转 X 或 Y。',
            chips: [('路径层', TsigTone.primary), ('非破坏性', TsigTone.neutral)],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Firmware matrix
// ---------------------------------------------------------------------------

class FirmwareToolPage extends StatefulWidget {
  const FirmwareToolPage({super.key});

  @override
  State<FirmwareToolPage> createState() => _FirmwareToolPageState();
}

class _FirmwareToolPageState extends State<FirmwareToolPage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final spec = kTsigFirmwareSpecs[_index.clamp(0, kTsigFirmwareSpecs.length - 1)];
    return TsigToolScaffold(
      title: '固件兼容矩阵',
      subtitle: 'GRBL / Marlin / K_AT / EBB 与预留方言能力对照',
      icon: Icons.grid_on,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < kTsigFirmwareSpecs.length; i++) ...[
                  ChoiceChip(
                    label: Text(kTsigFirmwareSpecs[i].name),
                    selected: _index == i,
                    onSelected: (_) => setState(() => _index = i),
                  ),
                  TsigSpace.hSm,
                ],
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: spec.name,
            subtitle: spec.family,
            trailing: TsigPill(spec.name.contains('预留') ? '预留' : '已接入', tone: spec.name.contains('预留') ? TsigTone.warning : TsigTone.tertiary),
            child: TsigKeyValueList(
              labelWidth: 96,
              items: [
                ('握手', spec.handshake),
                ('流控', spec.flowControl),
                ('笔控', spec.penControl),
                ('状态', spec.status),
                ('设置', spec.settings),
                ('说明', spec.notes),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '全量对照',
            subtitle: '横向滚动查看全部方言',
            child: TsigDataTable(
              columns: const ['固件', '流控', '笔控', '状态'],
              rows: [
                for (final s in kTsigFirmwareSpecs) [s.name, s.flowControl, s.penControl, s.status],
              ],
            ),
          ),
          TsigSpace.vLg,
          const TsigToolIntro(
            text: '兼容层以 FirmwareDialect 为契约：上层只产生 MachineAction，方言负责编译为具体命令并解析响应。GRBL 默认启用字符计数流控。',
            chips: [('GRBL 一等公民', TsigTone.primary), ('可扩展方言', TsigTone.secondary)],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shortcuts
// ---------------------------------------------------------------------------

class ShortcutsToolPage extends StatefulWidget {
  const ShortcutsToolPage({super.key});

  @override
  State<ShortcutsToolPage> createState() => _ShortcutsToolPageState();
}

class _ShortcutsToolPageState extends State<ShortcutsToolPage> {
  String _scope = '全部';

  @override
  Widget build(BuildContext context) {
    final items = kTsigShortcuts.where((s) => _scope == '全部' || s.scope == _scope).toList();
    return TsigToolScaffold(
      title: '快捷键',
      subtitle: '桌面端键盘操作速查',
      icon: Icons.keyboard_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final scope in kTsigShortcutScopes) ...[
                  ChoiceChip(
                    label: Text(scope),
                    selected: _scope == scope,
                    onSelected: (_) => setState(() => _scope = scope),
                  ),
                  TsigSpace.hSm,
                ],
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigListCard(
            children: [
              for (final s in items)
                ListTile(
                  leading: Container(
                    constraints: const BoxConstraints(minWidth: 112),
                    padding: const EdgeInsets.symmetric(horizontal: TsigSpace.sm, vertical: TsigSpace.xs),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: TsigShapes.rSm,
                      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                    ),
                    child: Text(
                      s.keys,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(fontFamily: 'monospace'),
                    ),
                  ),
                  title: Text(s.action, style: Theme.of(context).textTheme.bodyMedium),
                  subtitle: Text(s.scope, style: Theme.of(context).textTheme.bodySmall),
                ),
            ],
          ),
          TsigSpace.vLg,
          const TsigToolIntro(
            text: 'macOS 使用 Cmd 替代 Ctrl。移动端以触控与底部导航为主，不提供物理快捷键。',
            chips: [('桌面端', TsigTone.primary)],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// FAQ
// ---------------------------------------------------------------------------

class FaqToolPage extends StatefulWidget {
  const FaqToolPage({super.key});

  @override
  State<FaqToolPage> createState() => _FaqToolPageState();
}

class _FaqToolPageState extends State<FaqToolPage> {
  final _search = TextEditingController();
  String _category = '全部';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final items = kTsigFaqs.where((f) {
      final okCat = _category == '全部' || f.category == _category;
      final okQ = q.isEmpty || f.question.toLowerCase().contains(q) || f.answer.toLowerCase().contains(q);
      return okCat && okQ;
    }).toList();
    return TsigToolScaffold(
      title: '常见问题',
      subtitle: '${kTsigFaqs.length} 条协议、机器与字库问答',
      icon: Icons.help_outline,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigSearchField(
            controller: _search,
            hint: '搜索问题…',
            onChanged: (_) => setState(() {}),
            onClear: () {
              _search.clear();
              setState(() {});
            },
          ),
          TsigSpace.vMd,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final c in kTsigFaqCategories) ...[
                  ChoiceChip(
                    label: Text(c),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
                  TsigSpace.hSm,
                ],
              ],
            ),
          ),
          TsigSpace.vLg,
          if (items.isEmpty)
            const TsigEmptyState(icon: Icons.search_off, title: '没有找到答案', body: '换一个关键词试试，或查看通信白皮书。')
          else
            TsigListCard(
              children: [
                for (final f in items)
                  ExpansionTile(
                    shape: const RoundedRectangleBorder(borderRadius: TsigShapes.rMd),
                    collapsedShape: const RoundedRectangleBorder(borderRadius: TsigShapes.rMd),
                    leading: Icon(
                      switch (f.category) {
                        '机器' => Icons.print_outlined,
                        '协议' => Icons.memory,
                        '字库' => Icons.font_download_outlined,
                        '创作台' => Icons.brush_outlined,
                        _ => Icons.help_outline,
                      },
                    ),
                    title: Text(f.question, style: Theme.of(context).textTheme.titleSmallEmphasized),
                    childrenPadding: const EdgeInsets.fromLTRB(TsigSpace.xl, 0, TsigSpace.lg, TsigSpace.lg),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(f.answer, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                      ),
                    ],
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Calibration
// ---------------------------------------------------------------------------

class CalibrationToolPage extends StatefulWidget {
  const CalibrationToolPage({super.key});

  @override
  State<CalibrationToolPage> createState() => _CalibrationToolPageState();
}

class _CalibrationToolPageState extends State<CalibrationToolPage> {
  double _commanded = 100;
  double _measured = 100;
  double _stepsPerMm = 80;

  @override
  Widget build(BuildContext context) {
    final ratio = _measured <= 0 ? 1.0 : _commanded / _measured;
    final newSteps = _stepsPerMm * ratio;
    return TsigToolScaffold(
      title: '轴校准',
      subtitle: '走出 100 mm，实测偏差换算出新的 steps/mm',
      icon: Icons.tune,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigSectionCard(
            title: '校准计算',
            subtitle: 'new = current × (指令距离 / 实测距离)',
            child: Column(
              children: [
                TsigSliderField(
                  label: '指令移动距离',
                  value: _commanded,
                  min: 10,
                  max: 300,
                  divisions: 58,
                  format: (v) => '${v.toStringAsFixed(0)} mm',
                  onChanged: (v) => setState(() => _commanded = v),
                ),
                TsigSliderField(
                  label: '实测移动距离',
                  value: _measured.clamp(1, 400).toDouble(),
                  min: 1,
                  max: 400,
                  divisions: 200,
                  format: (v) => '${v.toStringAsFixed(1)} mm',
                  onChanged: (v) => setState(() => _measured = v),
                ),
                TsigSliderField(
                  label: '当前 steps/mm',
                  value: _stepsPerMm.clamp(20, 400).toDouble(),
                  min: 20,
                  max: 400,
                  divisions: 76,
                  format: (v) => '${v.toStringAsFixed(0)}',
                  onChanged: (v) => setState(() => _stepsPerMm = v),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigResultCard(
            title: '结果',
            rows: [
              TsigResultRow(label: '偏差比例', value: '${(ratio * 100).toStringAsFixed(2)}%', icon: Icons.percent),
              TsigResultRow(label: '建议 steps/mm', value: newSteps.toStringAsFixed(2), icon: Icons.tune, tone: TsigTone.primary),
              TsigResultRow(label: '每毫米误差', value: '${(ratio - 1).abs() * 1000 / 1000} ×', icon: Icons.error_outline),
              TsigResultRow(label: 'GRBL 设置', value: '\$100=${newSteps.toStringAsFixed(2)} / \$101=${newSteps.toStringAsFixed(2)}', icon: Icons.settings),
            ],
          ),
          TsigSpace.vLg,
          const TsigToolIntro(
            text: '先回原点，发送 G0 X100 F1000（或你选择的距离），用尺子测量实际位移填入。校准后记得保存机器设置；X/Y 轴通常分别校准。',
            chips: [('GRBL \$100/\$101', TsigTone.primary), ('谨慎写入', TsigTone.warning)],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pen presets
// ---------------------------------------------------------------------------

class PenPresetToolPage extends StatelessWidget {
  const PenPresetToolPage({super.key});

  static const presets = <(String, PenKind, double, double, double, double, double, String)>[
    ('GRBL 舵机笔（常见）', PenKind.servo, 50, 0, 3000, 200, 200, 'M3 S{down} / M5'),
    ('GRBL 激光', PenKind.laser, 50, 0, 3000, 0, 0, 'M3 S{power} / M5'),
    ('GRBL 步进 Z 轴', PenKind.stepper, 0, 2, 3000, 200, 200, 'G1 G90 Z{z} F{zSpeed}'),
    ('GRBL Servo_bachin', PenKind.servoBachin, 12000, 18000, 3000, 200, 200, 'M3 S{up/down}'),
    ('Marlin 舵机', PenKind.servo, 50, 0, 3000, 200, 200, 'M280 P0 S{down}'),
    ('Marlin 步进 Z', PenKind.stepper, 0, 2, 3000, 200, 200, 'G1 G90 Z{z} F{zSpeed}'),
    ('Marlin 挤出机 E', PenKind.eStepper, 0, 2, 3000, 200, 200, 'G1 G90 E{e} F{zSpeed}'),
    ('Marlin 风扇', PenKind.fan, 0, 0, 3000, 200, 200, 'M106 S{power} / M107'),
    ('EBB / AxiDraw', PenKind.ebb, 12000, 18000, 0, 200, 200, 'SP,0/1,{delay}'),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    return TsigToolScaffold(
      title: '笔控预设',
      subtitle: '按固件与笔控类型套用抬落笔参数',
      icon: Icons.draw_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigSectionCard(
            title: '当前笔控',
            subtitle: '${state.profile.firmware.title} · ${state.profile.pen.kind.title}',
            trailing: TsigPill('抬 ${state.profile.pen.upValue.toStringAsFixed(0)} / 落 ${state.profile.pen.downValue.toStringAsFixed(0)}', tone: TsigTone.primary),
            child: TsigKeyValueList(
              items: [
                ('抬笔值', state.profile.pen.upValue.toStringAsFixed(1)),
                ('落笔值', state.profile.pen.downValue.toStringAsFixed(1)),
                ('Z 速度', '${state.profile.pen.zSpeed.toStringAsFixed(0)} mm/min'),
                ('落笔延时', '${state.profile.pen.dwellDownMs.toStringAsFixed(0)} ms'),
                ('抬笔延时', '${state.profile.pen.dwellUpMs.toStringAsFixed(0)} ms'),
              ],
            ),
          ),
          TsigSpace.vLg,
          for (var i = 0; i < presets.length; i++) ...[
            if (i > 0) TsigSpace.vMd,
            Builder(builder: (context) {
              final p = presets[i];
              final selected = state.profile.pen.kind == p.$2 &&
                  (state.profile.pen.upValue - p.$3).abs() < 0.5 &&
                  (state.profile.pen.downValue - p.$4).abs() < 0.5;
              return TsigCard(
                selected: selected,
                onTap: () {
                  final profile = state.profile;
                  final pen = PenConfig(
                    kind: p.$2,
                    upValue: p.$3,
                    downValue: p.$4,
                    zSpeed: p.$5,
                    dwellUpMs: p.$6,
                    dwellDownMs: p.$7,
                  );
                  context.read<WorkspaceController>().setProfile(profile.copyWith(pen: pen));
                  showTsigSuccess(context, '已套用：${p.$1}');
                },
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        borderRadius: TsigShapes.rMd,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        p.$2 == PenKind.laser
                            ? Icons.flashlight_on
                            : p.$2 == PenKind.fan
                                ? Icons.air
                                : p.$2 == PenKind.stepper || p.$2 == PenKind.eStepper
                                    ? Icons.height
                                    : Icons.draw_outlined,
                        color: Theme.of(context).colorScheme.onSecondaryContainer,
                      ),
                    ),
                    TsigSpace.hMd,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.$1, style: Theme.of(context).textTheme.titleSmallEmphasized),
                          TsigSpace.vXxs,
                          Text('${p.$2.title} · ${p.$8}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                        ],
                      ),
                    ),
                    if (selected) Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary),
                  ],
                ),
              );
            }),
          ],
          TsigSpace.vLg,
          const TsigToolIntro(
            text: '预设只是常用起点；真实舵机角度、Z 高度与延时需要结合纸张厚度、笔压与机器结构微调。修改会立即写入机器配置。',
            chips: [('可继续微调', TsigTone.neutral), ('写配置', TsigTone.warning)],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// About / protocol
// ---------------------------------------------------------------------------

class AboutToolPage extends StatelessWidget {
  const AboutToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return TsigToolScaffold(
      title: '关于与协议',
      subtitle: 'TSIG v0.1.0 · Flutter · MD3E',
      icon: Icons.info_outline,
      tone: TsigTone.neutral,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigCard(
            padding: const EdgeInsets.all(TsigSpace.xl),
            child: Column(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: TsigShapes.rXl),
                  alignment: Alignment.center,
                  child: Text('金', style: theme.textTheme.displaySmallEmphasized?.copyWith(color: scheme.onPrimaryContainer)),
                ),
                TsigSpace.vLg,
                Text('TSIG · 点石成金', style: theme.textTheme.headlineMediumEmphasized),
                TsigSpace.vXs,
                Text('Transmuting Stone into Gold', style: theme.textTheme.bodyMedium?.copyWith(color: scheme.primary, letterSpacing: 1.2)),
                TsigSpace.vMd,
                Wrap(
                  spacing: TsigSpace.sm,
                  runSpacing: TsigSpace.sm,
                  alignment: WrapAlignment.center,
                  children: const [
                    TsigPill('v0.1.0', tone: TsigTone.primary),
                    TsigPill('Flutter', tone: TsigTone.secondary),
                    TsigPill('MD3E', tone: TsigTone.tertiary),
                    TsigPill('离线优先', tone: TsigTone.neutral),
                  ],
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '可信度分级',
            subtitle: '白皮书中的每条结论都带证据等级',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CredibilityRow(letter: 'A', title: '已验证', body: 'GRBL / Marlin / EBB 官方规范；样本二进制与 CI 反编译直接验证。', tone: TsigTone.tertiary),
                TsigSpace.vMd,
                _CredibilityRow(letter: 'B', title: '社区交叉验证', body: '至少两个独立开源实现一致（CNCDraw、writing-machine、kvenjoy_utils 等）。', tone: TsigTone.secondary),
                TsigSpace.vMd,
                _CredibilityRow(letter: 'C', title: '推导 / 扩展', body: 'TSIG-OFF 二进制帧、UDP 发现、断点续写检查点、自适应窗口；默认关闭或可回退。', tone: TsigTone.warning),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '文档索引',
            child: TsigListCard(
              children: const [
                ListTile(leading: Icon(Icons.article_outlined), title: Text('通信协议白皮书'), subtitle: Text('docs/whitepaper/TSIG-Protocol-Whitepaper.md')),
                ListTile(leading: Icon(Icons.font_download_outlined), title: Text('gfont 格式规范'), subtitle: Text('docs/whitepaper/gfont-format.md')),
                ListTile(leading: Icon(Icons.verified_outlined), title: Text('可信度与来源'), subtitle: Text('docs/whitepaper/CREDIBILITY.md')),
                ListTile(leading: Icon(Icons.list_alt_outlined), title: Text('功能总表'), subtitle: Text('docs/FEATURES.md')),
                ListTile(leading: Icon(Icons.account_tree_outlined), title: Text('架构设计'), subtitle: Text('docs/ARCHITECTURE.md')),
              ],
            ),
          ),
          TsigSpace.vLg,
          const TsigToolIntro(
            text: 'TSIG 与奎享科技（Kvenjoy）无隶属关系；gfont 格式与 KDraw 行为研究来自公开资源与社区开源实现，详见可信度档案。',
            chips: [('独立项目', TsigTone.neutral)],
          ),
        ],
      ),
    );
  }
}

class _CredibilityRow extends StatelessWidget {
  final String letter;
  final String title;
  final String body;
  final TsigTone tone;

  const _CredibilityRow({required this.letter, required this.title, required this.body, required this.tone});

  @override
  Widget build(BuildContext context) {
    final roles = TsigTones.of(context, tone);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(color: roles.container, borderRadius: TsigShapes.rMd),
          alignment: Alignment.center,
          child: Text(letter, style: Theme.of(context).textTheme.titleMediumEmphasized?.copyWith(color: roles.onContainer)),
        ),
        TsigSpace.hMd,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleSmallEmphasized),
              TsigSpace.vXxs,
              Text(body, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      ],
    );
  }
}

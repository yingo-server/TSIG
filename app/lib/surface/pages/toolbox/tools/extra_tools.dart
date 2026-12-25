/// Extra reference tools and an MD3E component gallery.
library;

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../controller/workspace_controller.dart';
import '../../../../domain/protocol/dialects.dart';
import '../../../../domain/protocol/job_streamer.dart';
import '../../../../domain/protocol/machine_models.dart';
import '../../../view/data/tsig_data.dart';
import '../../../view/feedback/tsig_feedback.dart';
import '../../../view/foundation/tsig_buttons.dart';
import '../../../view/foundation/tsig_surface.dart';
import '../../../view/inputs/tsig_inputs.dart';
import '../../../view/layout/tsig_layout.dart';
import '../../../view/motion/tsig_motion.dart';
import '../../../view/tokens/tsig_tokens.dart';
import '../../../view/tokens/tsig_tones.dart';
import '../tool_registry.dart';

// ---------------------------------------------------------------------------
// G-code quick reference
// ---------------------------------------------------------------------------

class GcodeQuickRefToolPage extends StatelessWidget {
  const GcodeQuickRefToolPage({super.key});

  static const rows = <(String, String, String)>[
    ('G0', '快速定位（空走）', '不落笔移动，速度由 F 指定'),
    ('G1', '直线插补（走笔）', '落笔绘制直线段'),
    ('G2 / G3', '顺 / 逆时针圆弧', 'GRBL 支持 I/J 或 R 参数'),
    ('G4', '延时', 'GRBL 单位为秒，Marlin 为毫秒'),
    ('G21', '毫米单位', '作业开头发送'),
    ('G28', '回机械原点', '需要限位开关支持'),
    ('G90', '绝对坐标', '最常用坐标系'),
    ('G91', '相对坐标', '点动常用；作业结束前切回 G90'),
    ('G92', '设置当前位置', 'G92 X0 Y0 设为工作原点'),
    ('M3', '主轴 / 笔控开', 'Servo / Laser 的落笔'),
    ('M5', '主轴 / 笔控关', '抬笔'),
    ('M280', 'Marlin 舵机', 'M280 P0 S{角度}'),
    ('M106 / M107', 'Marlin 风扇开 / 关', '可用于风扇笔控'),
    ('M115', 'Marlin 固件信息', '握手命令'),
    ('\$J=', 'GRBL 点动', '\$J=G91 G21 X10 Y0 F3000'),
    ('?', 'GRBL 实时状态', '返回 <Idle|MPos:...>'),
    ('! / ~', 'GRBL 暂停 / 继续', '实时字节，不需要换行'),
    ('\$X', 'GRBL 解锁 Alarm', '确认机械安全后使用'),
  ];

  @override
  Widget build(BuildContext context) {
    return TsigToolScaffold(
      title: 'G-code 速查',
      subtitle: '常用 G / M 指令与含义',
      icon: Icons.menu_book_outlined,
      tone: TsigTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigDataTable(
            columns: const ['指令', '名称', '说明'],
            rows: [for (final r in rows) [r.$1, r.$2, r.$3]],
          ),
          TsigSpace.vLg,
          const TsigToolIntro(
            text: '不同方言的 G4 延时单位不同：GRBL 为秒，Marlin / K_AT 为毫秒。TSIG 的 Dwell 动作以秒表示，由方言负责换算。',
            chips: [('GRBL', TsigTone.primary), ('Marlin', TsigTone.secondary), ('EBB', TsigTone.tertiary)],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Job summary
// ---------------------------------------------------------------------------

class JobSummaryToolPage extends StatelessWidget {
  const JobSummaryToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final path = state.toolpath;
    if (path == null) {
      return const TsigToolScaffold(title: '作业摘要', icon: Icons.receipt_long_outlined, child: TsigEmptyState(title: '还没有排版内容', body: '先在创作台生成路径。'));
    }
    final dialect = dialectFor(state.profile.firmware);
    final lines = dialect.compileToolpath(path, state.profile);
    final bytes = lines.fold<int>(0, (s, l) => s + l.byteLength);
    final chunks = (bytes / 1024).ceil();
    final est = path.estimateSeconds(state.profile);
    return TsigToolScaffold(
      title: '作业摘要',
      subtitle: '编译后的行数、字节、流控模式与预计时间',
      icon: Icons.receipt_long_outlined,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigMetricGrid(
            minItemWidth: 170,
            children: [
              TsigStatCard(label: '命令行数', value: '${lines.length}', icon: Icons.format_list_numbered, tone: TsigTone.primary),
              TsigStatCard(label: '作业字节', value: '$bytes', unit: 'B', icon: Icons.data_usage, tone: TsigTone.secondary),
              TsigStatCard(label: '约合', value: (bytes / 1024).toStringAsFixed(1), unit: 'KB', icon: Icons.storage, tone: TsigTone.tertiary),
              TsigStatCard(label: '预计时间', value: est.toStringAsFixed(1), unit: 's', icon: Icons.timer_outlined, tone: TsigTone.primary),
              TsigStatCard(label: '固件方言', value: state.profile.firmware.title, icon: Icons.memory, tone: TsigTone.neutral),
              TsigStatCard(label: '流控模式', value: dialect.capabilities.characterCounting ? '字符计数' : '逐行 ACK', icon: Icons.swap_vert, tone: TsigTone.tertiary),
            ],
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: '开始 / 结束序列',
            subtitle: '由方言自动生成',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TsigCodeBlock(
                  title: '前 24 行',
                  code: lines.take(24).map((l) => l.text).join('\n'),
                  maxHeight: 240,
                  showLineNumbers: true,
                ),
                TsigSpace.vMd,
                TsigCodeBlock(
                  title: '后 12 行',
                  code: lines.length <= 12 ? lines.map((l) => l.text).join('\n') : lines.sublist(lines.length - 12).map((l) => l.text).join('\n'),
                  maxHeight: 160,
                  showLineNumbers: false,
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          const TsigToolIntro(
            text: '摘要只读：不会修改文本、路径或机器配置。实际发送时由 JobStreamer 按 127 字节字符预算流式发送，并记录检查点。',
            chips: [('只读', TsigTone.neutral), ('JobStreamer', TsigTone.primary)],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Theme roles & typography
// ---------------------------------------------------------------------------

class ThemeRolesToolPage extends StatelessWidget {
  const ThemeRolesToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final roles = <(String, Color, Color)>[
      ('primary', scheme.primary, scheme.onPrimary),
      ('primaryContainer', scheme.primaryContainer, scheme.onPrimaryContainer),
      ('secondary', scheme.secondary, scheme.onSecondary),
      ('secondaryContainer', scheme.secondaryContainer, scheme.onSecondaryContainer),
      ('tertiary', scheme.tertiary, scheme.onTertiary),
      ('tertiaryContainer', scheme.tertiaryContainer, scheme.onTertiaryContainer),
      ('error', scheme.error, scheme.onError),
      ('errorContainer', scheme.errorContainer, scheme.onErrorContainer),
      ('surface', scheme.surface, scheme.onSurface),
      ('surfaceContainerLow', scheme.surfaceContainerLow, scheme.onSurface),
      ('surfaceContainerHigh', scheme.surfaceContainerHigh, scheme.onSurface),
      ('surfaceContainerHighest', scheme.surfaceContainerHighest, scheme.onSurface),
      ('outline', scheme.outline, scheme.onSurface),
      ('outlineVariant', scheme.outlineVariant, scheme.onSurface),
    ];
    return TsigToolScaffold(
      title: 'MD3E 色彩角色',
      subtitle: '当前主题的全部 ColorScheme 角色（动态配色）',
      icon: Icons.palette_outlined,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigSectionCard(
            title: 'Seed 与变体',
            subtitle: 'ColorScheme.fromSeed(seed: 0xFFC9A227, dynamicSchemeVariant: expressive)',
            child: Wrap(
              spacing: TsigSpace.sm,
              runSpacing: TsigSpace.sm,
              children: [
                TsigPill('brightness ${scheme.brightness.name}', tone: TsigTone.primary),
                const TsigPill('contrast 0.00', tone: TsigTone.secondary),
                TsigPill('expressive', tone: TsigTone.tertiary),
                TsigPill('seed #C9A227', tone: TsigTone.neutral),
              ],
            ),
          ),
          TsigSpace.vLg,
          LayoutBuilder(builder: (context, c) {
            final cols = c.maxWidth >= 900 ? 3 : (c.maxWidth >= 560 ? 2 : 1);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: roles.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: TsigSpace.md,
                crossAxisSpacing: TsigSpace.md,
                childAspectRatio: 3.0,
              ),
              itemBuilder: (context, i) {
                final r = roles[i];
                return Container(
                  decoration: BoxDecoration(
                    color: r.$2,
                    borderRadius: TsigShapes.rMd,
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  padding: const EdgeInsets.all(TsigSpace.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(r.$1, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: r.$3)),
                      Text('#${r.$2.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: r.$3)),
                    ],
                  ),
                );
              },
            );
          }),
          TsigSpace.vLg,
          const TsigToolIntro(
            text: '页面不写裸色值；所有颜色从 ColorScheme 或 TsigTones 语义层读取，因此切换明暗主题或系统动态取色时会自动联动。',
            chips: [('MD3E 动态配色', TsigTone.primary)],
          ),
        ],
      ),
    );
  }
}

class TypographyToolPage extends StatelessWidget {
  const TypographyToolPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final items = <(String, TextStyle?, TextStyle?)>[
      ('displayLarge', t.displayLarge, t.displayLargeEmphasized),
      ('displayMedium', t.displayMedium, t.displayMediumEmphasized),
      ('displaySmall', t.displaySmall, t.displaySmallEmphasized),
      ('headlineLarge', t.headlineLarge, t.headlineLargeEmphasized),
      ('headlineMedium', t.headlineMedium, t.headlineMediumEmphasized),
      ('headlineSmall', t.headlineSmall, t.headlineSmallEmphasized),
      ('titleLarge', t.titleLarge, t.titleLargeEmphasized),
      ('titleMedium', t.titleMedium, t.titleMediumEmphasized),
      ('titleSmall', t.titleSmall, t.titleSmallEmphasized),
      ('bodyLarge', t.bodyLarge, t.bodyLargeEmphasized),
      ('bodyMedium', t.bodyMedium, t.bodyMediumEmphasized),
      ('bodySmall', t.bodySmall, t.bodySmallEmphasized),
      ('labelLarge', t.labelLarge, t.labelLargeEmphasized),
      ('labelMedium', t.labelMedium, t.labelMediumEmphasized),
      ('labelSmall', t.labelSmall, t.labelSmallEmphasized),
    ];
    return TsigToolScaffold(
      title: 'MD3E 字阶',
      subtitle: 'Typography.material2025 — 15 级基础字阶 + 强调变体',
      icon: Icons.text_format,
      tone: TsigTone.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final e in items) ...[
            TsigSectionCard(
              title: e.$1,
              subtitle: '${e.$2?.fontSize?.toStringAsFixed(0) ?? '—'} / ${e.$2?.height?.toStringAsFixed(2) ?? '—'} · ${e.$2?.fontWeight?.value ?? '—'}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('点石成金 Transmuting Stone into Gold', style: e.$2, maxLines: 1, overflow: TextOverflow.ellipsis),
                  TsigSpace.vSm,
                  Text('点石成金 Transmuting Stone into Gold', style: e.$3, maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            TsigSpace.vMd,
          ],
          const TsigToolIntro(
            text: '强调变体（*Emphasized）来自 Material 3 Expressive，字号与基础字阶一致，字重与字距更强，适合选中项、标题与按钮。',
            chips: [('material2025', TsigTone.primary), ('15×2 样式', TsigTone.secondary)],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Motion lab & component gallery
// ---------------------------------------------------------------------------

class MotionLabToolPage extends StatefulWidget {
  const MotionLabToolPage({super.key});

  @override
  State<MotionLabToolPage> createState() => _MotionLabToolPageState();
}

class _MotionLabToolPageState extends State<MotionLabToolPage> {
  bool _play = true;
  double _progress = 0.4;
  int _counter = 0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TsigToolScaffold(
      title: 'MD3E 动效实验室',
      subtitle: 'Springs.expressive*、LoadingIndicator、进度与按压反馈',
      icon: Icons.animation,
      tone: TsigTone.tertiary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigSectionCard(
            title: 'Expressive spring reveal',
            subtitle: 'TsigReveal · Springs.expressiveDefaultSpatial',
            trailing: TsigTextButton(
              label: '重播',
              icon: Icons.replay,
              onPressed: () => setState(() => _play = !_play),
            ),
            child: TsigReveal(
              play: _play,
              child: Container(
                height: 96,
                decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: TsigShapes.rLg),
                alignment: Alignment.center,
                child: Text('点石成金 · Reveal', style: Theme.of(context).textTheme.titleLargeEmphasized?.copyWith(color: scheme.onPrimaryContainer)),
              ),
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: 'Loading indicators',
            subtitle: 'MD3E LoadingIndicator / .contained',
            child: Wrap(
              spacing: TsigSpace.xl,
              runSpacing: TsigSpace.lg,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const SizedBox(width: 48, height: 48, child: LoadingIndicator()),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: TsigShapes.rLg),
                  alignment: Alignment.center,
                  child: const SizedBox(width: 44, height: 44, child: LoadingIndicator()),
                ),
                const LoadingIndicator.contained(),
                Column(
                  children: [
                    const LoadingIndicator(value: 0.4),
                    TsigSpace.vXs,
                    const LoadingIndicator(value: 0.8),
                  ],
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: 'Determinate progress',
            subtitle: 'LoadingIndicator(value: 0..1)',
            child: Column(
              children: [
                Slider(
                  value: _progress,
                  onChanged: (v) => setState(() => _progress = v),
                ),
                TsigSpace.vSm,
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    LoadingIndicator(value: _progress),
                    TsigSpace.hLg,
                    Text('${(_progress * 100).toStringAsFixed(0)}%', style: Theme.of(context).textTheme.headlineSmallEmphasized),
                  ],
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: 'Pressable scale',
            subtitle: 'TsigPressable · 0.985·AnimatedScale(fast)',
            child: TsigPressable(
              onTap: () {
                setState(() => _counter++);
                showTsigSnack(context, '按压反馈已触发 × $_counter');
              },
              child: TsigCard(
                variant: TsigCardVariant.tonal,
                child: Row(
                  children: [
                    Icon(Icons.touch_app_outlined, color: scheme.onSecondaryContainer),
                    TsigSpace.hMd,
                    Expanded(
                      child: Text('点我 · 已按压 $_counter 次', style: Theme.of(context).textTheme.titleSmallEmphasized?.copyWith(color: scheme.onSecondaryContainer)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          TsigSpace.vLg,
          const TsigToolIntro(
            text: 'TSIG 的动效全部由 MD3E 弹簧（Springs.expressiveSpatial / Effects）与 FadeForwardsPageTransitionsBuilder 承载；不使用玻璃、模糊或自绘装饰。',
            chips: [('Springs.expressive*', TsigTone.primary), ('FadeForwards', TsigTone.secondary)],
          ),
        ],
      ),
    );
  }
}

class ComponentGalleryToolPage extends StatefulWidget {
  const ComponentGalleryToolPage({super.key});

  @override
  State<ComponentGalleryToolPage> createState() => _ComponentGalleryToolPageState();
}

class _ComponentGalleryToolPageState extends State<ComponentGalleryToolPage> {
  bool _switch = true;
  bool _check = false;
  String _seg = 'A';
  final Set<String> _filters = {'甲'};
  double _slider = 42;
  double _number = 12.5;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TsigToolScaffold(
      title: 'MD3E 组件画廊',
      subtitle: 'TSIG 使用的全部 Material 3 Expressive 组件与变体',
      icon: Icons.widgets_outlined,
      tone: TsigTone.primary,
      maxWidth: 1200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TsigSectionCard(
            title: 'Buttons',
            subtitle: 'Filled / tonal / outlined / text / elevated · expressive size variants',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TsigButtonBar(children: [
                  TsigFilledButton(label: '开始书写', icon: Icons.play_arrow, onPressed: () {}),
                  TsigFilledButton(label: 'Tonal', tonal: true, icon: Icons.tune, onPressed: () {}),
                  TsigOutlinedButton(label: 'Outlined', icon: Icons.settings_outlined, onPressed: () {}),
                  TsigTextButton(label: 'Text', onPressed: () {}),
                  TsigElevatedButton(label: 'Elevated', onPressed: () {}),
                ]),
                TsigSpace.vMd,
                TsigButtonBar(children: [
                  TsigFilledButton(label: 'xSmall', size: TsigButtonSize.xSmall, onPressed: () {}),
                  TsigFilledButton(label: 'Small', size: TsigButtonSize.small, onPressed: () {}),
                  TsigFilledButton(label: 'Medium', size: TsigButtonSize.medium, onPressed: () {}),
                  TsigFilledButton(label: 'Large', size: TsigButtonSize.large, onPressed: () {}),
                  TsigFilledButton(label: 'xLarge', size: TsigButtonSize.xLarge, onPressed: () {}),
                ]),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: 'Icon buttons & FAB',
            subtitle: 'MD3E sizeVariant / shapeVariant',
            child: Wrap(
              spacing: TsigSpace.sm,
              runSpacing: TsigSpace.sm,
              children: [
                TsigIconAction(icon: Icons.search, tooltip: '搜索', onPressed: () {}),
                TsigIconAction(icon: Icons.edit_outlined, tooltip: '编辑', tonal: true, onPressed: () {}),
                TsigIconAction(icon: Icons.add, tooltip: '添加', filled: true, onPressed: () {}),
                TsigIconAction(icon: Icons.share_outlined, tooltip: '分享', outlined: true, onPressed: () {}),
                TsigIconAction(icon: Icons.more_horiz, tooltip: '更多', size: TsigButtonSize.large, onPressed: () {}),
                TsigFab(icon: Icons.brush, label: '创作', onPressed: () {}),
                TsigFab(icon: Icons.add, square: true, onPressed: () {}),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: 'Inputs',
            subtitle: 'TextField · dropdown · slider · switch · checkbox · segmented · filter chips',
            child: Column(
              children: [
                const TsigTextField(label: '文本输入', hint: '输入一些文字', prefixIcon: Icons.edit_outlined, helper: '支持 helper 与 errorText'),
                TsigSpace.vMd,
                TsigDropdownField<String>(
                  label: '下拉选择',
                  value: _seg,
                  items: const ['A', 'B', 'C'],
                  labelOf: (v) => '选项 $v',
                  onChanged: (v) => setState(() => _seg = v),
                ),
                TsigSpace.vMd,
                TsigSliderField(
                  label: '滑块',
                  value: _slider,
                  min: 0,
                  max: 100,
                  format: (v) => v.toStringAsFixed(0),
                  onChanged: (v) => setState(() => _slider = v),
                ),
                TsigSpace.vMd,
                TsigNumberField(
                  label: '数字输入',
                  value: _number,
                  onChanged: (v) => setState(() => _number = v),
                ),
                TsigSpace.vMd,
                TsigSwitchField(title: '开关', subtitle: 'SwitchListTile', value: _switch, onChanged: (v) => setState(() => _switch = v)),
                TsigCheckboxField(title: '复选', value: _check, onChanged: (v) => setState(() => _check = v ?? false)),
                TsigSpace.vMd,
                TsigSegmentedField<String>(
                  options: const [('A', '甲', Icons.looks_one_outlined), ('B', '乙', Icons.looks_two_outlined), ('C', '丙', Icons.looks_3_outlined)],
                  selected: _seg,
                  onChanged: (v) => setState(() => _seg = v),
                  expanded: true,
                ),
                TsigSpace.vMd,
                Align(
                  alignment: Alignment.centerLeft,
                  child: TsigFilterChipBar<String>(
                    options: const [('甲', '甲'), ('乙', '乙'), ('丙', '丙'), ('丁', '丁')],
                    selected: _filters,
                    onChanged: (v) => setState(() {
                      _filters
                        ..clear()
                        ..addAll(v);
                    }),
                  ),
                ),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: 'Cards & states',
            subtitle: 'Filled / outlined / elevated / tonal + empty / error / loading',
            child: Column(
              children: [
                TsigMetricGrid(
                  children: [
                    TsigStatCard(label: '已加载字库', value: '2', icon: Icons.font_download_outlined, tone: TsigTone.primary),
                    TsigStatCard(label: '排入字形', value: '128', icon: Icons.text_fields, tone: TsigTone.secondary),
                    TsigStatCard(label: '走笔长度', value: '1,204', unit: 'mm', icon: Icons.draw_outlined, tone: TsigTone.tertiary),
                  ],
                ),
                TsigSpace.vMd,
                TsigBanner(message: '这是一条信息横幅（info）', title: '提示', tone: TsigTone.info),
                TsigSpace.vSm,
                TsigBanner(message: '这是一条成功横幅（success）', title: '完成', tone: TsigTone.success),
                TsigSpace.vSm,
                TsigBanner(message: '这是一条警告横幅（warning）', title: '注意', tone: TsigTone.warning),
                TsigSpace.vSm,
                TsigBanner(message: '这是一条错误横幅（danger）', title: '错误', tone: TsigTone.danger),
                TsigSpace.vMd,
                TsigEmptyState(compact: true, title: '空状态', body: '没有内容时使用 TsigEmptyState。'),
                TsigSpace.vMd,
                const Center(child: TsigLoadingState(label: 'MD3E LoadingIndicator.contained')),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: 'Data display',
            subtitle: 'Pill / meter / bar meter / timeline / code / table',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: TsigSpace.sm,
                  runSpacing: TsigSpace.sm,
                  children: const [
                    TsigPill('neutral', tone: TsigTone.neutral),
                    TsigPill('primary', tone: TsigTone.primary),
                    TsigPill('secondary', tone: TsigTone.secondary),
                    TsigPill('tertiary', tone: TsigTone.tertiary),
                    TsigPill('success', tone: TsigTone.success),
                    TsigPill('warning', tone: TsigTone.warning),
                    TsigPill('danger', tone: TsigTone.danger),
                  ],
                ),
                TsigSpace.vMd,
                TsigProgressRow(label: '进度 42%', value: 0.42, trailing: '42%'),
                TsigSpace.vMd,
                TsigBarMeter(values: const [3, 7, 4, 9, 6, 11, 8], labels: const ['一', '二', '三', '四', '五', '六', '日']),
                TsigSpace.vMd,
                const TsigTimeline(items: [
                  TsigTimelineItem(title: '握手完成', subtitle: 'GRBL 1.1h · 字符计数', time: '10:21', tone: TsigTone.success),
                  TsigTimelineItem(title: '开始作业', subtitle: '1204 行', time: '10:21', tone: TsigTone.primary),
                  TsigTimelineItem(title: '作业完成', subtitle: '用时 42s', time: '10:22', tone: TsigTone.tertiary),
                ]),
                TsigSpace.vMd,
                const TsigCodeBlock(code: 'G21\nG90\nG0 X0 Y0 F3000\nM3 S1000\nG1 X50 Y0 F1500', title: 'G-code', showLineNumbers: true),
                TsigSpace.vMd,
                const TsigDataTable(columns: ['键', '值'], rows: [['状态', '就绪'], ['固件', 'GRBL 1.1h'], ['流控', '字符计数']]),
              ],
            ),
          ),
          TsigSpace.vLg,
          TsigSectionCard(
            title: 'Motion & overlays',
            subtitle: 'TsigReveal / pressable / snackbar / dialog / sheet',
            child: TsigButtonBar(children: [
              TsigFilledButton(label: 'SnackBar', tonal: true, onPressed: () => showTsigSnack(context, 'MD3E SnackBar')),
              TsigOutlinedButton(
                label: 'Confirm dialog',
                onPressed: () => showTsigConfirmDialog(context, title: '确认操作', message: '这是 MD3E 对话框示例。'),
              ),
              TsigOutlinedButton(
                label: 'Bottom sheet',
                onPressed: () => showTsigSheet<void>(
                  context,
                  title: 'MD3E Bottom Sheet',
                  subtitle: '使用 28dp 顶部圆角与拖拽把手',
                  builder: (ctx) => ListView(
                    padding: const EdgeInsets.all(TsigSpace.xl),
                    children: const [
                      TsigBanner(message: 'Sheet 内容可以是任意 MD3E 组件。', tone: TsigTone.info),
                      SizedBox(height: TsigSpace.lg),
                      TsigKeyValueList(items: [('圆角', '28 dp'), ('把手', 'showDragHandle'), ('高度', 'FractionallySizedBox 0.92')]),
                    ],
                  ),
                ),
              ),
            ]),
          ),
          TsigSpace.vLg,
          const TsigToolIntro(
            text: '本画廊只使用 Material 3 Expressive：无玻璃模糊、无自定义装饰绘制、无裸色值、无裸圆角；组件主题统一在 theme.dart 中配置。',
            chips: [('MD3E only', TsigTone.primary), ('全组件', TsigTone.secondary)],
          ),
        ],
      ),
    );
  }
}

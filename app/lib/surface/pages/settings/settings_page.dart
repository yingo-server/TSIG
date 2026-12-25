/// MD3E settings — appearance, studio defaults, machine, protocol and data.
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../controller/workspace_controller.dart';
import '../../../domain/layout/layout_engine.dart';
import '../../../domain/protocol/machine_models.dart';
import '../../view/feedback/tsig_feedback.dart';
import '../../view/foundation/tsig_buttons.dart';
import '../../view/foundation/tsig_surface.dart';
import '../../view/inputs/tsig_inputs.dart';
import '../../view/layout/tsig_layout.dart';
import '../../view/tokens/tsig_tokens.dart';
import '../../view/tokens/tsig_tones.dart';
import '../toolbox/tool_catalog.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  int _tab = 0;
  bool _autoSave = true;
  bool _confirmExit = true;
  bool _largeText = false;
  bool _haptics = true;
  bool _sound = false;
  bool _compactDensity = false;
  bool _offlineFirst = true;
  String _language = '简体中文';

  static const _tabs = ['常规', '外观', '创作台', '机器', '协议', '数据', '关于'];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final window = TsigBreakpoints.of(MediaQuery.sizeOf(context).width);
    final wide = window != TsigWindowSize.compact;
    return TsigPageScaffold(
      title: '设置',
      subtitle: 'TSIG v0.1.0 · MD3E',
      showBack: true,
      actions: [
        TsigTextButton(
          label: '保存',
          icon: Icons.save_outlined,
          onPressed: () {
            state.persist();
            showTsigSuccess(context, '设置已保存到本机');
          },
        ),
        TsigSpace.hXs,
      ],
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 220,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(TsigSpace.lg),
                    child: Column(
                      children: [
                        for (var i = 0; i < _tabs.length; i++)
                          _SettingsNavItem(
                            label: _tabs[i],
                            icon: _tabIcon(i),
                            selected: _tab == i,
                            onTap: () => setState(() => _tab = i),
                          ),
                      ],
                    ),
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: _tabBody(state)),
              ],
            )
          : Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: TsigSpace.lg, vertical: TsigSpace.sm),
                  child: Row(
                    children: [
                      for (var i = 0; i < _tabs.length; i++) ...[
                        ChoiceChip(
                          label: Text(_tabs[i]),
                          selected: _tab == i,
                          onSelected: (_) => setState(() => _tab = i),
                        ),
                        TsigSpace.hSm,
                      ],
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(child: _tabBody(state)),
              ],
            ),
    );
  }

  IconData _tabIcon(int i) {
    switch (i) {
      case 0:
        return Icons.tune;
      case 1:
        return Icons.palette_outlined;
      case 2:
        return Icons.brush_outlined;
      case 3:
        return Icons.print_outlined;
      case 4:
        return Icons.memory;
      case 5:
        return Icons.storage_outlined;
      default:
        return Icons.info_outline;
    }
  }

  Widget _tabBody(WorkspaceController state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(TsigSpace.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              switch (_tab) {
                0 => _generalTab(state),
                1 => _appearanceTab(state),
                2 => _studioTab(state),
                3 => _machineTab(state),
                4 => _protocolTab(state),
                5 => _dataTab(state),
                _ => _aboutTab(state),
              },
            ],
          ),
        ),
      ),
    );
  }

  Widget _generalTab(WorkspaceController state) {
    return Column(
      children: [
        TsigFormSection(
          title: '语言与输入',
          subtitle: '界面语言与输入偏好',
          icon: Icons.language,
          children: [
            TsigDropdownField<String>(
              label: '界面语言',
              value: _language,
              items: const ['简体中文', '繁體中文', 'English', '日本語'],
              labelOf: (v) => v,
              onChanged: (v) => setState(() => _language = v),
            ),
            TsigSwitchField(
              title: '自动保存设置',
              subtitle: '修改参数后自动写入本机偏好',
              icon: Icons.save_outlined,
              value: _autoSave,
              onChanged: (v) => setState(() => _autoSave = v),
            ),
            TsigSwitchField(
              title: '退出前确认',
              subtitle: '有未保存作业时弹出确认',
              icon: Icons.exit_to_app_outlined,
              value: _confirmExit,
              onChanged: (v) => setState(() => _confirmExit = v),
            ),
          ],
        ),
        TsigSpace.vLg,
        TsigFormSection(
          title: '交互与反馈',
          subtitle: '触感、声音与密度',
          icon: Icons.touch_app_outlined,
          children: [
            TsigSwitchField(
              title: '触感反馈',
              subtitle: '按压卡片与按钮时反馈',
              icon: Icons.vibration,
              value: _haptics,
              onChanged: (v) => setState(() => _haptics = v),
            ),
            TsigSwitchField(
              title: '操作提示音',
              subtitle: '作业完成与错误提示音',
              icon: Icons.volume_up_outlined,
              value: _sound,
              onChanged: (v) => setState(() => _sound = v),
            ),
            TsigSwitchField(
              title: '紧凑密度',
              subtitle: '桌面端显示更多内容',
              icon: Icons.density_small_outlined,
              value: _compactDensity,
              onChanged: (v) => setState(() => _compactDensity = v),
            ),
            TsigSwitchField(
              title: '大字号无障碍',
              subtitle: '跟随系统字号放大',
              icon: Icons.accessibility_new,
              value: _largeText,
              onChanged: (v) => setState(() => _largeText = v),
            ),
          ],
        ),
      ],
    );
  }

  Widget _appearanceTab(WorkspaceController state) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        TsigFormSection(
          title: 'MD3E 动态配色',
          subtitle: 'ColorScheme.fromSeed(seed: #C9A227, variant: expressive)',
          icon: Icons.palette_outlined,
          children: [
            const TsigBanner(
              tone: TsigTone.info,
              title: '只使用 MD3E 色彩角色',
              message: '页面不写裸色值。浅色与深色主题、系统动态取色都会自动改变这里的角色颜色。',
            ),
            Wrap(
              spacing: TsigSpace.sm,
              runSpacing: TsigSpace.sm,
              children: [
                _ColorRoleChip('primary', scheme.primary, scheme.onPrimary),
                _ColorRoleChip('primaryContainer', scheme.primaryContainer, scheme.onPrimaryContainer),
                _ColorRoleChip('secondary', scheme.secondary, scheme.onSecondary),
                _ColorRoleChip('secondaryContainer', scheme.secondaryContainer, scheme.onSecondaryContainer),
                _ColorRoleChip('tertiary', scheme.tertiary, scheme.onTertiary),
                _ColorRoleChip('tertiaryContainer', scheme.tertiaryContainer, scheme.onTertiaryContainer),
                _ColorRoleChip('error', scheme.error, scheme.onError),
                _ColorRoleChip('surface', scheme.surface, scheme.onSurface),
                _ColorRoleChip('surfaceContainerHigh', scheme.surfaceContainerHigh, scheme.onSurface),
              ],
            ),
          ],
        ),
        TsigSpace.vLg,
        TsigFormSection(
          title: '表面与层级',
          subtitle: 'MD3 surface container 色阶示例',
          icon: Icons.layers_outlined,
          children: [
            for (final entry in [
              ('surfaceContainerLowest', scheme.surfaceContainerLowest, scheme.onSurface),
              ('surfaceContainerLow', scheme.surfaceContainerLow, scheme.onSurface),
              ('surfaceContainer', scheme.surfaceContainer, scheme.onSurface),
              ('surfaceContainerHigh', scheme.surfaceContainerHigh, scheme.onSurface),
              ('surfaceContainerHighest', scheme.surfaceContainerHighest, scheme.onSurface),
            ])
              Container(
                margin: const EdgeInsets.only(bottom: TsigSpace.sm),
                padding: const EdgeInsets.symmetric(horizontal: TsigSpace.lg, vertical: TsigSpace.md),
                decoration: BoxDecoration(
                  color: entry.$2,
                  borderRadius: TsigShapes.rMd,
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(entry.$1, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: entry.$3))),
                    Text('前景 ${entry.$3.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: entry.$3)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _studioTab(WorkspaceController state) {
    final spec = state.textSpec;
    return Column(
      children: [
        TsigFormSection(
          title: '默认排版参数',
          subtitle: '修改后会立即反映到创作台',
          icon: Icons.brush_outlined,
          children: [
            TsigSliderField(
              label: '字号',
              value: spec.fontSizeMm.clamp(4, 60).toDouble(),
              min: 4,
              max: 60,
              divisions: 112,
              format: (v) => '${v.toStringAsFixed(1)} mm',
              onChanged: (v) => context.read<WorkspaceController>().setTextSpec(spec.copyWith(fontSizeMm: v)),
            ),
            TsigSliderField(
              label: '行距',
              value: spec.lineSpacingMm.clamp(0, 30).toDouble(),
              min: 0,
              max: 30,
              divisions: 60,
              format: (v) => '${v.toStringAsFixed(1)} mm',
              onChanged: (v) => context.read<WorkspaceController>().setTextSpec(spec.copyWith(lineSpacingMm: v)),
            ),
            TsigSliderField(
              label: '字距',
              value: spec.letterSpacingMm.clamp(-4, 20).toDouble(),
              min: -4,
              max: 20,
              divisions: 48,
              format: (v) => '${v.toStringAsFixed(1)} mm',
              onChanged: (v) => context.read<WorkspaceController>().setTextSpec(spec.copyWith(letterSpacingMm: v)),
            ),
            TsigSegmentedField<TextAlignH>(
              options: const [
                (TextAlignH.left, '左对齐', Icons.format_align_left),
                (TextAlignH.center, '居中', Icons.format_align_center),
                (TextAlignH.right, '右对齐', Icons.format_align_right),
              ],
              selected: spec.align,
              onChanged: (v) => context.read<WorkspaceController>().setTextSpec(spec.copyWith(align: v)),
              expanded: true,
            ),
          ],
        ),
        TsigSpace.vLg,
        TsigFormSection(
          title: '手写感与路径',
          subtitle: '抖动与笔画顺序',
          icon: Icons.gesture,
          children: [
            TsigSliderField(
              label: '位置抖动',
              value: spec.jitterMm.clamp(0, 3).toDouble(),
              min: 0,
              max: 3,
              divisions: 60,
              format: (v) => '${v.toStringAsFixed(2)} mm',
              onChanged: (v) => context.read<WorkspaceController>().setTextSpec(spec.copyWith(jitterMm: v)),
            ),
            TsigSliderField(
              label: '角度抖动',
              value: spec.jitterRotationDeg.clamp(0, 8).toDouble(),
              min: 0,
              max: 8,
              divisions: 32,
              format: (v) => '${v.toStringAsFixed(1)}°',
              onChanged: (v) => context.read<WorkspaceController>().setTextSpec(spec.copyWith(jitterRotationDeg: v)),
            ),
            TsigSwitchField(
              title: '优化笔画顺序',
              subtitle: '最近邻排序，可减少空走但改变笔顺',
              icon: Icons.auto_fix_high_outlined,
              value: state.optimizeOrder,
              onChanged: (v) => context.read<WorkspaceController>().setOptimizeOrder(v),
            ),
          ],
        ),
      ],
    );
  }

  Widget _machineTab(WorkspaceController state) {
    final profile = state.profile;
    void update(MachineProfile p) => context.read<WorkspaceController>().setProfile(p);
    return Column(
      children: [
        TsigFormSection(
          title: '默认机器',
          subtitle: '${profile.name} · ${profile.firmware.title} · ${profile.transport.title}',
          icon: Icons.print_outlined,
          children: [
            TsigTextField(
              label: '机器名称',
              controller: TextEditingController(text: profile.name),
              onChanged: (v) => update(profile.copyWith(name: v)),
            ),
            TsigDropdownField<FirmwareFamily>(
              label: '固件方言',
              value: profile.firmware,
              items: FirmwareFamily.values,
              labelOf: (f) => f.title,
              onChanged: (f) => update(profile.copyWith(firmware: f)),
            ),
            TsigDropdownField<TransportKind>(
              label: '传输',
              value: profile.transport,
              items: TransportKind.values,
              labelOf: (t) => t.title,
              onChanged: (t) => update(profile.copyWith(transport: t)),
            ),
          ],
        ),
        TsigSpace.vLg,
        TsigFormSection(
          title: '速度与进给',
          subtitle: '默认作业速度',
          icon: Icons.speed,
          children: [
            TsigSliderField(
              label: '走笔速度',
              value: profile.drawFeed.clamp(200, 6000).toDouble(),
              min: 200,
              max: 6000,
              divisions: 116,
              format: (v) => '${v.toStringAsFixed(0)} mm/min',
              onChanged: (v) => update(profile.copyWith(drawFeed: v)),
            ),
            TsigSliderField(
              label: '空走速度',
              value: profile.jogFeed.clamp(500, 12000).toDouble(),
              min: 500,
              max: 12000,
              divisions: 115,
              format: (v) => '${v.toStringAsFixed(0)} mm/min',
              onChanged: (v) => update(profile.copyWith(jogFeed: v)),
            ),
          ],
        ),
        TsigSpace.vLg,
        TsigFormSection(
          title: '笔控与原点',
          subtitle: '${profile.pen.kind.title}',
          icon: Icons.edit_outlined,
          children: [
            TsigDropdownField<PenKind>(
              label: '笔控类型',
              value: profile.pen.kind,
              items: PenKind.values,
              labelOf: (k) => k.title,
              onChanged: (k) => update(profile.copyWith(pen: profile.pen.copyWith(kind: k))),
            ),
            TsigNumberField(
              label: '抬笔值',
              value: profile.pen.upValue,
              min: 0,
              max: 30000,
              onChanged: (v) => update(profile.copyWith(pen: profile.pen.copyWith(upValue: v))),
            ),
            TsigNumberField(
              label: '落笔值',
              value: profile.pen.downValue,
              min: 0,
              max: 30000,
              onChanged: (v) => update(profile.copyWith(pen: profile.pen.copyWith(downValue: v))),
            ),
            TsigSwitchField(
              title: '开始时设置 G92 原点',
              value: profile.autoZero,
              onChanged: (v) => update(profile.copyWith(autoZero: v)),
            ),
            TsigSwitchField(
              title: '结束后回原点',
              value: profile.endHoming,
              onChanged: (v) => update(profile.copyWith(endHoming: v)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _protocolTab(WorkspaceController state) {
    final caps = state.device.capabilities;
    return Column(
      children: [
        TsigFormSection(
          title: '流控',
          subtitle: '当前方言：${state.profile.firmware.title}',
          icon: Icons.memory,
          children: [
            const TsigBanner(
              tone: TsigTone.info,
              title: 'GRBL 字符计数',
              message: 'RX 缓冲 128 字节，保留 1 字节，发送预算 127 字节。每收到 ok 按 FIFO 队首归还预算。',
            ),
            TsigKeyValueList(
              items: [
                ('字符计数', caps == null ? '连接后可知' : (caps.characterCounting ? '启用' : '关闭')),
                ('逐行重发', caps == null ? '连接后可知' : (caps.resendByLine ? '启用' : '关闭')),
                ('EBB 节流', caps == null ? '连接后可知' : (caps.ebbPacing ? '启用' : '关闭')),
                ('纸张传感', caps == null ? '连接后可知' : (caps.paperSensor ? '支持' : '不支持')),
                ('RX 缓冲', caps == null ? '—' : '${caps.rxBufferBytes} B'),
              ],
            ),
          ],
        ),
        TsigSpace.vLg,
        TsigFormSection(
          title: 'TSIG-OFF 扩展',
          subtitle: 'C 级扩展 · 需 HELLO 协商',
          icon: Icons.wifi_tethering,
          children: const [
            TsigBanner(
              tone: TsigTone.warning,
              title: '默认不启用',
              message: 'TSIG-OFF 是二进制帧协议，用于高延迟链路与离线主板。未通过 HELLO 协商时自动回退到文本行协议。',
            ),
            TsigKeyValueList(
              items: [
                ('帧头', '16 字节，大端'),
                ('校验', 'CRC32（IEEE 802.3）'),
                ('最大帧', '1400 字节（默认 MTU 1500）'),
                ('重传', 'NACK / 超时重发 / 窗口 4'),
                ('作业生命周期', 'BEGIN → CHUNK → END → START'),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _dataTab(WorkspaceController state) {
    return Column(
      children: [
        TsigFormSection(
          title: '本地数据',
          subtitle: '离线优先，数据保存在本机',
          icon: Icons.storage_outlined,
          children: [
            TsigKeyValueList(
              items: [
                ('已加载字库', '${state.fonts.length} 个'),
                ('当前文本', '${state.text.runes.length} 字符'),
                ('页数', '${state.layout?.pages.length ?? 0}'),
                ('机器配置', '${state.profile.name} · ${state.profile.endpoint}'),
                ('日志上限', '600 行（会话内）'),
                ('云同步', '未启用'),
              ],
            ),
            TsigSwitchField(
              title: '离线优先',
              subtitle: '不发起网络请求，所有数据留本机',
              icon: Icons.cloud_off_outlined,
              value: _offlineFirst,
              onChanged: (v) => setState(() => _offlineFirst = v),
            ),
            TsigButtonBar(children: [
              TsigOutlinedButton(
                label: '保存当前设置',
                icon: Icons.save_outlined,
                onPressed: () {
                  state.persist();
                  showTsigSuccess(context, '设置已保存');
                },
              ),
              TsigOutlinedButton(
                label: '恢复演示文本',
                icon: Icons.restart_alt,
                onPressed: () {
                  context.read<WorkspaceController>().setText('点石成金\nTransmuting Stone into Gold');
                  showTsigSnack(context, '已恢复演示文本');
                },
              ),
              TsigOutlinedButton(
                label: '恢复默认机器',
                icon: Icons.settings_backup_restore,
                onPressed: () {
                  context.read<WorkspaceController>().setProfile(const MachineProfile());
                  showTsigSnack(context, '机器配置已恢复默认');
                },
              ),
            ]),
          ],
        ),
        TsigSpace.vLg,
        const TsigFormSection(
          title: '隐私',
          subtitle: '不会上传字体、文本与机器配置',
          icon: Icons.privacy_tip_outlined,
          children: [
            TsigBanner(
              tone: TsigTone.info,
              title: '本地优先',
              message: 'TSIG 当前版本不包含登录与云同步；字体、排版与日志只保存在设备本地。',
            ),
          ],
        ),
      ],
    );
  }

  Widget _aboutTab(WorkspaceController state) {
    final tools = buildTsigTools();
    return Column(
      children: [
        TsigCard(
          variant: TsigCardVariant.tonal,
          tone: TsigTone.primary,
          padding: const EdgeInsets.all(TsigSpace.xl),
          child: Column(
            children: [
              Icon(Icons.auto_awesome, size: 56, color: Theme.of(context).colorScheme.primary),
              TsigSpace.vMd,
              Text('TSIG · 点石成金', style: Theme.of(context).textTheme.headlineSmallEmphasized),
              TsigSpace.vXs,
              Text('Transmuting Stone into Gold', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onPrimaryContainer, letterSpacing: 1.2)),
              TsigSpace.vMd,
              Wrap(
                spacing: TsigSpace.sm,
                runSpacing: TsigSpace.sm,
                alignment: WrapAlignment.center,
                children: [
                  const TsigPill('v0.1.0', tone: TsigTone.primary),
                  const TsigPill('Flutter', tone: TsigTone.secondary),
                  const TsigPill('MD3E', tone: TsigTone.tertiary),
                  TsigPill('${tools.length} 件工具', tone: TsigTone.neutral),
                ],
              ),
            ],
          ),
        ),
        TsigSpace.vLg,
        const TsigFormSection(
          title: '许可与致谢',
          subtitle: '开源组件与图标许可',
          icon: Icons.verified_outlined,
          children: [
            TsigKeyValueList(
              items: [
                ('TSIG 代码', 'Apache-2.0'),
                ('Lawnicons', 'Apache-2.0'),
                ('Font Awesome Free', 'CC BY 4.0 / OFL 1.1 / MIT'),
                ('Material Design Icons', 'Apache-2.0'),
                ('Flutter', 'BSD-3-Clause'),
                ('研究参考', 'CNCDraw / writing-machine / kdraw-gfont-tools 等'),
              ],
            ),
            TsigBanner(
              tone: TsigTone.info,
              message: 'TSIG 与奎享科技（Kvenjoy）无隶属关系；KDraw 为其各自权利人的商标。',
            ),
          ],
        ),
      ],
    );
  }
}

class _SettingsNavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SettingsNavItem({required this.label, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: TsigSpace.xs),
      child: Material(
        color: selected ? scheme.secondaryContainer : scheme.surface.withValues(alpha: 0.0),
        borderRadius: TsigShapes.rPill,
        child: InkWell(
          borderRadius: TsigShapes.rPill,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: TsigSpace.md, vertical: TsigSpace.sm),
            child: Row(
              children: [
                Icon(icon, size: TsigSizes.iconSm, color: selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant),
                TsigSpace.hSm,
                Text(
                  label,
                  style: (selected ? Theme.of(context).textTheme.labelLargeEmphasized : Theme.of(context).textTheme.labelLarge)?.copyWith(
                    color: selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorRoleChip extends StatelessWidget {
  final String name;
  final Color bg;
  final Color fg;

  const _ColorRoleChip(this.name, this.bg, this.fg);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(TsigSpace.sm),
      decoration: BoxDecoration(color: bg, borderRadius: TsigShapes.rMd, border: Border.all(color: fg.withValues(alpha: 0.25))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg)),
          Text('#${bg.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg, fontFamily: 'monospace')),
        ],
      ),
    );
  }
}

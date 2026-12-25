/// L3 装配层 · 设置页（只提供真实生效的设置项，无装饰性假控件）。
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../types.dart';
import '../../controller/settings_controller.dart';
import '../../controller/workspace_controller.dart';
import '../../surface_bridge.dart';
import '../../view/components/tsig_advanced.dart';
import '../../controller/feedback.dart';
import '../../view/foundation/tsig_buttons.dart';
import '../../view/foundation/tsig_surface.dart';
import '../../view/inputs/tsig_inputs.dart';
import '../../view/layout/tsig_layout.dart';
import '../../view/tokens/tsig_tokens.dart';
import '../../view/tokens/tsig_tones.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final s = settings.settings;
    return TsigPageScaffold(
      title: '设置',
      subtitle: '所有选项即时生效并保存在本机',
      showBack: true,
      body: SingleChildScrollView(
        padding: TsigInsets.page(TsigBreakpoints.of(MediaQuery.sizeOf(context).width)),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (settings.lastError != null) ...[
                  TsigBanner(tone: TsigTone.danger, title: '设置存储异常', message: settings.lastError!),
                  TsigSpace.vLg,
                ],
                _appearance(context, settings, s),
                TsigSpace.vLg,
                _workspace(context, settings, s),
                TsigSpace.vLg,
                _data(context),
                TsigSpace.vLg,
                const _About(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _appearance(BuildContext context, SettingsController controller, TsigSettings s) {
    return TsigFormSection(
      title: '外观',
      subtitle: 'MD3E 动态配色与运动偏好',
      icon: Icons.palette_outlined,
      children: [
        TsigSegmentedField<TsigThemeMode>(
          options: [
            for (final m in TsigThemeMode.values) (m, m.title, null),
          ],
          selected: s.themeMode,
          onChanged: controller.setThemeMode,
          expanded: true,
        ),
        TsigSpace.vMd,
        Text('主题种子色', style: Theme.of(context).textTheme.labelLargeEmphasized),
        TsigSpace.vSm,
        TsigChoiceFilter<String>(
          label: 'MD3E 由种子色生成整套 ColorScheme',
          options: const [('gold', '鎏金'), ('ink', '墨黑'), ('jade', '青玉'), ('cinnabar', '朱砂')],
          selected: s.seedId,
          onChanged: controller.setSeed,
        ),
        TsigSpace.vSm,
        TsigSliderField(
          label: '对比度',
          helper: 'MD3E contrast level：0 标准 / 1 高对比',
          value: s.contrastLevel,
          min: 0,
          max: 1,
          divisions: 4,
          format: (v) => v.toStringAsFixed(2),
          onChanged: controller.setContrast,
        ),
        TsigSliderField(
          label: '界面字号',
          helper: '与系统字号相乘后夹紧在 0.85–1.60',
          value: s.textScale,
          min: 0.85,
          max: 1.4,
          divisions: 11,
          format: (v) => '${v.toStringAsFixed(2)}×',
          onChanged: controller.setTextScale,
        ),
        TsigSwitchField(
          title: '减少动效',
          subtitle: '关闭页面转场与隐式动画',
          icon: Icons.animation,
          value: s.reduceMotion,
          onChanged: controller.setReduceMotion,
        ),
      ],
    );
  }

  Widget _workspace(BuildContext context, SettingsController controller, TsigSettings s) {
    final workspace = context.watch<WorkspaceController>();
    return TsigFormSection(
      title: '创作台',
      subtitle: '自动保存与默认状态',
      icon: Icons.brush_outlined,
      children: [
        TsigSwitchField(
          title: '自动保存',
          subtitle: '文本、页面、排版与机器配置在修改后 350 ms 落盘',
          icon: Icons.save_outlined,
          value: s.autoSave,
          onChanged: (v) async {
            await controller.setAutoSave(v);
            workspace.setAutoSave(v);
          },
        ),
        TsigSpace.vMd,
        TsigKeyValueList(
          items: [
            ('当前文本', '${workspace.text.runes.length} 字符'),
            ('页面', '${workspace.page.widthMm.toStringAsFixed(0)} × ${workspace.page.heightMm.toStringAsFixed(0)} mm'),
            ('字号 / 行距', '${workspace.textSpec.fontSizeMm.toStringAsFixed(1)} / ${workspace.textSpec.lineSpacingMm.toStringAsFixed(1)} mm'),
            ('当前字体', workspace.selectedFont?.displayName ?? '—'),
            ('字库数', '${workspace.fonts.length}（含内置）'),
          ],
        ),
        TsigSpace.vMd,
        TsigButtonBar(children: [
          TsigOutlinedButton(
            label: '立即保存',
            icon: Icons.save_outlined,
            onPressed: () async {
              await workspace.persist();
              if (!context.mounted) return;
              if (workspace.lastPersistError != null) {
                showTsigError(context, workspace.lastPersistError!);
              } else {
                showTsigSuccess(context, '工作区已保存到本机');
              }
            },
          ),
          TsigOutlinedButton(
            label: '恢复演示文本',
            icon: Icons.restart_alt,
            onPressed: () {
              workspace.setText('点石成金\nTransmuting Stone into Gold');
              showTsigSnack(context, '已恢复演示文本');
            },
          ),
        ]),
      ],
    );
  }

  Widget _data(BuildContext context) {
    final bridge = context.read<SurfaceBridge>();
    final workspace = context.read<WorkspaceController>();
    return TsigFormSection(
      title: '数据与存储',
      subtitle: bridge.durable ? '本机持久化可用' : '本次会话存储不可用（仅内存）',
      icon: Icons.storage_outlined,
      children: [
        if (!bridge.durable)
          const Padding(
            padding: EdgeInsets.only(bottom: TsigSpace.md),
            child: TsigBanner(
              tone: TsigTone.warning,
              title: '存储降级',
              message: '应用无法访问偏好或文档目录，修改仅在本次运行内有效。',
            ),
          ),
        TsigKeyValueList(
          items: [
            ('导入字库', '${workspace.fonts.where((f) => !f.builtin).length} 个（二进制保存于应用文档目录）'),
            ('工程', '保存在本机偏好（tsig.projects.v1）'),
            ('设置', '保存在本机偏好（tsig.settings.v1）'),
            ('工作区', '保存在本机偏好（tsig.workspace.v1）'),
          ],
        ),
        TsigSpace.vMd,
        TsigBanner(
          tone: TsigTone.info,
          title: '隐私',
          message: 'TSIG 不包含登录与云同步；文本、字库与设置只保存在设备本地。',
        ),
      ],
    );
  }
}

class _About extends StatelessWidget {
  const _About();

  @override
  Widget build(BuildContext context) {
    return TsigFormSection(
      title: '关于',
      subtitle: 'TSIG · 点石成金',
      icon: Icons.info_outline,
      children: [
        const TsigKeyValueList(
          items: [
            ('版本', 'v0.1.0'),
            ('界面', 'Material 3 Expressive（material_ui）'),
            ('架构', 'kernel → base → domain → surface（view / controller / pages）'),
            ('协议', 'gfont v3–v8 + enjoy / tfont / GRBL · Marlin · K_AT · EBB'),
            ('许可', 'Apache-2.0'),
          ],
        ),
        TsigSpace.vMd,
        Wrap(
          spacing: TsigSpace.sm,
          runSpacing: TsigSpace.sm,
          children: const [
            TsigPill('MD3E', tone: TsigTone.primary),
            TsigPill('离线优先', tone: TsigTone.secondary),
            TsigPill('无云同步', tone: TsigTone.tertiary),
          ],
        ),
      ],
    );
  }
}

/// L3 展示层 · 表面桥（Surface Bridge）与装配根。
///
/// 页面与控制器通过本桥取用设置/工作区/工程控制器；展示层不直接 import
/// base/domain 实现。装配根负责把领域层注入交互层，并统一编译主题。
library;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../base/base_bridge.dart';
import '../domain/domain_bridge.dart';
import '../domain/settings/settings_models.dart';
import '../kernel/module.dart';
import 'controller/projects_controller.dart';
import 'controller/settings_controller.dart';
import 'controller/workspace_controller.dart';
import 'view/theme.dart';

class SurfaceBridge {
  final SettingsController settings;
  final WorkspaceController workspace;
  final ProjectsController projects;
  final DomainBridge domain;
  final bool durable;

  SurfaceBridge({
    required this.settings,
    required this.workspace,
    required this.projects,
    required this.domain,
    required this.durable,
  });

  static SurfaceBridge of(KernelBridgeRegistry bridges) =>
      bridges.resolve<SurfaceBridge>(ModuleLayer.surface.key);

  Future<List<String>> listSerialPorts() => domain.listSerialPorts();

  Brightness brightnessFor(Brightness systemBrightness) => switch (settings.settings.themeMode) {
        TsigThemeMode.light => Brightness.light,
        TsigThemeMode.dark => Brightness.dark,
        TsigThemeMode.system => systemBrightness,
      };

  /// 全应用唯一一次主题编译（由 TsigApp 按设置快照调用）。
  ThemeData themeFor(Brightness systemBrightness, {ColorScheme? dynamicScheme}) {
    final s = settings.settings;
    return buildTsigTheme(
      brightness: brightnessFor(systemBrightness),
      seedId: s.seedId,
      contrastLevel: s.contrastLevel,
    );
  }

  Future<void> loadAll() async {
    await settings.load();
    workspace.setAutoSave(settings.settings.autoSave);
    settings.addListener(() {
      workspace.setAutoSave(settings.settings.autoSave);
    });
    await Future.wait([
      workspace.init(),
      projects.load(),
    ]);
  }
}

/// 展示层模块：依赖 base + domain，注册 [SurfaceBridge]。
class SurfaceModule extends TsigModule {
  SurfaceBridge? _bridge;

  @override
  ModuleDescriptor get descriptor => const ModuleDescriptor(
        id: 'surface.layer',
        layer: ModuleLayer.surface,
        version: '1.0.0',
        requires: ['base.layer', 'domain.layer'],
        provides: ['surface.bridge'],
        description: 'TSIG 展示层：MD3E 主题、控制器与页面装配根',
      );

  @override
  Future<void> onRegister(KernelContext context) async {
    final base = BaseBridge.of(context.bridges);
    final domain = DomainBridge.of(context.bridges);
    final settings = SettingsController(domain: domain);
    _bridge = SurfaceBridge(
      settings: settings,
      workspace: WorkspaceController(domain: domain),
      projects: ProjectsController(domain: domain),
      domain: domain,
      durable: base.durable,
    );
    context.bridges.register(ModuleLayer.surface.key, _bridge!);
  }

  @override
  Future<void> onStart() async {
    await _bridge!.loadAll();
  }
}

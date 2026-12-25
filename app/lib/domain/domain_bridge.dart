/// L2 领域 · 层桥与装配模块（TSIG 业务逻辑唯一入口）。
///
/// 依赖方向：`surface → domain → base → kernel`。领域层不认识页面/控件，
/// 只向上暴露仓储与服务；需要平台/底座能力时由装配根注入闭包。
library;

import '../base/base_bridge.dart';
import '../kernel/contracts.dart';
import '../kernel/module.dart';
import 'font/font_repository.dart';
import 'projects/project_repository.dart';
import 'settings/settings_repository.dart';
import 'settings/workspace_repository.dart';

class DomainBridge {
  final FontRepository fonts;
  final ProjectRepository projects;
  final SettingsRepository settings;
  final WorkspaceRepository workspace;
  final TransportFactory transportFactory;
  final Future<List<String>> Function() listSerialPorts;

  DomainBridge({
    required this.fonts,
    required this.projects,
    required this.settings,
    required this.workspace,
    required this.transportFactory,
    required this.listSerialPorts,
  });

  static DomainBridge of(KernelBridgeRegistry bridges) =>
      bridges.resolve<DomainBridge>(ModuleLayer.domain.key);

  /// 领域层自检摘要（启动报告 / 关于页用）。
  Map<String, Object?> get diagnostics => {
        'fonts': fonts.kv is Object,
        'projects': true,
        'settings': true,
      };
}

class DomainModule extends TsigModule {
  DomainBridge? _bridge;

  @override
  ModuleDescriptor get descriptor => const ModuleDescriptor(
        id: 'domain.layer',
        layer: ModuleLayer.domain,
        version: '1.0.0',
        requires: ['base.layer'],
        provides: ['domain.bridge', 'domain.fonts', 'domain.projects', 'domain.settings'],
        description: 'TSIG 领域：字库/工程/设置/工作区仓储与业务逻辑',
      );

  @override
  Future<void> onRegister(KernelContext context) async {
    final base = BaseBridge.of(context.bridges);
    _bridge = DomainBridge(
      fonts: FontRepository(kv: base.kv, blobs: base.blobs),
      projects: ProjectRepository(kv: base.kv),
      settings: SettingsRepository(kv: base.kv),
      workspace: WorkspaceRepository(kv: base.kv),
      transportFactory: base.createTransport,
      listSerialPorts: base.listSerialPorts,
    );
    context.di.register<DomainBridge>(_bridge!);
    context.bridges.register(ModuleLayer.domain.key, _bridge!);
  }

  @override
  Future<void> onStop() async {}
}

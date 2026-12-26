/// TSIG adaptive shell — Material 3 Expressive navigation.
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../controller/workspace_controller.dart';
import '../types.dart';
import 'fontlab/fontlab_page.dart';
import 'home/home_page.dart';
import 'machine/machine_page.dart';
import 'more/more_page.dart';
import 'settings/settings_page.dart';
import 'studio/studio_page.dart';
import 'toolbox/toolbox_page.dart';
import '../view/foundation/tsig_surface.dart';
import '../view/tokens/tsig_tokens.dart';
import '../view/tokens/tsig_tones.dart';
import '../view/brand/tsig_brand.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _items = <_ShellItem>[
    _ShellItem('首页', Icons.dashboard_outlined, Icons.dashboard),
    _ShellItem('创作台', Icons.brush_outlined, Icons.brush),
    _ShellItem('字库', Icons.font_download_outlined, Icons.font_download),
    _ShellItem('机器', Icons.print_outlined, Icons.print),
    _ShellItem('工具箱', Icons.handyman_outlined, Icons.handyman),
  ];

  void _go(int index) {
    if (index == _index) return;
    setState(() => _index = index.clamp(0, _items.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkspaceController>();
    final pages = <Widget>[
      HomePage(onNavigate: _go),
      const StudioPage(),
      const FontLabPage(),
      const MachinePage(),
      const ToolboxPage(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final windowSize = TsigBreakpoints.of(constraints.maxWidth);
        final useRail = windowSize != TsigWindowSize.compact;
        final extendedRail = windowSize == TsigWindowSize.large || windowSize == TsigWindowSize.extraLarge;

        return Scaffold(
          appBar: _buildAppBar(context, state),
          body: Row(
            children: [
              if (useRail)
                _ShellRail(
                  items: _items,
                  selectedIndex: _index,
                  extended: extendedRail,
                  onSelect: _go,
                ),
              if (useRail) const VerticalDivider(width: 1),
              Expanded(
                child: IndexedStack(
                  index: _index,
                  children: [for (final p in pages) p],
                ),
              ),
            ],
          ),
          bottomNavigationBar: useRail
              ? null
              : NavigationBar(
                  selectedIndex: _index,
                  onDestinationSelected: _go,
                  destinations: [
                    for (final item in _items)
                      NavigationDestination(
                        icon: Icon(item.icon),
                        selectedIcon: Icon(item.selectedIcon),
                        label: item.label,
                      ),
                  ],
                ),
        );
      },
    );
  }

  AppBar _buildAppBar(BuildContext context, WorkspaceController state) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppBar(
      titleSpacing: TsigSpace.md,
      toolbarHeight: 56,
      title: Row(
        children: [
          const BrandMark(size: 28),
          TsigSpace.hSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'TSIG',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMediumEmphasized?.copyWith(letterSpacing: 1.2),
                ),
                Text(
                  '点石成金',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, letterSpacing: 0.4),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        ListenableBuilder(
          listenable: state.device,
          builder: (context, _) {
            final device = state.device;
            final stateValue = switch (device.phase) {
              DevicePhase.ready => TsigState.success,
              DevicePhase.running => TsigState.running,
              DevicePhase.paused => TsigState.warning,
              DevicePhase.error => TsigState.error,
              _ => TsigState.offline,
            };
            return Padding(
              padding: const EdgeInsets.only(right: TsigSpace.xs),
              child: InkWell(
                borderRadius: TsigShapes.rPill,
                onTap: () => _go(3),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: TsigSpace.xs, vertical: TsigSpace.xs),
                  child: TsigStatePill(stateValue, label: device.phaseLabel),
                ),
              ),
            );
          },
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: '快速前往',
          onPressed: () => _openQuickSwitcher(context, state),
          icon: const Icon(Icons.search),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: '设置',
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingsPage())),
          icon: const Icon(Icons.settings_outlined),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: '更多与关于',
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MorePage())),
          icon: const Icon(Icons.more_horiz),
        ),
        TsigSpace.hSm,
      ],
    );
  }

  Future<void> _openQuickSwitcher(BuildContext context, WorkspaceController state) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return FractionallySizedBox(
          heightFactor: 0.72,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(TsigSpace.xl, 0, TsigSpace.xl, TsigSpace.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('快速前往', style: theme.textTheme.headlineSmallEmphasized),
                    TsigSpace.vXs,
                    Text('在模块、连接与常用操作之间跳转', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: TsigSpace.lg),
                  children: [
                    for (var i = 0; i < _items.length; i++)
                      ListTile(
                        leading: Icon(_items[i].icon),
                        title: Text(_items[i].label),
                        trailing: const Icon(Icons.chevron_right),
                        shape: const RoundedRectangleBorder(borderRadius: TsigShapes.rMd),
                        onTap: () {
                          Navigator.of(ctx).pop();
                          _go(i);
                        },
                      ),
                    const Divider(),
                    ListTile(
                      leading: Icon(state.profile.firmware == FirmwareFamily.grbl ? Icons.memory : Icons.settings_input_component),
                      title: Text('机器配置 · ${state.profile.name}'),
                      subtitle: Text('${state.profile.firmware.title} · ${state.profile.transport.title}'),
                      trailing: const Icon(Icons.chevron_right),
                      shape: const RoundedRectangleBorder(borderRadius: TsigShapes.rMd),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _go(3);
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.article_outlined),
                      title: const Text('通信协议白皮书'),
                      subtitle: const Text('docs/whitepaper/TSIG-Protocol-Whitepaper.md'),
                      shape: const RoundedRectangleBorder(borderRadius: TsigShapes.rMd),
                      onTap: () => Navigator.of(ctx).pop(),
                    ),
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: const Text('关于 TSIG'),
                      shape: const RoundedRectangleBorder(borderRadius: TsigShapes.rMd),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MorePage()));
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ShellItem {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  const _ShellItem(this.label, this.icon, this.selectedIcon);
}

class _ShellRail extends StatelessWidget {
  final List<_ShellItem> items;
  final int selectedIndex;
  final bool extended;
  final ValueChanged<int> onSelect;

  const _ShellRail({
    required this.items,
    required this.selectedIndex,
    required this.extended,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      child: NavigationRail(
        extended: extended,
        minWidth: 80,
        minExtendedWidth: TsigSizes.navRailExtended,
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelect,
        labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
        groupAlignment: -0.85,
        leading: Padding(
          padding: EdgeInsets.symmetric(vertical: TsigSpace.lg, horizontal: extended ? TsigSpace.lg : 0),
          child: extended
              ? Row(
                  children: [
                    const BrandMark(size: 30),
                    TsigSpace.hSm,
                    Text(
                      '点石成金',
                      style: Theme.of(context).textTheme.titleSmallEmphasized,
                    ),
                  ],
                )
              : const BrandMark(size: 30),
        ),
        destinations: [
          for (final item in items)
            NavigationRailDestination(
              icon: Icon(item.icon),
              selectedIcon: Icon(item.selectedIcon),
              label: Text(item.label),
            ),
        ],
      ),
    );
  }
}

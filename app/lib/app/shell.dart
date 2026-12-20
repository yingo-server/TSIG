import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/device/device_service.dart';
import '../features/fontlab/fontlab_page.dart';
import '../features/home/home_page.dart';
import '../features/machine/machine_page.dart';
import '../features/more/more_page.dart';
import '../features/studio/studio_page.dart';
import '../features/toolbox/toolbox_page.dart';
import '../widgets/tsig_widgets.dart';
import 'theme.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _labels = ['首页', '创作台', '字库', '机器', '工具箱'];
  static const _icons = [
    TsigIcons.house,
    TsigIcons.studio,
    TsigIcons.fontlab,
    TsigIcons.machine,
    TsigIcons.toolbox,
  ];

  void _go(int i) => setState(() => _index = i.clamp(0, 4).toInt());

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 760;
      final pages = [
        HomePage(onNavigate: _go),
        const StudioPage(),
        const FontLabPage(),
        const MachinePage(),
        const ToolboxPage(),
      ];
      final body = IndexedStack(index: _index, children: pages);
      final appBar = AppBar(
        titleSpacing: wide ? 16 : 8,
        title: Row(
          children: [
            const BrandMark(size: 32),
            const SizedBox(width: 10),
            Text('TSIG', style: kSerifTitle.copyWith(fontSize: 20, letterSpacing: 2)),
            const SizedBox(width: 10),
            if (wide)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  border: Border.all(color: TsigColors.cinnabar.withValues(alpha: 0.7)),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('点石成金', style: TextStyle(color: TsigColors.cinnabar, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            const Spacer(),
            Flexible(
              child: Text(
                _labels[_index],
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
              ),
            ),
          ],
        ),
        actions: [
          ListenableBuilder(
            listenable: state.device,
            builder: (context, _) {
              final d = state.device;
              final color = switch (d.phase) {
                DevicePhase.ready => TsigColors.jade,
                DevicePhase.running => TsigColors.gold,
                DevicePhase.paused => TsigColors.goldDeep,
                DevicePhase.error => TsigColors.cinnabar,
                _ => Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45),
              };
              return Padding(
                padding: const EdgeInsets.only(right: 4),
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => _go(3),
                  child: StatusPill(d.phaseLabel, color: color),
                ),
              );
            },
          ),
          IconButton(
            tooltip: '更多与关于',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MorePage())),
            icon: const TsigIcon(TsigIcons.gear, size: 18),
          ),
          const SizedBox(width: 4),
        ],
      );

      if (wide) {
        final extended = c.maxWidth >= 1300;
        return Scaffold(
          appBar: appBar,
          body: Row(
            children: [
              NavigationRail(
                extended: extended,
                minExtendedWidth: 180,
                selectedIndex: _index,
                onDestinationSelected: _go,
                labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
                destinations: [
                  for (var i = 0; i < _labels.length; i++)
                    NavigationRailDestination(
                      icon: TsigIcon(_icons[i], size: 22),
                      selectedIcon: TsigIcon(_icons[i], size: 22, color: TsigColors.gold),
                      label: Text(_labels[i]),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ],
          ),
        );
      }
      return Scaffold(
        appBar: appBar,
        body: body,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _go,
          destinations: [
            for (var i = 0; i < _labels.length; i++)
              NavigationDestination(
                icon: TsigIcon(_icons[i], size: 21),
                selectedIcon: TsigIcon(_icons[i], size: 21, color: TsigColors.gold),
                label: _labels[i],
              ),
          ],
        ),
      );
    });
  }
}

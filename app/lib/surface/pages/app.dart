/// L3 装配层 · 应用根（消费 SurfaceBridge，唯一一次次编译主题）。
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../types.dart';
import '../controller/workspace_controller.dart';
import '../controller/projects_controller.dart';
import '../controller/settings_controller.dart';
import '../surface_bridge.dart';
import 'shell.dart';

class TsigApp extends StatelessWidget {
  final SurfaceBridge bridge;
  const TsigApp({super.key, required this.bridge});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<SurfaceBridge>.value(value: bridge),
        ChangeNotifierProvider<WorkspaceController>.value(value: bridge.workspace),
        ChangeNotifierProvider<SettingsController>.value(value: bridge.settings),
        ChangeNotifierProvider<ProjectsController>.value(value: bridge.projects),
      ],
      child: ListenableBuilder(
        listenable: bridge.settings,
        builder: (context, _) {
          final s = bridge.settings.settings;
          final themeMode = switch (s.themeMode) {
            TsigThemeMode.system => ThemeMode.system,
            TsigThemeMode.light => ThemeMode.light,
            TsigThemeMode.dark => ThemeMode.dark,
          };
          return MaterialApp(
            title: 'TSIG · 点石成金',
            debugShowCheckedModeBanner: false,
            theme: bridge.themeFor(Brightness.light),
            darkTheme: bridge.themeFor(Brightness.dark),
            themeMode: themeMode,
            themeAnimationDuration: const Duration(milliseconds: 220),
            builder: (context, child) {
              final mq = MediaQuery.of(context);
              final systemScale = mq.textScaler.scale(1.0);
              final scale = (systemScale * s.textScale).clamp(0.85, 1.6).toDouble();
              return MediaQuery(
                data: mq.copyWith(
                  textScaler: TextScaler.linear(scale),
                  disableAnimations: mq.disableAnimations || s.reduceMotion,
                ),
                child: Stack(
                  children: [
                    if (child != null) child,
                    Positioned(
                      right: 12,
                      bottom: 88,
                      child: SafeArea(
                        top: false,
                        child: _GlobalEmergencyStop(device: bridge.workspace.device),
                      ),
                    ),
                  ],
                ),
              );
            },
            home: const AppShell(),
          );
        },
      ),
    );
  }
}


/// 全局急停：覆盖所有页面，无需确认，立即中止作业并向固件发送停机指令。
class _GlobalEmergencyStop extends StatelessWidget {
  final DeviceService device;
  const _GlobalEmergencyStop({required this.device});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      type: MaterialType.transparency,
      child: Semantics(
        button: true,
        label: '急停',
        child: FilledButton.icon(
          onPressed: () {
            unawaited(device.emergencyStop());
            final messenger = ScaffoldMessenger.maybeOf(context);
            messenger?.showSnackBar(
              SnackBar(
                content: const Text('急停'),
                backgroundColor: scheme.error,
                duration: const Duration(seconds: 1),
              ),
            );
          },
          icon: const Icon(Icons.stop_circle_outlined, size: 18),
          label: const Text('急停'),
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
            elevation: 4,
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            visualDensity: VisualDensity.compact,
            shape: const StadiumBorder(),
          ),
        ),
      ),
    );
  }
}

/// L3 装配层 · 应用根（消费 SurfaceBridge，唯一一次次编译主题）。
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/settings/settings_models.dart';
import '../controller/projects_controller.dart';
import '../controller/settings_controller.dart';
import '../controller/workspace_controller.dart';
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
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const AppShell(),
          );
        },
      ),
    );
  }
}

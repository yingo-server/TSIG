import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import 'shell.dart';
import 'theme.dart';

class TsigApp extends StatelessWidget {
  final AppState state;
  const TsigApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>.value(
      value: state,
      child: MaterialApp(
        title: 'TSIG · 点石成金',
        debugShowCheckedModeBanner: false,
        theme: buildTsigTheme(brightness: Brightness.light),
        darkTheme: buildTsigTheme(brightness: Brightness.dark),
        themeMode: ThemeMode.system,
        home: const AppShell(),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'app/tsig_app.dart';
import 'core/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.init();
  runApp(TsigApp(state: state));
}

import 'package:flutter/material.dart';

import 'app/tsig_app.dart';
import 'core/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  // Start rendering first: init() loads the demo font and preferences
  // asynchronously and notifies listeners when ready.
  runApp(TsigApp(state: state));
  state.init();
}

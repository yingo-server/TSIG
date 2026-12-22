import 'package:material_ui/material_ui.dart';

import 'app/tsig_app.dart';
import 'core/app_state.dart';

void main() {
  print('TSIG main: start');
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  // Start rendering first: init() loads the demo font and preferences
  // asynchronously and notifies listeners when ready.
  runApp(TsigApp(state: state));
  print('TSIG main: runApp done');
  state.init();
}

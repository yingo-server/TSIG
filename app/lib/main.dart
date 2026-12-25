import 'package:material_ui/material_ui.dart';

import 'base/base_bridge.dart';
import 'domain/domain_bridge.dart';
import 'kernel/kernel.dart';
import 'surface/pages/app.dart';
import 'surface/surface_bridge.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final kernel = Kernel([
    BaseModule(),
    DomainModule(),
    SurfaceModule(),
  ]);
  await kernel.boot();
  final bridge = SurfaceBridge.of(kernel.bridges);
  runApp(TsigApp(bridge: bridge));
}

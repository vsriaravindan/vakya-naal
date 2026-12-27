import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'core/dinam_controller.dart';
import 'core/dinam_platform.dart';
import 'core/prefs_store.dart';
import 'ui/home_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: [
    SystemUiOverlay.top,
    SystemUiOverlay.bottom,
  ]);
  final controller = DinamController(
    platform: NativeDinamPlatform(),
    store: FilePrefsStore(),
  );
  runApp(DinamApp(controller: controller));
}

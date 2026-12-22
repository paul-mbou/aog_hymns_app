import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Edge-to-edge system chrome used at process start.
abstract final class SystemUiBootstrap {
  static Future<void> configure() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
    );
  }
}

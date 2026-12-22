import 'package:material_ui/material_ui.dart';

/// Root navigator key for overlays that must sit above [MaterialApp] routes
/// (e.g. the store-upgrade dialog).
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

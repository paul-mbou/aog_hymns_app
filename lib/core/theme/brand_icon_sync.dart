import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Keeps the iOS home-screen icon aligned with the app language.
///
/// Android already swaps `@mipmap/ic_launcher` via `mipmap-fr-*` when the
/// **device** locale is French.
abstract final class BrandIconSync {
  static const _channel = MethodChannel('ag_hymns/brand_icon');

  static Future<void> sync(String languageCode) async {
    if (kIsWeb || !Platform.isIOS) return;
    try {
      await _channel.invokeMethod<void>('setLanguage', languageCode);
    } catch (e, st) {
      debugPrint('BrandIconSync skipped: $e\n$st');
    }
  }
}

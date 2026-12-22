import 'dart:async';

import 'package:flutter/foundation.dart';

/// Set by [SplashScreen] when it navigates away to the main app.
///
/// Direct-shell dialogs wait on this so splash [Navigator.pushReplacement]
/// does not dispose their routes.
final ValueNotifier<bool> splashCompleted = ValueNotifier(false);

/// Completes when [splashCompleted] becomes true (or immediately if already).
Future<void> waitForSplashCompleted() {
  if (splashCompleted.value) return Future<void>.value();
  final done = Completer<void>();
  void listener() {
    if (!splashCompleted.value) return;
    splashCompleted.removeListener(listener);
    if (!done.isCompleted) done.complete();
  }

  splashCompleted.addListener(listener);
  return done.future;
}

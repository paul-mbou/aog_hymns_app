import 'package:aog_hymns_app/main_direct.dart' as direct;
import 'package:aog_hymns_app/main_play.dart' as play;
import 'package:flutter/services.dart';

/// Default entry: routes automatically from `--flavor` (`direct` vs `play`).
Future<void> main() {
  if (appFlavor == 'direct') {
    return direct.main();
  }
  return play.main();
}

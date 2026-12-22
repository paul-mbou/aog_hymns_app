import 'package:shared_preferences/shared_preferences.dart';

/// Tracks how often the pull-to-refresh coaching animation may run.
///
/// Shows at most [maxShows] times, spaced at least [minInterval] apart
/// (once per week for four weeks), then stops permanently.
class PullToRefreshCoach {
  PullToRefreshCoach._();

  static const int maxShows = 4;
  static const Duration minInterval = Duration(days: 7);

  static const String _countKey = 'pull_refresh_coach_count';
  static const String _lastShownKey = 'pull_refresh_coach_last_ms';

  /// Whether the coaching animation should play on this app open.
  static Future<bool> shouldShow() async {
    final prefs = await SharedPreferences.getInstance();
    final count = prefs.getInt(_countKey) ?? 0;
    if (count >= maxShows) return false;

    final lastMs = prefs.getInt(_lastShownKey);
    if (lastMs != null) {
      final elapsed = DateTime.now().difference(
        DateTime.fromMillisecondsSinceEpoch(lastMs),
      );
      if (elapsed < minInterval) return false;
    }
    return true;
  }

  /// Records that the coaching animation was shown.
  static Future<void> markShown() async {
    final prefs = await SharedPreferences.getInstance();
    final count = prefs.getInt(_countKey) ?? 0;
    await prefs.setInt(_countKey, count + 1);
    await prefs.setInt(_lastShownKey, DateTime.now().millisecondsSinceEpoch);
  }
}

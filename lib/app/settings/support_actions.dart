import 'package:aog_hymns_app/core/utils/app_links.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shared launchers for rating, store listing, and hymn-report mail.
class SupportActions {
  SupportActions._();

  static Future<bool> openExternal(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openPrivacyPolicy() {
    return openExternal(Uri.parse(AppLinks.privacyPolicy));
  }

  static Future<bool> sendMail({
    required String subject,
    required String body,
  }) {
    return openExternal(AppLinks.mailto(subject: subject, body: body));
  }

  /// Native in-app review when the store allows it; otherwise Play listing.
  static Future<bool> rateApp() async {
    final review = InAppReview.instance;
    try {
      if (await review.isAvailable()) {
        await review.requestReview();
        return true;
      }
    } catch (_) {
      // Fall through to the public listing.
    }
    return openExternal(Uri.parse(AppLinks.playStoreListing));
  }
}

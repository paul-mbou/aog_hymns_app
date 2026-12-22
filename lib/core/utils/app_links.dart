/// Public URLs used in the app (store listings, legal pages, etc.).
class AppLinks {
  AppLinks._();

  /// Hosted privacy policy on the AG Hymns microsite.
  static const String privacyPolicy =
      'https://ag-hymns-web.vercel.app/privacy';

  static const String supportEmail = 'thipavi21@gmail.com';

  static const String playStoreListing =
      'https://play.google.com/store/apps/details?id=com.apps_industry.aog_hymns';

  /// Direct APK install guide (geo CTA + Play soft-migrate). Not an APK URL.
  static const String directDownloadPage =
      'https://ag-hymns-web.vercel.app/download';

  /// Sideload updates (direct flavor only).
  static const String directLatestManifest =
      'https://github.com/paul-mbou/ag-hymns-apk/releases/download/direct-latest/latest.json';

  static const String directApkHost = 'github.com';
  static const String directApkPathPrefix =
      '/paul-mbou/ag-hymns-apk/releases/download/';

  static const String directApkDownload =
      'https://ag-hymns-web.vercel.app/api/download';

  static const String playPackageName = 'com.apps_industry.aog_hymns';

  static Uri mailto({required String subject, required String body}) {
    return Uri(
      scheme: 'mailto',
      path: supportEmail,
      query: _encodeQuery({'subject': subject, 'body': body}),
    );
  }

  /// Encodes query values without turning spaces into `+` (mail apps prefer `%20`).
  static String _encodeQuery(Map<String, String> params) {
    return params.entries
        .map(
          (e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
        )
        .join('&');
  }
}

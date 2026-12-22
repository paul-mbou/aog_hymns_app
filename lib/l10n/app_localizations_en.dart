// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Assemblies of God';

  @override
  String get hymnalsTitle => 'Hymnals';

  @override
  String get appBrandTagline => 'HYMNS • OFFICIAL';

  @override
  String get detailBrandTitle => 'ASSEMBLIES OF GOD';

  @override
  String get detailBrandSubtitle => 'Hymns • Official';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get couldNotLoadHymns => 'Could not load hymns. Try again.';

  @override
  String get retry => 'Retry';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search by number, title, lyrics or author';

  @override
  String get scrollToTop => 'Back to top';

  @override
  String get favoritesTitle => 'Favorites';

  @override
  String get favoritesEmpty => 'No favorites yet.\nAdd songs from the list to see them here.';

  @override
  String get splashOrganizationName => 'Assemblies of God • Official';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get navHome => 'Home';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navSettings => 'Settings';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String get hymnNoTranslation => 'This hymn is not available in the other language yet.';

  @override
  String get allHymnsOffline => 'ALL HYMNS · OFFLINE';

  @override
  String get untitledHymn => 'Untitled';

  @override
  String get noSearchResults => 'No hymns match your search.';

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String get appearanceSection => 'Appearance';

  @override
  String get remindersSection => 'Reminders';

  @override
  String get praiseRemindersTitle => 'Praise reminders';

  @override
  String get praiseRemindersSubtitle => 'Two daily notifications (5:00 and 17:00) with encouragement and hymn suggestions matched to your mood.';

  @override
  String get fcmAnnouncementsTitle => 'Important announcements';

  @override
  String get fcmAnnouncementsSubtitle => 'Push notifications for app and hymnbook updates.';

  @override
  String get audioNowPlaying => 'Now playing';

  @override
  String get audioReadyToPlay => 'Ready to play';

  @override
  String get audioTapToDownload => 'Tap to download';

  @override
  String get audioDownloading => 'Downloading…';

  @override
  String get dataSection => 'Data';

  @override
  String get legalSection => 'Legal';

  @override
  String get supportSection => 'Support';

  @override
  String get settingsUnlockTitle => 'Unlock hymnbook';

  @override
  String get settingsUnlockSubtitle => 'One-time purchase. Hymns stay available offline.';

  @override
  String get settingsUnlockActiveSubtitle => 'Unlocked on this device.';

  @override
  String get privacyPolicyTitle => 'Privacy Policy';

  @override
  String get privacyPolicySubtitle => 'How we collect, use, and protect your data.';

  @override
  String get privacyPolicyOpenFailed => 'Could not open the privacy policy. Check your connection.';

  @override
  String get brightness => 'Brightness';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get themeDark => 'Dark';

  @override
  String get fontSize => 'Font Size';

  @override
  String fontSizePt(String size) {
    return '$size pt';
  }

  @override
  String get fontPreviewSample => 'Amazing grace, how sweet the sound';

  @override
  String get fontFamily => 'Font Family';

  @override
  String get refreshHymnsTitle => 'Reload hymns';

  @override
  String get refreshHymnsSubtitle => 'Reload the bundled offline hymn catalog.';

  @override
  String get clearDataTitle => 'Clear downloaded data';

  @override
  String get clearDataSubtitle => 'Remove downloaded audio and sheet music from this device. Lyrics stay available offline.';

  @override
  String get clearDataDialogTitle => 'Clear downloaded data?';

  @override
  String get clearDataDialogMessage => 'This deletes downloaded audio and sheet music. The hymn lyrics stay on this device.';

  @override
  String get clear => 'Clear';

  @override
  String get cancel => 'Cancel';

  @override
  String get hymnsUpdatedSuccess => 'Hymn catalog reloaded.';

  @override
  String get couldNotReachServer => 'Could not reach server. Showing cached data.';

  @override
  String get pullToRefreshHint => 'Pull down to refresh';

  @override
  String get downloadedDataCleared => 'Downloaded data cleared.';

  @override
  String get failedToClearData => 'Failed to clear some data. Please try again.';

  @override
  String get lyricsTab => 'Lyrics';

  @override
  String get sheetMusicTab => 'Score';

  @override
  String get projectionTab => 'Projection';

  @override
  String get songHistoryTab => 'History';

  @override
  String get songHistoryComingSoonTitle => 'Song history coming soon';

  @override
  String get songHistoryComingSoonBody => 'The story behind this hymn is not available yet. It will appear here once published.';

  @override
  String get composedLabel => 'Composed';

  @override
  String get keyLabel => 'Key';

  @override
  String get notAvailable => 'N/A';

  @override
  String get chorusLabel => 'Chorus:';

  @override
  String get chorusSectionLabel => 'Chorus';

  @override
  String verseLabel(int number) {
    return 'Verse $number';
  }

  @override
  String get projectionFullscreenHint => 'Fullscreen mode for video projector';

  @override
  String get projectionEmpty => 'No lyrics available for projection.';

  @override
  String projectionSlideIndicator(int current, int total) {
    return '$current / $total';
  }

  @override
  String get projectionTapToFullscreen => 'Tap to open fullscreen';

  @override
  String get closeProjection => 'Close';

  @override
  String get pinchToZoom => 'Pinch to zoom';

  @override
  String get pinchToZoomPdf => 'Swipe sideways to turn pages · pinch to zoom';

  @override
  String get sheetMusicHeading => 'Sheet Music';

  @override
  String get partitionSavedLocal => 'Sheet music saved on this device. Tap to open in another app.';

  @override
  String get partitionTapDownload => 'Tap to download the sheet music.';

  @override
  String get partitionNone => 'No sheet music available for this hymn.';

  @override
  String get openExternally => 'Open externally';

  @override
  String get download => 'Download';

  @override
  String get previousPage => 'Previous page';

  @override
  String get nextPage => 'Next page';

  @override
  String get couldNotDisplayImage => 'Could not display this image.';

  @override
  String couldNotDisplayPdf(String error) {
    return 'Could not display this PDF.\n$error';
  }

  @override
  String couldNotOpenFile(String error) {
    return 'Could not open file: $error';
  }

  @override
  String get downloadFailedGeneric => 'Download failed. Please try again later.';

  @override
  String get corruptFileRedownloading => 'Corrupt file removed. Re-downloading…';

  @override
  String get audioCouldNotPlay => 'Audio file could not be played.';

  @override
  String get errorNoFileForHymn => 'No file available for this hymn yet.';

  @override
  String get errorInvalidDownloadLink => 'The download link is invalid. Please contact support.';

  @override
  String get errorNoInternet => 'No internet connection. Please try again when online.';

  @override
  String get errorDownloadForbidden => 'Download not allowed. The file is restricted.';

  @override
  String get errorFileNotFound => 'File not found. It may have been moved or deleted.';

  @override
  String get errorDownloadFailed => 'Download failed. Please try again later.';

  @override
  String get welcomeTitle => 'Welcome to Sacred\nEchoes';

  @override
  String get welcomeSubtitle => 'Explore a vast collection of hymns and songs to enrich your spiritual journey.';

  @override
  String get welcomeStartExploring => 'Start Exploring';

  @override
  String get welcomeLogIn => 'Log In';

  @override
  String get labelAuthor => 'Author:';

  @override
  String get labelKey => 'Key:';

  @override
  String get payWallTitle => 'Keep the hymnbook';

  @override
  String get payWallBody => 'Assemblies of God includes the full offline hymnbook.';

  @override
  String get payWallPurchase => 'Unlock hymnbook';

  @override
  String get payWallAuthenticating => 'Signing in…';

  @override
  String get payWallLoading => 'Loading…';

  @override
  String get payWallAlreadyPurchased => 'Already purchased?';

  @override
  String get payWallAlreadyUnlockedTitle => 'Hymnbook unlocked';

  @override
  String get payWallAlreadyUnlockedBody => 'Thank you for your purchase. All hymns stay available on this device, even without internet.';

  @override
  String get payWallAlreadyUnlockedClose => 'Got it';

  @override
  String get payWallRestore => 'Restore purchases';

  @override
  String get payWallRestoreInProgress => 'Restoring…';

  @override
  String get payWallStoreUnavailable => 'In-app purchases are not available on this device.';

  @override
  String get payWallProductLoadError => 'Could not load product information. Please try again later.';

  @override
  String get payWallProductNotFound => 'The purchase product is not configured in the store yet.';

  @override
  String get payWallPurchaseStartFailed => 'Could not start the payment. Check your internet connection and try again.';

  @override
  String get payWallPurchaseFailed => 'Payment could not be completed. Check your internet connection and that your payment method has enough funds. With Mobile Money, approve the request on your phone when prompted. If you were charged, wait a few minutes and tap Restore purchases before trying again.';

  @override
  String get payWallRestoreFailed => 'Could not restore purchases. Please try again.';

  @override
  String get authRequired => 'Sign in with Google first.';

  @override
  String get deviceLimit => 'Too many devices for this account. Contact support.';

  @override
  String get directAuthSignedIn => 'Signed in. You can unlock or restore.';

  @override
  String directAuthSignedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get directAuthGoogleCta => 'Continue with Google';

  @override
  String get directAuthGoogleSubtitle => 'Required to unlock and restore on a new device.';

  @override
  String get directAuthSignOut => 'Sign out';

  @override
  String get directAuthFailed => 'Sign-in failed. Please try again.';

  @override
  String get directMoMoTitle => 'Pay with Mobile Money';

  @override
  String get directMoMoSubtitle => 'Choose your operator and enter the phone number linked to your MoMo wallet. Confirm the payment on your phone when prompted.';

  @override
  String get directMoMoOperatorLabel => 'Mobile Money operator';

  @override
  String get directMoMoPhoneLabel => 'MoMo phone number';

  @override
  String get directMoMoPhoneHint => '6XX XXX XXX';

  @override
  String get directMoMoPayCta => 'Pay now';

  @override
  String directMoMoPayCtaWithAmount(String amount) {
    return 'Pay - $amount';
  }

  @override
  String get directMoMoInvalidPhone => 'Enter a valid Cameroon mobile number (9 digits starting with 6).';

  @override
  String directMoMoInvalidPhoneOperator(String operator) {
    return 'This number does not match $operator. Check the operator and number.';
  }

  @override
  String get directMoMoProvidersFailed => 'Could not load payment operators. Check your connection and try again.';

  @override
  String get directMoMoNoProviders => 'No Mobile Money operators are available for your account yet.';

  @override
  String get directMoMoConfirmOnPhone => 'Confirm the payment on your phone…';

  @override
  String directMoMoConfirmCountdown(String time) {
    return 'Confirm on your phone… $time left';
  }

  @override
  String get directMoMoWaitInitiating => 'Sending the payment request to your operator…';

  @override
  String get directMoMoWaitInitiatingShort => 'Sending request…';

  @override
  String get directMoMoWaitUssd => 'Check your phone: a MoMo confirmation (USSD or notification) should appear. Enter your PIN to approve.';

  @override
  String directMoMoWaitUssdTime(String time) {
    return '$time left to confirm on your phone';
  }

  @override
  String get directMoMoWaitVerifying => 'We\'re confirming your payment with the operator. This usually takes 1 to 2 minutes — please keep the app open.';

  @override
  String get directMoMoWaitVerifyingShort => 'Confirming payment…';

  @override
  String directMoMoWaitVerifyingTime(String time) {
    return 'Verification in progress… $time remaining';
  }

  @override
  String get directMoMoTimeout =>
      'Confirmation is taking longer than expected. If you already approved on your phone, do not pay again — verification continues automatically in the background, or tap Restore purchases in a moment.';

  @override
  String get directMoMoCancelled =>
      'The Mobile Money request was cancelled. No amount was debited — you can try again whenever you\'re ready.';

  @override
  String get directMoMoUnreachable =>
      'Could not reach the payment server. Check your internet connection — if you already confirmed on your phone, verification will continue automatically once you\'re back online.';

  @override
  String get softMigrateBody => 'Pay with Mobile Money: install the Africa edition.';

  @override
  String get softMigrateCta => 'Download';

  @override
  String get directUpdateTitle => 'Update available';

  @override
  String get directUpdateBody => 'A new version is ready. Download and install it now?';

  @override
  String get directUpdateLater => 'Later';

  @override
  String get directUpdateNow => 'Update';

  @override
  String get directUpdateDownloadingTitle => 'Downloading update';

  @override
  String get directUpdateDownloadingBody => 'You can keep using the app. The download continues in the background, even if you close it.';

  @override
  String directUpdateProgress(int percent) {
    return '$percent%';
  }

  @override
  String get directUpdateWaitingNetwork => 'Waiting for a connection…';

  @override
  String get directUpdateHide => 'Continue in background';

  @override
  String get directUpdateReadyTitle => 'Update ready';

  @override
  String get directUpdateReadyBody => 'The new version has been downloaded. Install it now?';

  @override
  String get directUpdateInstall => 'Install';

  @override
  String get directUpdatePermissionTitle => 'Allow app updates';

  @override
  String get directUpdatePermissionBody => 'To install updates, allow this app to install apps in the next screen, then come back here.';

  @override
  String get directUpdateOpenSettings => 'Open settings';

  @override
  String get directUpdateFailed => 'The update could not be downloaded. Check your connection and try again, or download it from the website.';

  @override
  String get directUpdateInstallFailed => 'The update could not be installed. Try again, or download it from the website.';

  @override
  String get directUpdateRetry => 'Try again';

  @override
  String get directUpdateWebsite => 'Website';

  @override
  String get directUninstallPlayTitle => 'Remove the old app?';

  @override
  String get directUninstallPlayBody => 'You can uninstall the Play Store version of Assemblies of God to free space.';

  @override
  String get directUninstallPlayCta => 'Uninstall';

  @override
  String get paymentProcessing => 'Processing purchase…';

  @override
  String get paymentSuccessTitle => 'Purchases restored';

  @override
  String get paymentSuccessBody => 'Your hymnbook access has been restored on this device, including offline.';

  @override
  String get paymentSuccessContinue => 'Continue';

  @override
  String get purchaseReceiptTitle => 'You\'re all set';

  @override
  String get purchaseReceiptSubtitle => 'Your purchase was successful.';

  @override
  String get purchaseReceiptProductName => 'Lifetime hymnbook access';

  @override
  String get purchaseReceiptPurchaseType => 'One-time purchase';

  @override
  String get purchaseReceiptDeviceNote => 'Unlocked on this device. Works offline.';

  @override
  String get purchaseReceiptOpen => 'Open';

  @override
  String get unlockTitle => 'Assemblies of God';

  @override
  String get unlockActiveSubtitle => 'Full access on this device.';

  @override
  String get catalogConnectTitle => 'Download the hymnbook';

  @override
  String get catalogConnectBody => 'Connect to the internet once to save hymns on this device. After that you can sing without a connection.';

  @override
  String get catalogConnectRetry => 'Try again';

  @override
  String get catalogConnectDownloading => 'Saving hymns…';

  @override
  String get catalogConnectError => 'Could not download hymns. Check your connection and try again.';

  @override
  String trialBannerBody(String timeLeft) {
    return 'Full access ends in $timeLeft. After that, a one-time purchase is required.';
  }

  @override
  String get trialBannerCta => 'Unlock';

  @override
  String trialTimeDays(int count) {
    return '$count days';
  }

  @override
  String trialTimeHours(int count) {
    return '$count hours';
  }

  @override
  String trialTimeMinutes(int count) {
    return '$count minutes';
  }

  @override
  String pdfPageIndicator(int page, int total) {
    return '$page / $total';
  }

  @override
  String get pdfPageLoading => '…';

  @override
  String get pdfPasswordRequiredTitle => 'Password required';

  @override
  String get pdfPasswordLabel => 'Password';

  @override
  String get pdfPasswordIncorrect => 'That password did not open the document';

  @override
  String get pdfPasswordOpen => 'Open';

  @override
  String get pdfPasswordUnsupportedBody => 'This device cannot unlock password-protected sheet music in the app. Open it with another PDF reader.';

  @override
  String get pdfOpenCancelled => 'Sheet music was not unlocked.';

  @override
  String get upgradeDialogTitle => 'Update available';

  @override
  String upgradeDialogBody(String appName) {
    return 'A newer version of $appName is ready, with the latest hymns and improvements.';
  }

  @override
  String get upgradeDialogPrompt => 'You must update to keep using the app.';

  @override
  String get upgradeDialogUpdate => 'Update now';

  @override
  String get upgradeDialogLater => 'Not now';

  @override
  String get upgradeDialogReleaseNotes => 'What’s new';

  @override
  String get faqTitle => 'FAQ';

  @override
  String get faqSubtitle => 'How to use the app.';

  @override
  String get faqUsageSection => 'Using the app';

  @override
  String get faqPaymentSection => 'Payment';

  @override
  String get faqSearchQ => 'How do I find a hymn?';

  @override
  String get faqSearchA => 'On the home list, tap Search and type a hymn number, title, lyrics, or author. You can also scroll the numbered list.';

  @override
  String get faqLanguageQ => 'How do I switch English and French?';

  @override
  String get faqLanguageA => 'Use the language toggle on the hymn list and on a hymn’s page. If a hymn is not yet available in the other language, you will see a short message.';

  @override
  String get faqOfflineQ => 'Can I use the app without internet?';

  @override
  String get faqOfflineA => 'All hymn lyrics are bundled with the app and work offline. Audio downloads the first time you open it, then stays on the device.';

  @override
  String get faqAudioQ => 'How does audio work?';

  @override
  String get faqAudioA => 'On a hymn page, open Lyrics to play or download audio. Files are stored on this device so you can use them later offline.';

  @override
  String get faqProjectionQ => 'What is Projection?';

  @override
  String get faqProjectionA => 'Projection shows verses and chorus as slides, including a fullscreen mode for a sanctuary screen or projector.';

  @override
  String get faqRemindersQ => 'What are praise reminders?';

  @override
  String get faqRemindersA => 'In Settings you can turn on two daily notifications (5:00 and 17:00) with encouragement and hymn suggestions. You can turn them off at any time.';

  @override
  String get faqAnnouncementsQ => 'What are important announcements?';

  @override
  String get faqAnnouncementsA => 'Optional push notifications about this app and hymnbook updates. Turn them off in Settings → Reminders. They are separate from the daily praise reminder.';

  @override
  String get faqTypographyQ => 'Can I change the text size or font?';

  @override
  String get faqTypographyA => 'Yes. Settings → Appearance lets you pick brightness, hymn text size, and font, with a live preview.';

  @override
  String get faqTrialQ => 'Is there a free preview?';

  @override
  String get faqTrialA => 'Yes. After the hymnbook is saved on this device you have 1 hour of full access. After that, a one-time unlock is required. There is no subscription.';

  @override
  String get faqRestoreQ => 'I already paid. How do I restore access?';

  @override
  String get faqRestoreA => 'Open Unlock hymnbook in Settings (or the paywall) and tap Restore. On Google Play or the App Store, use the same store account. On the direct APK, sign in with the same Google account you used to pay.';

  @override
  String get faqOfflineAfterPurchaseQ => 'Do I need internet after unlocking?';

  @override
  String get faqOfflineAfterPurchaseA => 'Yes. Lyrics are always offline. Downloaded audio and sheet music stay on the device too.';

  @override
  String get faqPriceQ => 'Where is the price shown?';

  @override
  String get faqPriceA => 'The price comes from Google Play or the App Store and is shown on the unlock screen. It is a one-time purchase, not a recurring charge.';

  @override
  String get faqAdsQ => 'Does the app show ads?';

  @override
  String get faqAdsA => 'No. Assemblies of God does not show advertisements.';

  @override
  String get rateAppTitle => 'Rate the app';

  @override
  String get rateAppSubtitle => 'Leave a review on Google Play.';

  @override
  String get rateAppFailed => 'Could not open the store listing. Try again later.';

  @override
  String get reportHymnTitle => 'Report a hymn issue';

  @override
  String get reportHymnSubtitle => 'Email us about wrong lyrics, numbers, or translations.';

  @override
  String get reportHymnTooltip => 'Report an issue with this hymn';

  @override
  String get reportHymnEmailFailed => 'Could not open email. Check that a mail app is installed.';

  @override
  String get reportHymnEmailSubjectGeneric => 'Assemblies of God — hymn inconsistency';

  @override
  String reportHymnEmailBodyGeneric(String version) {
    return 'Please describe the problem (wrong lyrics, number, translation, audio, or score).\n\nHymn number:\nHymn title:\nLanguage:\nWhat is wrong:\n\nApp version: $version';
  }

  @override
  String reportHymnEmailSubject(String number) {
    return 'Assemblies of God — issue with hymn $number';
  }

  @override
  String reportHymnEmailBody(String number, String title, String version) {
    return 'Please describe the problem (wrong lyrics, number, translation, audio, or score).\n\nHymn number: $number\nHymn title: $title\nWhat is wrong:\n\nApp version: $version';
  }

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutSubtitle => 'App information and version number.';

  @override
  String aboutVersionLabel(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get aboutBody => 'Assemblies of God is the official hymnbook. All lyrics ship with the app and work fully offline. Audio downloads when you open it.';

  @override
  String get payWallContactSupport => 'Payment problem? Contact support';

  @override
  String get payWallContactSupportSubject => 'FGM Hymnals — payment problem';

  @override
  String payWallContactSupportBody(String version) {
    return 'Please describe what happened (error message, payment method, and whether you were charged).\n\nWhat happened:\n\nApp version: $version';
  }
}

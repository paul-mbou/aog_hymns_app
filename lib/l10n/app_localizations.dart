import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr')
  ];

  /// App title.
  ///
  /// In en, this message translates to:
  /// **'Assemblies of God'**
  String get appTitle;

  /// Hymnals title.
  ///
  /// In en, this message translates to:
  /// **'Hymnals'**
  String get hymnalsTitle;

  /// App brand tagline.
  ///
  /// In en, this message translates to:
  /// **'HYMNS • OFFICIAL'**
  String get appBrandTagline;

  /// Organization name on the hymn detail watermark.
  ///
  /// In en, this message translates to:
  /// **'ASSEMBLIES OF GOD'**
  String get detailBrandTitle;

  /// Product line under the organization name on the hymn detail watermark.
  ///
  /// In en, this message translates to:
  /// **'Hymns • Official'**
  String get detailBrandSubtitle;

  /// Settings tooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// Could not load hymns.
  ///
  /// In en, this message translates to:
  /// **'Could not load hymns. Try again.'**
  String get couldNotLoadHymns;

  /// Retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Search title.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// Search hint.
  ///
  /// In en, this message translates to:
  /// **'Search by number, title, lyrics or author'**
  String get searchHint;

  /// Scroll to top.
  ///
  /// In en, this message translates to:
  /// **'Back to top'**
  String get scrollToTop;

  /// Favorites title.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favoritesTitle;

  /// Favorites empty.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet.\nAdd songs from the list to see them here.'**
  String get favoritesEmpty;

  /// Splash organization name.
  ///
  /// In en, this message translates to:
  /// **'Assemblies of God • Official'**
  String get splashOrganizationName;

  /// Settings title.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Nav home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Nav favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get navFavorites;

  /// Nav settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// Language french.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// Language english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Hymn no translation.
  ///
  /// In en, this message translates to:
  /// **'This hymn is not available in the other language yet.'**
  String get hymnNoTranslation;

  /// All hymns offline.
  ///
  /// In en, this message translates to:
  /// **'ALL HYMNS · OFFLINE'**
  String get allHymnsOffline;

  /// Untitled hymn.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get untitledHymn;

  /// No search results.
  ///
  /// In en, this message translates to:
  /// **'No hymns match your search.'**
  String get noSearchResults;

  /// Add to favorites.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addToFavorites;

  /// Remove from favorites.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFromFavorites;

  /// Appearance section.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceSection;

  /// Reminders section.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersSection;

  /// Praise reminders title.
  ///
  /// In en, this message translates to:
  /// **'Praise reminders'**
  String get praiseRemindersTitle;

  /// Praise reminders subtitle.
  ///
  /// In en, this message translates to:
  /// **'Two daily notifications (5:00 and 17:00) with encouragement and hymn suggestions matched to your mood.'**
  String get praiseRemindersSubtitle;

  /// Fcm announcements title.
  ///
  /// In en, this message translates to:
  /// **'Important announcements'**
  String get fcmAnnouncementsTitle;

  /// Fcm announcements subtitle.
  ///
  /// In en, this message translates to:
  /// **'Push notifications for app and hymnbook updates.'**
  String get fcmAnnouncementsSubtitle;

  /// Audio now playing.
  ///
  /// In en, this message translates to:
  /// **'Now playing'**
  String get audioNowPlaying;

  /// Audio ready to play.
  ///
  /// In en, this message translates to:
  /// **'Ready to play'**
  String get audioReadyToPlay;

  /// Audio tap to download.
  ///
  /// In en, this message translates to:
  /// **'Tap to download'**
  String get audioTapToDownload;

  /// Audio downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get audioDownloading;

  /// Data section.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get dataSection;

  /// Legal section.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get legalSection;

  /// Support section.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportSection;

  /// Settings unlock title.
  ///
  /// In en, this message translates to:
  /// **'Unlock hymnbook'**
  String get settingsUnlockTitle;

  /// Settings unlock subtitle.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase. Hymns stay available offline.'**
  String get settingsUnlockSubtitle;

  /// Settings unlock active subtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlocked on this device.'**
  String get settingsUnlockActiveSubtitle;

  /// Privacy policy title.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyTitle;

  /// Privacy policy subtitle.
  ///
  /// In en, this message translates to:
  /// **'How we collect, use, and protect your data.'**
  String get privacyPolicySubtitle;

  /// Privacy policy open failed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the privacy policy. Check your connection.'**
  String get privacyPolicyOpenFailed;

  /// Brightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get brightness;

  /// Theme light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Theme system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Theme dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Font size.
  ///
  /// In en, this message translates to:
  /// **'Font Size'**
  String get fontSize;

  /// No description provided for @fontSizePt.
  ///
  /// In en, this message translates to:
  /// **'{size} pt'**
  String fontSizePt(String size);

  /// Font preview sample.
  ///
  /// In en, this message translates to:
  /// **'Amazing grace, how sweet the sound'**
  String get fontPreviewSample;

  /// Font family.
  ///
  /// In en, this message translates to:
  /// **'Font Family'**
  String get fontFamily;

  /// Refresh hymns title.
  ///
  /// In en, this message translates to:
  /// **'Reload hymns'**
  String get refreshHymnsTitle;

  /// Refresh hymns subtitle.
  ///
  /// In en, this message translates to:
  /// **'Reload the bundled offline hymn catalog.'**
  String get refreshHymnsSubtitle;

  /// Clear data title.
  ///
  /// In en, this message translates to:
  /// **'Clear downloaded data'**
  String get clearDataTitle;

  /// Clear data subtitle.
  ///
  /// In en, this message translates to:
  /// **'Remove downloaded audio and sheet music from this device. Lyrics stay available offline.'**
  String get clearDataSubtitle;

  /// Clear data dialog title.
  ///
  /// In en, this message translates to:
  /// **'Clear downloaded data?'**
  String get clearDataDialogTitle;

  /// Clear data dialog message.
  ///
  /// In en, this message translates to:
  /// **'This deletes downloaded audio and sheet music. The hymn lyrics stay on this device.'**
  String get clearDataDialogMessage;

  /// Clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// Cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Hymns updated success.
  ///
  /// In en, this message translates to:
  /// **'Hymn catalog reloaded.'**
  String get hymnsUpdatedSuccess;

  /// Could not reach server.
  ///
  /// In en, this message translates to:
  /// **'Could not reach server. Showing cached data.'**
  String get couldNotReachServer;

  /// Pull to refresh hint.
  ///
  /// In en, this message translates to:
  /// **'Pull down to refresh'**
  String get pullToRefreshHint;

  /// Downloaded data cleared.
  ///
  /// In en, this message translates to:
  /// **'Downloaded data cleared.'**
  String get downloadedDataCleared;

  /// Failed to clear data.
  ///
  /// In en, this message translates to:
  /// **'Failed to clear some data. Please try again.'**
  String get failedToClearData;

  /// Lyrics tab.
  ///
  /// In en, this message translates to:
  /// **'Lyrics'**
  String get lyricsTab;

  /// Sheet music tab.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get sheetMusicTab;

  /// Projection tab.
  ///
  /// In en, this message translates to:
  /// **'Projection'**
  String get projectionTab;

  /// Song history tab.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get songHistoryTab;

  /// Song history coming soon title.
  ///
  /// In en, this message translates to:
  /// **'Song history coming soon'**
  String get songHistoryComingSoonTitle;

  /// Song history coming soon body.
  ///
  /// In en, this message translates to:
  /// **'The story behind this hymn is not available yet. It will appear here once published.'**
  String get songHistoryComingSoonBody;

  /// Composed label.
  ///
  /// In en, this message translates to:
  /// **'Composed'**
  String get composedLabel;

  /// Key label.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get keyLabel;

  /// Not available.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get notAvailable;

  /// Chorus label.
  ///
  /// In en, this message translates to:
  /// **'Chorus:'**
  String get chorusLabel;

  /// Chorus section label.
  ///
  /// In en, this message translates to:
  /// **'Chorus'**
  String get chorusSectionLabel;

  /// No description provided for @verseLabel.
  ///
  /// In en, this message translates to:
  /// **'Verse {number}'**
  String verseLabel(int number);

  /// Projection fullscreen hint.
  ///
  /// In en, this message translates to:
  /// **'Fullscreen mode for video projector'**
  String get projectionFullscreenHint;

  /// Projection empty.
  ///
  /// In en, this message translates to:
  /// **'No lyrics available for projection.'**
  String get projectionEmpty;

  /// No description provided for @projectionSlideIndicator.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String projectionSlideIndicator(int current, int total);

  /// Projection tap to fullscreen.
  ///
  /// In en, this message translates to:
  /// **'Tap to open fullscreen'**
  String get projectionTapToFullscreen;

  /// Close projection.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeProjection;

  /// Pinch to zoom.
  ///
  /// In en, this message translates to:
  /// **'Pinch to zoom'**
  String get pinchToZoom;

  /// Pinch to zoom pdf.
  ///
  /// In en, this message translates to:
  /// **'Swipe sideways to turn pages · pinch to zoom'**
  String get pinchToZoomPdf;

  /// Sheet music heading.
  ///
  /// In en, this message translates to:
  /// **'Sheet Music'**
  String get sheetMusicHeading;

  /// Partition saved local.
  ///
  /// In en, this message translates to:
  /// **'Sheet music saved on this device. Tap to open in another app.'**
  String get partitionSavedLocal;

  /// Partition tap download.
  ///
  /// In en, this message translates to:
  /// **'Tap to download the sheet music.'**
  String get partitionTapDownload;

  /// Partition none.
  ///
  /// In en, this message translates to:
  /// **'No sheet music available for this hymn.'**
  String get partitionNone;

  /// Open externally.
  ///
  /// In en, this message translates to:
  /// **'Open externally'**
  String get openExternally;

  /// Download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// Previous page.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get previousPage;

  /// Next page.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get nextPage;

  /// Could not display image.
  ///
  /// In en, this message translates to:
  /// **'Could not display this image.'**
  String get couldNotDisplayImage;

  /// No description provided for @couldNotDisplayPdf.
  ///
  /// In en, this message translates to:
  /// **'Could not display this PDF.\n{error}'**
  String couldNotDisplayPdf(String error);

  /// No description provided for @couldNotOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Could not open file: {error}'**
  String couldNotOpenFile(String error);

  /// Download failed generic.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Please try again later.'**
  String get downloadFailedGeneric;

  /// Corrupt file redownloading.
  ///
  /// In en, this message translates to:
  /// **'Corrupt file removed. Re-downloading…'**
  String get corruptFileRedownloading;

  /// Audio could not play.
  ///
  /// In en, this message translates to:
  /// **'Audio file could not be played.'**
  String get audioCouldNotPlay;

  /// Error no file for hymn.
  ///
  /// In en, this message translates to:
  /// **'No file available for this hymn yet.'**
  String get errorNoFileForHymn;

  /// Error invalid download link.
  ///
  /// In en, this message translates to:
  /// **'The download link is invalid. Please contact support.'**
  String get errorInvalidDownloadLink;

  /// Error no internet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please try again when online.'**
  String get errorNoInternet;

  /// Error download forbidden.
  ///
  /// In en, this message translates to:
  /// **'Download not allowed. The file is restricted.'**
  String get errorDownloadForbidden;

  /// Error file not found.
  ///
  /// In en, this message translates to:
  /// **'File not found. It may have been moved or deleted.'**
  String get errorFileNotFound;

  /// Error download failed.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Please try again later.'**
  String get errorDownloadFailed;

  /// Welcome title.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Sacred\nEchoes'**
  String get welcomeTitle;

  /// Welcome subtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore a vast collection of hymns and songs to enrich your spiritual journey.'**
  String get welcomeSubtitle;

  /// Welcome start exploring.
  ///
  /// In en, this message translates to:
  /// **'Start Exploring'**
  String get welcomeStartExploring;

  /// Welcome log in.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get welcomeLogIn;

  /// Label author.
  ///
  /// In en, this message translates to:
  /// **'Author:'**
  String get labelAuthor;

  /// Label key.
  ///
  /// In en, this message translates to:
  /// **'Key:'**
  String get labelKey;

  /// Pay wall title.
  ///
  /// In en, this message translates to:
  /// **'Keep the hymnbook'**
  String get payWallTitle;

  /// Pay wall body.
  ///
  /// In en, this message translates to:
  /// **'Assemblies of God includes the full offline hymnbook.'**
  String get payWallBody;

  /// Pay wall purchase.
  ///
  /// In en, this message translates to:
  /// **'Unlock hymnbook'**
  String get payWallPurchase;

  /// Pay wall authenticating.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get payWallAuthenticating;

  /// Pay wall loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get payWallLoading;

  /// Pay wall already purchased.
  ///
  /// In en, this message translates to:
  /// **'Already purchased?'**
  String get payWallAlreadyPurchased;

  /// Pay wall already unlocked title.
  ///
  /// In en, this message translates to:
  /// **'Hymnbook unlocked'**
  String get payWallAlreadyUnlockedTitle;

  /// Pay wall already unlocked body.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your purchase. All hymns stay available on this device, even without internet.'**
  String get payWallAlreadyUnlockedBody;

  /// Pay wall already unlocked close.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get payWallAlreadyUnlockedClose;

  /// Pay wall restore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get payWallRestore;

  /// Pay wall restore in progress.
  ///
  /// In en, this message translates to:
  /// **'Restoring…'**
  String get payWallRestoreInProgress;

  /// Pay wall store unavailable.
  ///
  /// In en, this message translates to:
  /// **'In-app purchases are not available on this device.'**
  String get payWallStoreUnavailable;

  /// Pay wall product load error.
  ///
  /// In en, this message translates to:
  /// **'Could not load product information. Please try again later.'**
  String get payWallProductLoadError;

  /// Pay wall product not found.
  ///
  /// In en, this message translates to:
  /// **'The purchase product is not configured in the store yet.'**
  String get payWallProductNotFound;

  /// Pay wall purchase start failed.
  ///
  /// In en, this message translates to:
  /// **'Could not start the payment. Check your internet connection and try again.'**
  String get payWallPurchaseStartFailed;

  /// Pay wall purchase failed.
  ///
  /// In en, this message translates to:
  /// **'Payment could not be completed. Check your internet connection and that your payment method has enough funds. With Mobile Money, approve the request on your phone when prompted. If you were charged, wait a few minutes and tap Restore purchases before trying again.'**
  String get payWallPurchaseFailed;

  /// Pay wall restore failed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore purchases. Please try again.'**
  String get payWallRestoreFailed;

  /// Auth required.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google first.'**
  String get authRequired;

  /// Device limit.
  ///
  /// In en, this message translates to:
  /// **'Too many devices for this account. Contact support.'**
  String get deviceLimit;

  /// Direct auth signed in.
  ///
  /// In en, this message translates to:
  /// **'Signed in. You can unlock or restore.'**
  String get directAuthSignedIn;

  /// No description provided for @directAuthSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String directAuthSignedInAs(String email);

  /// Direct auth google cta.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get directAuthGoogleCta;

  /// Direct auth google subtitle.
  ///
  /// In en, this message translates to:
  /// **'Required to unlock and restore on a new device.'**
  String get directAuthGoogleSubtitle;

  /// Direct auth sign out.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get directAuthSignOut;

  /// Direct auth failed.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed. Please try again.'**
  String get directAuthFailed;

  /// Direct mo mo title.
  ///
  /// In en, this message translates to:
  /// **'Pay with Mobile Money'**
  String get directMoMoTitle;

  /// Direct mo mo subtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your operator and enter the phone number linked to your MoMo wallet. Confirm the payment on your phone when prompted.'**
  String get directMoMoSubtitle;

  /// Direct mo mo operator label.
  ///
  /// In en, this message translates to:
  /// **'Mobile Money operator'**
  String get directMoMoOperatorLabel;

  /// Direct mo mo phone label.
  ///
  /// In en, this message translates to:
  /// **'MoMo phone number'**
  String get directMoMoPhoneLabel;

  /// Direct mo mo phone hint.
  ///
  /// In en, this message translates to:
  /// **'6XX XXX XXX'**
  String get directMoMoPhoneHint;

  /// Direct mo mo pay cta.
  ///
  /// In en, this message translates to:
  /// **'Pay now'**
  String get directMoMoPayCta;

  /// No description provided for @directMoMoPayCtaWithAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay - {amount}'**
  String directMoMoPayCtaWithAmount(String amount);

  /// Direct mo mo invalid phone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Cameroon mobile number (9 digits starting with 6).'**
  String get directMoMoInvalidPhone;

  /// No description provided for @directMoMoInvalidPhoneOperator.
  ///
  /// In en, this message translates to:
  /// **'This number does not match {operator}. Check the operator and number.'**
  String directMoMoInvalidPhoneOperator(String operator);

  /// Direct mo mo providers failed.
  ///
  /// In en, this message translates to:
  /// **'Could not load payment operators. Check your connection and try again.'**
  String get directMoMoProvidersFailed;

  /// Direct mo mo no providers.
  ///
  /// In en, this message translates to:
  /// **'No Mobile Money operators are available for your account yet.'**
  String get directMoMoNoProviders;

  /// Direct mo mo confirm on phone.
  ///
  /// In en, this message translates to:
  /// **'Confirm the payment on your phone…'**
  String get directMoMoConfirmOnPhone;

  /// No description provided for @directMoMoConfirmCountdown.
  ///
  /// In en, this message translates to:
  /// **'Confirm on your phone… {time} left'**
  String directMoMoConfirmCountdown(String time);

  /// Direct mo mo wait initiating.
  ///
  /// In en, this message translates to:
  /// **'Sending the payment request to your operator…'**
  String get directMoMoWaitInitiating;

  /// Direct mo mo wait initiating short.
  ///
  /// In en, this message translates to:
  /// **'Sending request…'**
  String get directMoMoWaitInitiatingShort;

  /// Direct mo mo wait ussd.
  ///
  /// In en, this message translates to:
  /// **'Check your phone: a MoMo confirmation (USSD or notification) should appear. Enter your PIN to approve.'**
  String get directMoMoWaitUssd;

  /// No description provided for @directMoMoWaitUssdTime.
  ///
  /// In en, this message translates to:
  /// **'{time} left to confirm on your phone'**
  String directMoMoWaitUssdTime(String time);

  /// Direct mo mo wait verifying.
  ///
  /// In en, this message translates to:
  /// **'We\'re confirming your payment with the operator. This usually takes 1 to 2 minutes — please keep the app open.'**
  String get directMoMoWaitVerifying;

  /// Direct mo mo wait verifying short.
  ///
  /// In en, this message translates to:
  /// **'Confirming payment…'**
  String get directMoMoWaitVerifyingShort;

  /// No description provided for @directMoMoWaitVerifyingTime.
  ///
  /// In en, this message translates to:
  /// **'Verification in progress… {time} remaining'**
  String directMoMoWaitVerifyingTime(String time);

  /// Direct mo mo timeout.
  ///
  /// In en, this message translates to:
  /// **'Confirmation is taking longer than expected. If you already approved on your phone, do not pay again — verification continues automatically in the background, or tap Restore purchases in a moment.'**
  String get directMoMoTimeout;

  /// Direct mo mo cancelled.
  ///
  /// In en, this message translates to:
  /// **'The Mobile Money request was cancelled. No amount was debited — you can try again whenever you're ready.'**
  String get directMoMoCancelled;

  /// Direct mo mo unreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the payment server. Check your internet connection — if you already confirmed on your phone, verification will continue automatically once you're back online.'**
  String get directMoMoUnreachable;

  /// Soft migrate body.
  ///
  /// In en, this message translates to:
  /// **'Pay with Mobile Money: install the Africa edition.'**
  String get softMigrateBody;

  /// Soft migrate cta.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get softMigrateCta;

  /// Direct update title.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get directUpdateTitle;

  /// Direct update body.
  ///
  /// In en, this message translates to:
  /// **'A new version is ready. Download and install it now?'**
  String get directUpdateBody;

  /// Direct update later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get directUpdateLater;

  /// Direct update now.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get directUpdateNow;

  /// Title of the direct update progress dialog.
  ///
  /// In en, this message translates to:
  /// **'Downloading update'**
  String get directUpdateDownloadingTitle;

  /// Explains that the APK download keeps running in background.
  ///
  /// In en, this message translates to:
  /// **'You can keep using the app. The download continues in the background, even if you close it.'**
  String get directUpdateDownloadingBody;

  /// Download progress percentage.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String directUpdateProgress(int percent);

  /// Shown when the update download is paused (no network).
  ///
  /// In en, this message translates to:
  /// **'Waiting for a connection…'**
  String get directUpdateWaitingNetwork;

  /// Hides the progress dialog; download keeps going.
  ///
  /// In en, this message translates to:
  /// **'Continue in background'**
  String get directUpdateHide;

  /// Title when the new APK is downloaded and verified.
  ///
  /// In en, this message translates to:
  /// **'Update ready'**
  String get directUpdateReadyTitle;

  /// Body when the new APK is ready to install.
  ///
  /// In en, this message translates to:
  /// **'The new version has been downloaded. Install it now?'**
  String get directUpdateReadyBody;

  /// Install the downloaded update.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get directUpdateInstall;

  /// Title asking to allow installing unknown apps.
  ///
  /// In en, this message translates to:
  /// **'Allow app updates'**
  String get directUpdatePermissionTitle;

  /// Explains the 'install unknown apps' permission.
  ///
  /// In en, this message translates to:
  /// **'To install updates, allow this app to install apps in the next screen, then come back here.'**
  String get directUpdatePermissionBody;

  /// Opens the install-unknown-apps settings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get directUpdateOpenSettings;

  /// Direct update download failed.
  ///
  /// In en, this message translates to:
  /// **'The update could not be downloaded. Check your connection and try again, or download it from the website.'**
  String get directUpdateFailed;

  /// Direct update install failed or was cancelled.
  ///
  /// In en, this message translates to:
  /// **'The update could not be installed. Try again, or download it from the website.'**
  String get directUpdateInstallFailed;

  /// Retry the direct update.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get directUpdateRetry;

  /// Open the website APK download as fallback.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get directUpdateWebsite;

  /// Direct uninstall play title.
  ///
  /// In en, this message translates to:
  /// **'Remove the old app?'**
  String get directUninstallPlayTitle;

  /// Direct uninstall play body.
  ///
  /// In en, this message translates to:
  /// **'You can uninstall the Play Store version of Assemblies of God to free space.'**
  String get directUninstallPlayBody;

  /// Direct uninstall play cta.
  ///
  /// In en, this message translates to:
  /// **'Uninstall'**
  String get directUninstallPlayCta;

  /// Payment processing.
  ///
  /// In en, this message translates to:
  /// **'Processing purchase…'**
  String get paymentProcessing;

  /// Payment success title.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored'**
  String get paymentSuccessTitle;

  /// Payment success body.
  ///
  /// In en, this message translates to:
  /// **'Your hymnbook access has been restored on this device, including offline.'**
  String get paymentSuccessBody;

  /// Payment success continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get paymentSuccessContinue;

  /// Purchase receipt title.
  ///
  /// In en, this message translates to:
  /// **'You\'re all set'**
  String get purchaseReceiptTitle;

  /// Purchase receipt subtitle.
  ///
  /// In en, this message translates to:
  /// **'Your purchase was successful.'**
  String get purchaseReceiptSubtitle;

  /// Purchase receipt product name.
  ///
  /// In en, this message translates to:
  /// **'Lifetime hymnbook access'**
  String get purchaseReceiptProductName;

  /// Purchase receipt purchase type.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase'**
  String get purchaseReceiptPurchaseType;

  /// Purchase receipt device note.
  ///
  /// In en, this message translates to:
  /// **'Unlocked on this device. Works offline.'**
  String get purchaseReceiptDeviceNote;

  /// Purchase receipt open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get purchaseReceiptOpen;

  /// Unlock title.
  ///
  /// In en, this message translates to:
  /// **'Assemblies of God'**
  String get unlockTitle;

  /// Unlock active subtitle.
  ///
  /// In en, this message translates to:
  /// **'Full access on this device.'**
  String get unlockActiveSubtitle;

  /// Catalog connect title.
  ///
  /// In en, this message translates to:
  /// **'Download the hymnbook'**
  String get catalogConnectTitle;

  /// Catalog connect body.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet once to save hymns on this device. After that you can sing without a connection.'**
  String get catalogConnectBody;

  /// Catalog connect retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get catalogConnectRetry;

  /// Catalog connect downloading.
  ///
  /// In en, this message translates to:
  /// **'Saving hymns…'**
  String get catalogConnectDownloading;

  /// Catalog connect error.
  ///
  /// In en, this message translates to:
  /// **'Could not download hymns. Check your connection and try again.'**
  String get catalogConnectError;

  /// No description provided for @trialBannerBody.
  ///
  /// In en, this message translates to:
  /// **'Full access ends in {timeLeft}. After that, a one-time purchase is required.'**
  String trialBannerBody(String timeLeft);

  /// Trial banner cta.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get trialBannerCta;

  /// No description provided for @trialTimeDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String trialTimeDays(int count);

  /// No description provided for @trialTimeHours.
  ///
  /// In en, this message translates to:
  /// **'{count} hours'**
  String trialTimeHours(int count);

  /// No description provided for @trialTimeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} minutes'**
  String trialTimeMinutes(int count);

  /// No description provided for @pdfPageIndicator.
  ///
  /// In en, this message translates to:
  /// **'{page} / {total}'**
  String pdfPageIndicator(int page, int total);

  /// Pdf page loading.
  ///
  /// In en, this message translates to:
  /// **'…'**
  String get pdfPageLoading;

  /// Pdf password required title.
  ///
  /// In en, this message translates to:
  /// **'Password required'**
  String get pdfPasswordRequiredTitle;

  /// Pdf password label.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get pdfPasswordLabel;

  /// Pdf password incorrect.
  ///
  /// In en, this message translates to:
  /// **'That password did not open the document'**
  String get pdfPasswordIncorrect;

  /// Pdf password open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pdfPasswordOpen;

  /// Pdf password unsupported body.
  ///
  /// In en, this message translates to:
  /// **'This device cannot unlock password-protected sheet music in the app. Open it with another PDF reader.'**
  String get pdfPasswordUnsupportedBody;

  /// Pdf open cancelled.
  ///
  /// In en, this message translates to:
  /// **'Sheet music was not unlocked.'**
  String get pdfOpenCancelled;

  /// Upgrade dialog title.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get upgradeDialogTitle;

  /// No description provided for @upgradeDialogBody.
  ///
  /// In en, this message translates to:
  /// **'A newer version of {appName} is ready, with the latest hymns and improvements.'**
  String upgradeDialogBody(String appName);

  /// Upgrade dialog prompt.
  ///
  /// In en, this message translates to:
  /// **'You must update to keep using the app.'**
  String get upgradeDialogPrompt;

  /// Upgrade dialog update.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get upgradeDialogUpdate;

  /// Upgrade dialog later.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get upgradeDialogLater;

  /// Upgrade dialog release notes.
  ///
  /// In en, this message translates to:
  /// **'What’s new'**
  String get upgradeDialogReleaseNotes;

  /// Faq title.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get faqTitle;

  /// Faq subtitle.
  ///
  /// In en, this message translates to:
  /// **'How to use the app.'**
  String get faqSubtitle;

  /// Faq usage section.
  ///
  /// In en, this message translates to:
  /// **'Using the app'**
  String get faqUsageSection;

  /// Faq payment section.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get faqPaymentSection;

  /// Faq search q.
  ///
  /// In en, this message translates to:
  /// **'How do I find a hymn?'**
  String get faqSearchQ;

  /// Faq search a.
  ///
  /// In en, this message translates to:
  /// **'On the home list, tap Search and type a hymn number, title, lyrics, or author. You can also scroll the numbered list.'**
  String get faqSearchA;

  /// Faq language q.
  ///
  /// In en, this message translates to:
  /// **'How do I switch English and French?'**
  String get faqLanguageQ;

  /// Faq language a.
  ///
  /// In en, this message translates to:
  /// **'Use the language toggle on the hymn list and on a hymn’s page. If a hymn is not yet available in the other language, you will see a short message.'**
  String get faqLanguageA;

  /// Faq offline q.
  ///
  /// In en, this message translates to:
  /// **'Can I use the app without internet?'**
  String get faqOfflineQ;

  /// Faq offline a.
  ///
  /// In en, this message translates to:
  /// **'All hymn lyrics are bundled with the app and work offline. Audio downloads the first time you open it, then stays on the device.'**
  String get faqOfflineA;

  /// Faq audio q.
  ///
  /// In en, this message translates to:
  /// **'How does audio work?'**
  String get faqAudioQ;

  /// Faq audio a.
  ///
  /// In en, this message translates to:
  /// **'On a hymn page, open Lyrics to play or download audio. Files are stored on this device so you can use them later offline.'**
  String get faqAudioA;

  /// Faq projection q.
  ///
  /// In en, this message translates to:
  /// **'What is Projection?'**
  String get faqProjectionQ;

  /// Faq projection a.
  ///
  /// In en, this message translates to:
  /// **'Projection shows verses and chorus as slides, including a fullscreen mode for a sanctuary screen or projector.'**
  String get faqProjectionA;

  /// Faq reminders q.
  ///
  /// In en, this message translates to:
  /// **'What are praise reminders?'**
  String get faqRemindersQ;

  /// Faq reminders a.
  ///
  /// In en, this message translates to:
  /// **'In Settings you can turn on two daily notifications (5:00 and 17:00) with encouragement and hymn suggestions. You can turn them off at any time.'**
  String get faqRemindersA;

  /// Faq announcements q.
  ///
  /// In en, this message translates to:
  /// **'What are important announcements?'**
  String get faqAnnouncementsQ;

  /// Faq announcements a.
  ///
  /// In en, this message translates to:
  /// **'Optional push notifications about this app and hymnbook updates. Turn them off in Settings → Reminders. They are separate from the daily praise reminder.'**
  String get faqAnnouncementsA;

  /// Faq typography q.
  ///
  /// In en, this message translates to:
  /// **'Can I change the text size or font?'**
  String get faqTypographyQ;

  /// Faq typography a.
  ///
  /// In en, this message translates to:
  /// **'Yes. Settings → Appearance lets you pick brightness, hymn text size, and font, with a live preview.'**
  String get faqTypographyA;

  /// Faq trial q.
  ///
  /// In en, this message translates to:
  /// **'Is there a free preview?'**
  String get faqTrialQ;

  /// Faq trial a.
  ///
  /// In en, this message translates to:
  /// **'Yes. After the hymnbook is saved on this device you have 1 hour of full access. After that, a one-time unlock is required. There is no subscription.'**
  String get faqTrialA;

  /// Faq restore q.
  ///
  /// In en, this message translates to:
  /// **'I already paid. How do I restore access?'**
  String get faqRestoreQ;

  /// Faq restore a.
  ///
  /// In en, this message translates to:
  /// **'Open Unlock hymnbook in Settings (or the paywall) and tap Restore. On Google Play or the App Store, use the same store account. On the direct APK, sign in with the same Google account you used to pay.'**
  String get faqRestoreA;

  /// Faq offline after purchase q.
  ///
  /// In en, this message translates to:
  /// **'Do I need internet after unlocking?'**
  String get faqOfflineAfterPurchaseQ;

  /// Faq offline after purchase a.
  ///
  /// In en, this message translates to:
  /// **'Yes. Lyrics are always offline. Downloaded audio and sheet music stay on the device too.'**
  String get faqOfflineAfterPurchaseA;

  /// Faq price q.
  ///
  /// In en, this message translates to:
  /// **'Where is the price shown?'**
  String get faqPriceQ;

  /// Faq price a.
  ///
  /// In en, this message translates to:
  /// **'The price comes from Google Play or the App Store and is shown on the unlock screen. It is a one-time purchase, not a recurring charge.'**
  String get faqPriceA;

  /// Faq ads q.
  ///
  /// In en, this message translates to:
  /// **'Does the app show ads?'**
  String get faqAdsQ;

  /// Faq ads a.
  ///
  /// In en, this message translates to:
  /// **'No. Assemblies of God does not show advertisements.'**
  String get faqAdsA;

  /// Rate app title.
  ///
  /// In en, this message translates to:
  /// **'Rate the app'**
  String get rateAppTitle;

  /// Rate app subtitle.
  ///
  /// In en, this message translates to:
  /// **'Leave a review on Google Play.'**
  String get rateAppSubtitle;

  /// Rate app failed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the store listing. Try again later.'**
  String get rateAppFailed;

  /// Report hymn title.
  ///
  /// In en, this message translates to:
  /// **'Report a hymn issue'**
  String get reportHymnTitle;

  /// Report hymn subtitle.
  ///
  /// In en, this message translates to:
  /// **'Email us about wrong lyrics, numbers, or translations.'**
  String get reportHymnSubtitle;

  /// Report hymn tooltip.
  ///
  /// In en, this message translates to:
  /// **'Report an issue with this hymn'**
  String get reportHymnTooltip;

  /// Report hymn email failed.
  ///
  /// In en, this message translates to:
  /// **'Could not open email. Check that a mail app is installed.'**
  String get reportHymnEmailFailed;

  /// Report hymn email subject generic.
  ///
  /// In en, this message translates to:
  /// **'Assemblies of God — hymn inconsistency'**
  String get reportHymnEmailSubjectGeneric;

  /// No description provided for @reportHymnEmailBodyGeneric.
  ///
  /// In en, this message translates to:
  /// **'Please describe the problem (wrong lyrics, number, translation, audio, or score).\n\nHymn number:\nHymn title:\nLanguage:\nWhat is wrong:\n\nApp version: {version}'**
  String reportHymnEmailBodyGeneric(String version);

  /// No description provided for @reportHymnEmailSubject.
  ///
  /// In en, this message translates to:
  /// **'Assemblies of God — issue with hymn {number}'**
  String reportHymnEmailSubject(String number);

  /// No description provided for @reportHymnEmailBody.
  ///
  /// In en, this message translates to:
  /// **'Please describe the problem (wrong lyrics, number, translation, audio, or score).\n\nHymn number: {number}\nHymn title: {title}\nWhat is wrong:\n\nApp version: {version}'**
  String reportHymnEmailBody(String number, String title, String version);

  /// About title.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// About subtitle.
  ///
  /// In en, this message translates to:
  /// **'App information and version number.'**
  String get aboutSubtitle;

  /// No description provided for @aboutVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({build})'**
  String aboutVersionLabel(String version, String build);

  /// About body.
  ///
  /// In en, this message translates to:
  /// **'Assemblies of God is the official hymnbook. All lyrics ship with the app and work fully offline. Audio downloads when you open it.'**
  String get aboutBody;

  /// Link on the payment dialog that emails support.
  ///
  /// In en, this message translates to:
  /// **'Payment problem? Contact support'**
  String get payWallContactSupport;

  /// Email subject when contacting support about a payment.
  ///
  /// In en, this message translates to:
  /// **'FGM Hymnals — payment problem'**
  String get payWallContactSupportSubject;

  /// Email body when contacting support about a payment.
  ///
  /// In en, this message translates to:
  /// **'Please describe what happened (error message, payment method, and whether you were charged).\n\nWhat happened:\n\nApp version: {version}'**
  String payWallContactSupportBody(String version);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'fr': return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}

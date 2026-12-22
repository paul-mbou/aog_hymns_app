// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Assemblées de Dieu';

  @override
  String get hymnalsTitle => 'Cantiques';

  @override
  String get appBrandTagline => 'CANTIQUES • OFFICIEL';

  @override
  String get detailBrandTitle => 'ASSEMBLÉES DE DIEU';

  @override
  String get detailBrandSubtitle => 'Cantiques • Officiel';

  @override
  String get settingsTooltip => 'Réglages';

  @override
  String get couldNotLoadHymns => 'Impossible de charger les cantiques. Réessayez.';

  @override
  String get retry => 'Réessayer';

  @override
  String get searchTitle => 'Rechercher';

  @override
  String get searchHint => 'Rechercher par numéro, titre, paroles ou auteur';

  @override
  String get scrollToTop => 'Remonter en haut';

  @override
  String get favoritesTitle => 'Favoris';

  @override
  String get favoritesEmpty => 'Aucun favori pour le moment.\nAjoutez des cantiques depuis la liste pour les voir ici.';

  @override
  String get splashOrganizationName => 'Assemblées de Dieu • Officiel';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get navHome => 'Accueil';

  @override
  String get navFavorites => 'Favoris';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String get hymnNoTranslation => 'Ce cantique n’a pas encore de version dans l’autre langue.';

  @override
  String get allHymnsOffline => 'TOUS LES CANTIQUES · HORS LIGNE';

  @override
  String get untitledHymn => 'Sans titre';

  @override
  String get noSearchResults => 'Aucun cantique ne correspond à votre recherche.';

  @override
  String get addToFavorites => 'Ajouter aux favoris';

  @override
  String get removeFromFavorites => 'Retirer des favoris';

  @override
  String get appearanceSection => 'Apparence';

  @override
  String get remindersSection => 'Rappels';

  @override
  String get praiseRemindersTitle => 'Rappels de louange';

  @override
  String get praiseRemindersSubtitle => 'Deux notifications par jour (5 h et 17 h) avec des encouragements et des cantiques adaptés à votre humeur.';

  @override
  String get fcmAnnouncementsTitle => 'Annonces importantes';

  @override
  String get fcmAnnouncementsSubtitle => 'Notifications pour les mises à jour de l’app et du recueil.';

  @override
  String get audioNowPlaying => 'En lecture';

  @override
  String get audioReadyToPlay => 'Prêt à lire';

  @override
  String get audioTapToDownload => 'Appuyer pour télécharger';

  @override
  String get audioDownloading => 'Téléchargement…';

  @override
  String get dataSection => 'Données';

  @override
  String get legalSection => 'Mentions légales';

  @override
  String get supportSection => 'Soutien';

  @override
  String get settingsUnlockTitle => 'Déverrouiller le recueil';

  @override
  String get settingsUnlockSubtitle => 'Achat unique. Les cantiques restent disponibles hors ligne.';

  @override
  String get settingsUnlockActiveSubtitle => 'Déverrouillé sur cet appareil.';

  @override
  String get privacyPolicyTitle => 'Politique de confidentialité';

  @override
  String get privacyPolicySubtitle => 'Comment nous collectons, utilisons et protégeons vos données.';

  @override
  String get privacyPolicyOpenFailed => 'Impossible d\'ouvrir la politique de confidentialité. Vérifiez votre connexion.';

  @override
  String get brightness => 'Luminosité';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeDark => 'Sombre';

  @override
  String get fontSize => 'Taille du texte';

  @override
  String fontSizePt(String size) {
    return '$size pt';
  }

  @override
  String get fontPreviewSample => 'Quel sauveur merveilleux, Jésus mon roi';

  @override
  String get fontFamily => 'Police';

  @override
  String get refreshHymnsTitle => 'Recharger les cantiques';

  @override
  String get refreshHymnsSubtitle => 'Recharger le catalogue de cantiques inclus hors ligne.';

  @override
  String get clearDataTitle => 'Effacer les données téléchargées';

  @override
  String get clearDataSubtitle => 'Supprimer l’audio et les partitions téléchargés. Les paroles restent disponibles hors ligne.';

  @override
  String get clearDataDialogTitle => 'Effacer les données téléchargées ?';

  @override
  String get clearDataDialogMessage => 'Cela supprime l’audio et les partitions téléchargés. Les paroles restent sur cet appareil.';

  @override
  String get clear => 'Effacer';

  @override
  String get cancel => 'Annuler';

  @override
  String get hymnsUpdatedSuccess => 'Catalogue de cantiques rechargé.';

  @override
  String get couldNotReachServer => 'Impossible de joindre le serveur. Affichage des données en cache.';

  @override
  String get pullToRefreshHint => 'Tirez vers le bas pour actualiser';

  @override
  String get downloadedDataCleared => 'Données téléchargées effacées.';

  @override
  String get failedToClearData => 'Échec de l\'effacement. Veuillez réessayer.';

  @override
  String get lyricsTab => 'Paroles';

  @override
  String get sheetMusicTab => 'Partition';

  @override
  String get projectionTab => 'Projection';

  @override
  String get songHistoryTab => 'Histoire';

  @override
  String get songHistoryComingSoonTitle => 'Histoire du chant bientôt disponible';

  @override
  String get songHistoryComingSoonBody => 'L’histoire de ce cantique n’est pas encore disponible. Elle apparaîtra ici dès sa publication.';

  @override
  String get composedLabel => 'Composé';

  @override
  String get keyLabel => 'Tonalité';

  @override
  String get notAvailable => 'N/D';

  @override
  String get chorusLabel => 'Refrain :';

  @override
  String get chorusSectionLabel => 'Refrain';

  @override
  String verseLabel(int number) {
    return 'Couplet $number';
  }

  @override
  String get projectionFullscreenHint => 'Mode plein écran pour vidéoprojecteur';

  @override
  String get projectionEmpty => 'Aucune parole disponible pour la projection.';

  @override
  String projectionSlideIndicator(int current, int total) {
    return '$current / $total';
  }

  @override
  String get projectionTapToFullscreen => 'Toucher pour le plein écran';

  @override
  String get closeProjection => 'Fermer';

  @override
  String get pinchToZoom => 'Pincer pour zoomer';

  @override
  String get pinchToZoomPdf => 'Balayez sur le côté pour changer de page · pincer pour zoomer';

  @override
  String get sheetMusicHeading => 'Partition';

  @override
  String get partitionSavedLocal => 'Partition enregistrée localement. Touchez pour ouvrir dans une autre application.';

  @override
  String get partitionTapDownload => 'Touchez pour télécharger la partition.';

  @override
  String get partitionNone => 'Aucune partition disponible pour ce cantique.';

  @override
  String get openExternally => 'Ouvrir en externe';

  @override
  String get download => 'Télécharger';

  @override
  String get previousPage => 'Page précédente';

  @override
  String get nextPage => 'Page suivante';

  @override
  String get couldNotDisplayImage => 'Impossible d\'afficher cette image.';

  @override
  String couldNotDisplayPdf(String error) {
    return 'Impossible d\'afficher ce PDF.\n$error';
  }

  @override
  String couldNotOpenFile(String error) {
    return 'Impossible d\'ouvrir le fichier : $error';
  }

  @override
  String get downloadFailedGeneric => 'Échec du téléchargement. Veuillez réessayer plus tard.';

  @override
  String get corruptFileRedownloading => 'Fichier corrompu supprimé. Nouveau téléchargement…';

  @override
  String get audioCouldNotPlay => 'Impossible de lire le fichier audio.';

  @override
  String get errorNoFileForHymn => 'Aucun fichier disponible pour ce cantique pour le moment.';

  @override
  String get errorInvalidDownloadLink => 'Le lien de téléchargement est invalide. Contactez le support.';

  @override
  String get errorNoInternet => 'Pas de connexion Internet. Réessayez lorsque vous serez en ligne.';

  @override
  String get errorDownloadForbidden => 'Téléchargement non autorisé. Le fichier est restreint.';

  @override
  String get errorFileNotFound => 'Fichier introuvable. Il a peut-être été déplacé ou supprimé.';

  @override
  String get errorDownloadFailed => 'Échec du téléchargement. Veuillez réessayer plus tard.';

  @override
  String get welcomeTitle => 'Bienvenue à Sacred\nEchoes';

  @override
  String get welcomeSubtitle => 'Explorez une vaste collection de cantiques et chants pour enrichir votre cheminement spirituel.';

  @override
  String get welcomeStartExploring => 'Commencer';

  @override
  String get welcomeLogIn => 'Connexion';

  @override
  String get labelAuthor => 'Auteur :';

  @override
  String get labelKey => 'Tonalité :';

  @override
  String get payWallTitle => 'Garder le recueil';

  @override
  String get payWallBody => 'Assemblées de Dieu inclut le recueil complet hors ligne.';

  @override
  String get payWallPurchase => 'Déverrouiller le recueil';

  @override
  String get payWallAuthenticating => 'Connexion…';

  @override
  String get payWallLoading => 'Chargement…';

  @override
  String get payWallAlreadyPurchased => 'Vous aviez déjà acheté ?';

  @override
  String get payWallAlreadyUnlockedTitle => 'Recueil déverrouillé';

  @override
  String get payWallAlreadyUnlockedBody => 'Merci pour votre achat. Tous les cantiques restent disponibles sur cet appareil, même sans internet.';

  @override
  String get payWallAlreadyUnlockedClose => 'Compris';

  @override
  String get payWallRestore => 'Restaurer les achats';

  @override
  String get payWallRestoreInProgress => 'Restauration…';

  @override
  String get payWallStoreUnavailable => 'Les achats intégrés ne sont pas disponibles sur cet appareil.';

  @override
  String get payWallProductLoadError => 'Impossible de charger les informations du produit. Réessayez plus tard.';

  @override
  String get payWallProductNotFound => 'Le produit d\'achat n\'est pas encore configuré dans la boutique.';

  @override
  String get payWallPurchaseStartFailed => 'Impossible d\'envoyer la demande de paiement. Vérifiez votre connexion internet et réessayez.';

  @override
  String get payWallPurchaseFailed => 'Le paiement n\'a pas pu être finalisé. Vérifiez votre connexion internet et que votre moyen de paiement dispose de fonds suffisants. En Mobile Money, validez la demande sur votre téléphone lorsque vous y êtes invité. Si le montant a été débité, attendez quelques minutes puis touchez Restaurer les achats avant de réessayer.';

  @override
  String get payWallRestoreFailed => 'Impossible de restaurer les achats. Veuillez réessayer.';

  @override
  String get authRequired => 'Connectez-vous d’abord avec Google.';

  @override
  String get deviceLimit => 'Trop d’appareils pour ce compte. Contactez le support.';

  @override
  String get directAuthSignedIn => 'Connecté. Vous pouvez déverrouiller ou restaurer.';

  @override
  String directAuthSignedInAs(String email) {
    return 'Connecté en tant que $email';
  }

  @override
  String get directAuthGoogleCta => 'Continuer avec Google';

  @override
  String get directAuthGoogleSubtitle => 'Nécessaire pour déverrouiller et restaurer sur un nouvel appareil.';

  @override
  String get directAuthSignOut => 'Se déconnecter';

  @override
  String get directAuthFailed => 'Échec de la connexion. Veuillez réessayer.';

  @override
  String get directMoMoTitle => 'Payer en Mobile Money';

  @override
  String get directMoMoSubtitle => 'Choisissez votre opérateur et saisissez le numéro lié à votre portefeuille MoMo. Confirmez le paiement sur votre téléphone lorsque vous y êtes invité.';

  @override
  String get directMoMoOperatorLabel => 'Opérateur Mobile Money';

  @override
  String get directMoMoPhoneLabel => 'Numéro MoMo';

  @override
  String get directMoMoPhoneHint => '6XX XXX XXX';

  @override
  String get directMoMoPayCta => 'Payer';

  @override
  String directMoMoPayCtaWithAmount(String amount) {
    return 'Payer - $amount';
  }

  @override
  String get directMoMoInvalidPhone => 'Saisissez un numéro mobile camerounais valide (9 chiffres commençant par 6).';

  @override
  String directMoMoInvalidPhoneOperator(String operator) {
    return 'Ce numéro ne correspond pas à $operator. Vérifiez l’opérateur et le numéro.';
  }

  @override
  String get directMoMoProvidersFailed => 'Impossible de charger les opérateurs. Vérifiez la connexion et réessayez.';

  @override
  String get directMoMoNoProviders => 'Aucun opérateur Mobile Money n’est disponible pour votre compte.';

  @override
  String get directMoMoConfirmOnPhone => 'Confirmez le paiement sur votre téléphone…';

  @override
  String directMoMoConfirmCountdown(String time) {
    return 'Confirmez sur votre téléphone… $time restantes';
  }

  @override
  String get directMoMoWaitInitiating => 'Envoi de la demande de paiement à votre opérateur…';

  @override
  String get directMoMoWaitInitiatingShort => 'Envoi en cours…';

  @override
  String get directMoMoWaitUssd => 'Regardez votre téléphone : une demande MoMo (USSD ou notification) devrait s\'afficher. Saisissez votre code PIN pour valider.';

  @override
  String directMoMoWaitUssdTime(String time) {
    return '$time restantes pour confirmer sur votre téléphone';
  }

  @override
  String get directMoMoWaitVerifying => 'Nous confirmons votre paiement auprès de l\'opérateur. Comptez généralement 1 à 2 minutes — gardez l\'application ouverte.';

  @override
  String get directMoMoWaitVerifyingShort => 'Confirmation en cours…';

  @override
  String directMoMoWaitVerifyingTime(String time) {
    return 'Vérification en cours… $time restantes';
  }

  @override
  String get directMoMoTimeout =>
      'La confirmation prend plus de temps que prévu. Si vous avez déjà validé sur votre téléphone, ne payez pas une deuxième fois : la vérification continue automatiquement en arrière-plan, ou touchez Restaurer les achats dans un instant.';

  @override
  String get directMoMoCancelled =>
      'La demande Mobile Money a été annulée. Aucun montant n’a été débité — vous pouvez réessayer quand vous voulez.';

  @override
  String get directMoMoUnreachable =>
      'Impossible de joindre le serveur de paiement. Vérifiez votre connexion internet — si vous avez déjà confirmé sur votre téléphone, la vérification reprendra automatiquement dès le retour du réseau.';

  @override
  String get softMigrateBody => 'Payer en Mobile Money : installez l’édition Afrique.';

  @override
  String get softMigrateCta => 'Télécharger';

  @override
  String get directUpdateTitle => 'Mise à jour disponible';

  @override
  String get directUpdateBody => 'Une nouvelle version est prête. Télécharger et installer maintenant ?';

  @override
  String get directUpdateLater => 'Plus tard';

  @override
  String get directUpdateNow => 'Mettre à jour';

  @override
  String get directUpdateDownloadingTitle => 'Téléchargement de la mise à jour';

  @override
  String get directUpdateDownloadingBody => 'Vous pouvez continuer à utiliser l’application. Le téléchargement se poursuit en arrière-plan, même si vous la fermez.';

  @override
  String directUpdateProgress(int percent) {
    return '$percent %';
  }

  @override
  String get directUpdateWaitingNetwork => 'En attente de connexion…';

  @override
  String get directUpdateHide => 'Continuer en arrière-plan';

  @override
  String get directUpdateReadyTitle => 'Mise à jour prête';

  @override
  String get directUpdateReadyBody => 'La nouvelle version est téléchargée. L’installer maintenant ?';

  @override
  String get directUpdateInstall => 'Installer';

  @override
  String get directUpdatePermissionTitle => 'Autoriser les mises à jour';

  @override
  String get directUpdatePermissionBody => 'Pour installer les mises à jour, autorisez cette application à installer des applications sur l’écran suivant, puis revenez ici.';

  @override
  String get directUpdateOpenSettings => 'Ouvrir les réglages';

  @override
  String get directUpdateFailed => 'La mise à jour n’a pas pu être téléchargée. Vérifiez votre connexion et réessayez, ou téléchargez-la depuis le site.';

  @override
  String get directUpdateInstallFailed => 'La mise à jour n’a pas pu être installée. Réessayez, ou téléchargez-la depuis le site.';

  @override
  String get directUpdateRetry => 'Réessayer';

  @override
  String get directUpdateWebsite => 'Site web';

  @override
  String get directUninstallPlayTitle => 'Supprimer l’ancienne app ?';

  @override
  String get directUninstallPlayBody => 'Vous pouvez désinstaller la version Play Store « Assemblées de Dieu » pour libérer de l’espace.';

  @override
  String get directUninstallPlayCta => 'Désinstaller';

  @override
  String get paymentProcessing => 'Achat en cours…';

  @override
  String get paymentSuccessTitle => 'Achats restaurés';

  @override
  String get paymentSuccessBody => 'L\'accès au recueil a été restauré sur cet appareil, y compris hors ligne.';

  @override
  String get paymentSuccessContinue => 'Continuer';

  @override
  String get purchaseReceiptTitle => 'C\'est tout bon';

  @override
  String get purchaseReceiptSubtitle => 'Votre achat a bien été enregistré.';

  @override
  String get purchaseReceiptProductName => 'Accès à vie au recueil';

  @override
  String get purchaseReceiptPurchaseType => 'Achat unique';

  @override
  String get purchaseReceiptDeviceNote => 'Déverrouillé sur cet appareil. Fonctionne hors ligne.';

  @override
  String get purchaseReceiptOpen => 'Ouvrir';

  @override
  String get unlockTitle => 'Assemblées de Dieu';

  @override
  String get unlockActiveSubtitle => 'Accès complet sur cet appareil.';

  @override
  String get catalogConnectTitle => 'Télécharger le recueil';

  @override
  String get catalogConnectBody => 'Connectez-vous une fois à internet pour enregistrer les cantiques sur cet appareil. Ensuite, vous pourrez chanter hors ligne.';

  @override
  String get catalogConnectRetry => 'Réessayer';

  @override
  String get catalogConnectDownloading => 'Enregistrement des cantiques…';

  @override
  String get catalogConnectError => 'Impossible de télécharger les cantiques. Vérifiez la connexion et réessayez.';

  @override
  String trialBannerBody(String timeLeft) {
    return 'L’accès complet se termine dans $timeLeft. Ensuite, un achat unique sera nécessaire.';
  }

  @override
  String get trialBannerCta => 'Déverrouiller';

  @override
  String trialTimeDays(int count) {
    return '$count jours';
  }

  @override
  String trialTimeHours(int count) {
    return '$count heures';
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
  String get pdfPasswordRequiredTitle => 'Mot de passe requis';

  @override
  String get pdfPasswordLabel => 'Mot de passe';

  @override
  String get pdfPasswordIncorrect => 'Ce mot de passe n’a pas ouvert le document';

  @override
  String get pdfPasswordOpen => 'Ouvrir';

  @override
  String get pdfPasswordUnsupportedBody => 'Cet appareil ne peut pas déverrouiller une partition protégée dans l’application. Ouvrez-la avec un autre lecteur PDF.';

  @override
  String get pdfOpenCancelled => 'La partition n’a pas été déverrouillée.';

  @override
  String get upgradeDialogTitle => 'Mise à jour disponible';

  @override
  String upgradeDialogBody(String appName) {
    return 'Une nouvelle version de $appName est prête, avec les derniers cantiques et améliorations.';
  }

  @override
  String get upgradeDialogPrompt => 'Vous devez mettre à jour pour continuer à utiliser l’application.';

  @override
  String get upgradeDialogUpdate => 'Mettre à jour';

  @override
  String get upgradeDialogLater => 'Pas maintenant';

  @override
  String get upgradeDialogReleaseNotes => 'Nouveautés';

  @override
  String get faqTitle => 'FAQ';

  @override
  String get faqSubtitle => 'Comment utiliser l’application.';

  @override
  String get faqUsageSection => 'Utilisation';

  @override
  String get faqPaymentSection => 'Paiement';

  @override
  String get faqSearchQ => 'Comment trouver un cantique ?';

  @override
  String get faqSearchA => 'Sur la liste d’accueil, touchez Rechercher et saisissez un numéro, un titre, des paroles ou un auteur. Vous pouvez aussi faire défiler la liste numérotée.';

  @override
  String get faqLanguageQ => 'Comment passer du français à l’anglais ?';

  @override
  String get faqLanguageA => 'Utilisez le sélecteur de langue sur la liste et sur la page d’un cantique. Si la version n’existe pas encore dans l’autre langue, un court message s’affiche.';

  @override
  String get faqOfflineQ => 'Puis-je utiliser l’app sans internet ?';

  @override
  String get faqOfflineA => 'Toutes les paroles sont incluses dans l’application et fonctionnent hors ligne. L’audio se télécharge à la première ouverture, puis reste sur l’appareil.';

  @override
  String get faqAudioQ => 'Comment fonctionne l’audio ?';

  @override
  String get faqAudioA => 'Sur un cantique, l’onglet Paroles sert à écouter ou télécharger l’audio. Les fichiers restent sur l’appareil pour un usage hors ligne.';

  @override
  String get faqProjectionQ => 'À quoi sert la projection ?';

  @override
  String get faqProjectionA => 'La projection affiche couplets et refrain en diapositives, avec un mode plein écran pour un écran de salle ou un vidéoprojecteur.';

  @override
  String get faqRemindersQ => 'Que sont les rappels de louange ?';

  @override
  String get faqRemindersA => 'Dans Réglages, vous pouvez activer deux notifications quotidiennes (5 h et 17 h) d’encouragement et de suggestions de cantiques. Vous pouvez les désactiver à tout moment.';

  @override
  String get faqAnnouncementsQ => 'Que sont les annonces importantes ?';

  @override
  String get faqAnnouncementsA => 'Des notifications optionnelles sur cette application et les mises à jour du recueil. Désactivez-les dans Réglages → Rappels. Elles sont distinctes du rappel de louange quotidien.';

  @override
  String get faqTypographyQ => 'Puis-je changer la taille ou la police du texte ?';

  @override
  String get faqTypographyA => 'Oui. Réglages → Apparence permet de choisir la luminosité, la taille du texte des cantiques et la police, avec un aperçu en direct.';

  @override
  String get faqTrialQ => 'Y a-t-il un essai gratuit ?';

  @override
  String get faqTrialA => 'Oui. Une fois le recueil enregistré sur cet appareil, vous avez 1 heure d’accès complet. Ensuite, un déverrouillage unique est requis. Il n’y a pas d’abonnement.';

  @override
  String get faqRestoreQ => 'J’ai déjà payé. Comment retrouver l’accès ?';

  @override
  String get faqRestoreA => 'Ouvrez Déverrouiller le recueil dans Réglages (ou l’écran d’achat) puis Restaurer. Sur Google Play ou l’App Store, utilisez le même compte boutique. Sur l’APK direct, connectez-vous avec le même compte Google que lors du paiement.';

  @override
  String get faqOfflineAfterPurchaseQ => 'Faut-il internet après le déverrouillage ?';

  @override
  String get faqOfflineAfterPurchaseA => 'Oui. Les paroles sont toujours hors ligne. L’audio et les partitions téléchargés restent aussi sur l’appareil.';

  @override
  String get faqPriceQ => 'Où voir le prix ?';

  @override
  String get faqPriceA => 'Le prix vient de Google Play ou de l’App Store et s’affiche sur l’écran de déverrouillage. C’est un achat unique, pas un prélèvement récurrent.';

  @override
  String get faqAdsQ => 'L’application affiche-t-elle des publicités ?';

  @override
  String get faqAdsA => 'Non. Assemblées de Dieu n’affiche pas de publicité.';

  @override
  String get rateAppTitle => 'Noter l’application';

  @override
  String get rateAppSubtitle => 'Laisser un avis sur Google Play.';

  @override
  String get rateAppFailed => 'Impossible d’ouvrir la fiche du store. Réessayez plus tard.';

  @override
  String get reportHymnTitle => 'Signaler un cantique';

  @override
  String get reportHymnSubtitle => 'Nous écrire en cas d’erreur de paroles, de numéro ou de traduction.';

  @override
  String get reportHymnTooltip => 'Signaler un problème sur ce cantique';

  @override
  String get reportHymnEmailFailed => 'Impossible d’ouvrir l’e-mail. Vérifiez qu’une application mail est installée.';

  @override
  String get reportHymnEmailSubjectGeneric => 'Assemblées de Dieu — incohérence de cantique';

  @override
  String reportHymnEmailBodyGeneric(String version) {
    return 'Décrivez le problème (paroles, numéro, traduction, audio ou partition).\n\nNuméro du cantique :\nTitre :\nLangue :\nCe qui ne va pas :\n\nVersion de l’app : $version';
  }

  @override
  String reportHymnEmailSubject(String number) {
    return 'Assemblées de Dieu — problème sur le cantique $number';
  }

  @override
  String reportHymnEmailBody(String number, String title, String version) {
    return 'Décrivez le problème (paroles, numéro, traduction, audio ou partition).\n\nNuméro du cantique : $number\nTitre : $title\nCe qui ne va pas :\n\nVersion de l’app : $version';
  }

  @override
  String get aboutTitle => 'À propos';

  @override
  String get aboutSubtitle => 'Informations sur l’app et numéro de version.';

  @override
  String aboutVersionLabel(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get aboutBody => 'Assemblées de Dieu — le recueil officiel. Toutes les paroles sont incluses et fonctionnent hors ligne. L’audio se télécharge à l’ouverture.';

  @override
  String get payWallContactSupport => 'Problème de paiement ? Contacter le support';

  @override
  String get payWallContactSupportSubject => 'FGM Hymnals — problème de paiement';

  @override
  String payWallContactSupportBody(String version) {
    return 'Décrivez ce qui s\'est passé (message d\'erreur, moyen de paiement, et si vous avez été débité).\n\nCe qui s\'est passé :\n\nVersion de l\'application : $version';
  }
}

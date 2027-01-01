// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get languageNameEnglish => 'English';

  @override
  String get languageNameFrench => 'Français';

  @override
  String get languageChoiceSemantics => 'Language · Langue';

  @override
  String get appLanguageSystem => 'Système';

  @override
  String get commonNext => 'Suivant';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonDone => 'Terminé';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonTryAgain => 'Réessayer';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonLiveBadge => 'LIVE';

  @override
  String get commonDismiss => 'Masquer';

  @override
  String get commonConnectWithTwitch => 'Se connecter avec Twitch';

  @override
  String get settingsLanguageTitle => 'Langue';

  @override
  String settingsLanguageSystemSubtitle({required String language}) {
    return '« Système » suit la langue de votre appareil (actuellement : $language).';
  }

  @override
  String get languageInTextEnglish => 'anglais';

  @override
  String get languageInTextFrench => 'français';

  @override
  String get languagePromptTitle => 'Choisissez votre langue';

  @override
  String get languagePromptBody =>
      'ONSET est désormais disponible en anglais et en français. Vous pourrez changer de langue à tout moment dans Paramètres › Général.';

  @override
  String get languagePromptConfirm => 'Continuer';

  @override
  String get onboardingIntroDescription =>
      'Un client mobile pour Twitch, compatible avec 7TV, BetterTTV (BTTV) et FrankerFaceZ (FFZ).';

  @override
  String get onboardingIntroEyebrow => 'Premier lancement';

  @override
  String get onboardingProgressLabel => 'Progression de la prise en main';

  @override
  String onboardingProgressValue({required int step, required int count}) {
    return 'Étape $step sur $count';
  }

  @override
  String get onboardingLoginTitle => 'Connexion';

  @override
  String get onboardingLoginLead =>
      'ONSET a besoin de votre autorisation pour vous permettre de discuter dans le chat, de voir les lives des chaînes que vous suivez, et plus encore.';

  @override
  String get onboardingLoginAuthorizeHeader => 'Ce que vous autorisez';

  @override
  String get onboardingPermissionChatTitle => 'Chat';

  @override
  String get onboardingPermissionChatDetail => 'Lire et envoyer des messages';

  @override
  String get onboardingPermissionFollowsTitle => 'Chaînes suivies';

  @override
  String get onboardingPermissionFollowsDetail => 'Voir qui est en direct';

  @override
  String get onboardingPermissionEmotesTitle => 'Vos emotes';

  @override
  String get onboardingPermissionEmotesDetail =>
      'Utiliser vos emotes d’abonné et de follower';

  @override
  String get onboardingPermissionWhispersTitle => 'Chuchotements';

  @override
  String get onboardingPermissionWhispersDetail =>
      'Lire et envoyer des chuchotements';

  @override
  String get onboardingPermissionModerationTitle => 'Modération';

  @override
  String get onboardingPermissionModerationDetail =>
      'Bannissements, AutoMod, termes, mode bouclier, modes du chat';

  @override
  String get onboardingPermissionClipsTitle => 'Clips';

  @override
  String get onboardingPermissionClipsDetail =>
      'Créer des clips à partir d’un live';

  @override
  String get onboardingPermissionBlocksTitle => 'Blocages et couleur du pseudo';

  @override
  String get onboardingPermissionBlocksDetail =>
      'Gérer les blocages, changer votre couleur dans le chat';

  @override
  String get onboardingLoginDisclaimer =>
      'ONSET ne demande que les autorisations nécessaires, via l’API officielle de Twitch. Vous pourrez les consulter avant de les accorder.';

  @override
  String get onboardingLoginSkip => 'Passer';

  @override
  String get onboardingSetupTitle => 'Configuration';

  @override
  String get onboardingSetupLead =>
      'Ajustons quelques réglages avant de commencer. Ceux-ci et bien d’autres restent modifiables à tout moment.';

  @override
  String onboardingSetupLoggedInAs({required String name}) {
    return 'Compte connecté : $name';
  }

  @override
  String get loginSigningIn => 'Connexion en cours…';

  @override
  String get onboardingSetupLoginFailed =>
      'Échec de la connexion · réessayez en revenant en arrière, ou plus tard depuis l’onglet Profil';

  @override
  String get onboardingSetupNotLoggedIn =>
      'Aucun compte connecté · vous pourrez vous connecter plus tard depuis l’onglet Profil';

  @override
  String get onboardingSetupPreviewChannel => 'Chaîne en direct';

  @override
  String get onboardingSetupPreviewDetail => 'Catégorie · spectateurs';

  @override
  String onboardingSetupPreviewSemantics({
    required String name,
    required String detail,
  }) {
    return 'Aperçu : $name, $detail';
  }

  @override
  String get onboardingSetupPreviewBadge => 'APERÇU';

  @override
  String get onboardingSetupThemeTitle => 'Thème';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get onboardingSetupThemeSystemNote => 'Suit votre appareil';

  @override
  String get onboardingSetupThemeLightNote => 'Surfaces claires partout';

  @override
  String get onboardingSetupThemeDarkNote => 'Le thème par défaut d’ONSET';

  @override
  String get accentColorTitle => 'Couleur d’accent';

  @override
  String get settingsDarkBackground => 'Fond sombre';

  @override
  String get settingsDarkBackgroundDetail => 'Utilisé par le thème sombre';

  @override
  String get settingsDarkBackgroundStandard => 'Standard';

  @override
  String get settingsDarkBackgroundBlack => 'Noir pur';

  @override
  String get settingsDarkBackgroundCustom => 'Personnalisé';

  @override
  String get settingsDarkBackgroundColor => 'Couleur du fond';

  @override
  String get settingsDarkBackgroundChange => 'Modifier la couleur du fond';

  @override
  String accentColorSemantics({required String hex}) {
    return 'Couleur d’accent, $hex';
  }

  @override
  String get accentColorRandom => 'Aléatoire';

  @override
  String get accentSaturationBrightness => 'Saturation et luminosité';

  @override
  String accentSaturationBrightnessValue({
    required int saturation,
    required int brightness,
  }) {
    return '$saturation %, $brightness %';
  }

  @override
  String accentHue({required int degrees}) {
    String _temp0 = intl.Intl.pluralLogic(
      degrees,
      locale: localeName,
      other: 'Teinte $degrees degrés',
      one: 'Teinte $degrees degré',
    );
    return '$_temp0';
  }

  @override
  String get onboardingSetupHistoryTitle =>
      'Historique de secours du chat (tiers)';

  @override
  String onboardingSetupHistoryDetail({required String link}) {
    return 'Si l’historique du chat de Twitch est indisponible, ne se charge pas ou est vide, ONSET récupère les messages récents depuis $link, qui reçoit alors le nom de la chaîne.';
  }

  @override
  String get onboardingSetupCrashTitle =>
      'Partager les rapports de plantage et statistiques';

  @override
  String get onboardingSetupCrashDetail =>
      'Aidez-nous à améliorer ONSET en envoyant les rapports de plantage et les statistiques d’utilisation via Firebase. Ni votre compte Twitch ni vos chaînes ne sont transmis.';

  @override
  String get onboardingWelcomeTitle => 'Bienvenue !';

  @override
  String get onboardingWelcomeLead => 'Encore quelques petites choses…';

  @override
  String get onboardingWelcomeTipGitHub =>
      'Le bouton GitHub, en haut à droite des paramètres, ouvre le dépôt d’ONSET : explorez le code source, signalez des bugs, proposez des fonctionnalités, et plus encore.';

  @override
  String get onboardingWelcomeTipChangelog =>
      'Les liens vers le journal complet des modifications et la FAQ se trouvent dans les paramètres, rubrique « Autres ».';

  @override
  String get onboardingWelcomeTipRating =>
      'ONSET recherche lui-même les nouveaux builds, et les notes de version s’ouvrent après chaque mise à jour.';

  @override
  String get onboardingWelcomeGo => 'C’est parti !';

  @override
  String get loginHelpTooltip => 'Aide à la connexion';

  @override
  String get loginHelpTitle => 'Contourner le bandeau de cookies de Twitch';

  @override
  String get loginHelpBodyOnboarding =>
      'Si le bandeau de cookies de Twitch bloque encore la connexion, appuyez sur l’un des liens de son texte sur la politique de cookies et naviguez jusqu’à la page d’accueil de Twitch. De là, essayez de vous connecter depuis l’icône de profil en haut à droite. Une fois la connexion effectuée, revenez à la première étape de la prise en main, puis réessayez.';

  @override
  String get loginHelpBodyElsewhere =>
      'Si le bandeau de cookies de Twitch bloque encore la connexion, appuyez sur l’un des liens de son texte sur la politique de cookies et naviguez jusqu’à la page d’accueil de Twitch. De là, essayez de vous connecter depuis l’icône de profil en haut à droite. Une fois la connexion effectuée, revenez en arrière, puis rouvrez la page de connexion.';

  @override
  String loginHostSecure({required String host}) {
    return 'Page sécurisée : $host';
  }

  @override
  String loginHostPage({required String host}) {
    return 'Page : $host';
  }

  @override
  String get loginFailedLine => 'Twitch n’a pas pu vous connecter. Réessayez.';

  @override
  String get loginLoadFailedTitle => 'Impossible de joindre Twitch';

  @override
  String get loginLoadFailedDetail =>
      'Vérifiez votre connexion Internet, puis réessayez.';

  @override
  String get shellSectionHome => 'Accueil';

  @override
  String get shellSectionBrowse => 'Parcourir';

  @override
  String get shellSectionActivity => 'Activité';

  @override
  String get shellSectionProfile => 'Profil';

  @override
  String shellActivityNew({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Activité, $count éléments non lus',
      one: 'Activité, $count élément non lu',
    );
    return '$_temp0';
  }

  @override
  String get shellProfileUpdate => 'Profil, mise à jour disponible';

  @override
  String get shellFeedFollowing => 'Suivis';

  @override
  String get shellFeedLive => 'En direct';

  @override
  String get shellFeedClips => 'Clips';

  @override
  String get shellBrowseCategories => 'Catégories';

  @override
  String get shellBrowseLiveChannels => 'Chaînes en direct';

  @override
  String get shellActivityNotifications => 'Notifications';

  @override
  String get shellWhispers => 'Chuchotements';

  @override
  String shellWhispersUnread({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chuchotements ($count non lus)',
      one: 'Chuchotements ($count non lu)',
    );
    return '$_temp0';
  }

  @override
  String get shellWhispersRefused =>
      'Chuchotements (reconnectez-vous pour les recevoir)';

  @override
  String shellTabUnread({required String label, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label, $count éléments non lus',
      one: '$label, $count élément non lu',
    );
    return '$_temp0';
  }

  @override
  String get shellNavSemantics => 'Navigation principale';

  @override
  String get shellSearch => 'Rechercher';

  @override
  String get shellSearchHint =>
      'Rechercher des chaînes, des catégories ou des vidéos';

  @override
  String get shellSettings => 'Paramètres';

  @override
  String homeOpenChannelFailed({required String login}) {
    return 'Impossible d’ouvrir la chaîne $login.';
  }

  @override
  String mentionNotice({required String login}) {
    return 'Nouvelle mention dans le chat de la chaîne $login';
  }

  @override
  String get deepLinkCategoryFallback => 'Catégorie';

  @override
  String deepLinkFailed({required String uri}) {
    return 'Impossible d’ouvrir « $uri »';
  }

  @override
  String get deepLinkOpenInBrowser => 'Ouvrir dans le navigateur';

  @override
  String get scrollToTop => 'Revenir en haut';

  @override
  String get miniPlayerReturn => 'Revenir au live';

  @override
  String get miniPlayerClose => 'Fermer le mini-lecteur';

  @override
  String get userActionsProfile => 'Profil';

  @override
  String get userActionsVideos => 'Vidéos';

  @override
  String userActionsPin({required String name}) {
    return 'Épingler $name';
  }

  @override
  String userActionsUnpin({required String name}) {
    return 'Désépingler $name';
  }

  @override
  String userActionsBlock({required String name}) {
    return 'Bloquer $name';
  }

  @override
  String userActionsFollow({required String name}) {
    return 'Suivre $name';
  }

  @override
  String userActionsUnfollow({required String name}) {
    return 'Ne plus suivre $name';
  }

  @override
  String get userActionsCopyLink => 'Copier le lien';

  @override
  String get userActionsLinkCopied => 'Lien copié';

  @override
  String userActionsShare({required String name}) {
    return 'Partager $name';
  }

  @override
  String userActionsReport({required String name}) {
    return 'Signaler $name';
  }

  @override
  String get draggableDividerChatWidth => 'Largeur du chat';

  @override
  String draggableDividerValue({required int percent}) {
    return '$percent %';
  }

  @override
  String get photoViewThumbnail => 'Voir la miniature';

  @override
  String get photoViewOriginal => 'Voir l’original';

  @override
  String get videoListEmptyHint => 'Tirez vers le bas pour actualiser.';

  @override
  String get releaseNotesEarlierVersions => 'Versions précédentes';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsCustomize => 'Personnaliser';

  @override
  String get settingsSectionsSemantics => 'Rubriques des paramètres';

  @override
  String get settingsJumpToGroup => 'Aller à un groupe';

  @override
  String get settingsPageGeneral => 'Général';

  @override
  String get settingsPageGeneralDescription =>
      'Le thème, les cartes de live, la navigation et les liens';

  @override
  String get settingsPageVideo => 'Vidéo';

  @override
  String get settingsPageVideoDescription =>
      'Le lecteur à faible latence, la lecture, l’interface du lecteur, les vidéos et les sous-titres';

  @override
  String get settingsPageChat => 'Chat';

  @override
  String get settingsPageChatDescription =>
      'L’apparence, le délai, les alertes et les filtres du chat';

  @override
  String get settingsPageNotifications => 'Notifications';

  @override
  String get settingsPageNotificationsDescription =>
      'Les notifications de live et de mention dans le chat';

  @override
  String get settingsPageOther => 'Autres';

  @override
  String get settingsPageOtherDescription =>
      'Les mises à jour, le stockage, la confidentialité et la rubrique À propos';

  @override
  String get settingsPageAccount => 'Compte';

  @override
  String get settingsPageAccountDescription => 'Votre compte Twitch dans ONSET';

  @override
  String get settingsPageBlocked => 'Utilisateurs bloqués';

  @override
  String get settingsPageBlockedDescription =>
      'Les personnes que vous avez bloquées sur Twitch';

  @override
  String get settingsPageChatFilters => 'Modifier les filtres du chat';

  @override
  String get settingsSummaryGeneral =>
      'Thème, couleur d’accent, navigation, liens';

  @override
  String get settingsSummaryVideo =>
      'Lecteur à faible latence, sous-titres, interface';

  @override
  String get settingsSummaryChat => 'Taille, alertes, filtres, emotes';

  @override
  String get settingsSummaryNotifications => 'Lives et mentions dans le chat';

  @override
  String get settingsSummaryNotificationsLoggedOut =>
      'Connectez-vous pour recevoir les notifications de live et de mention';

  @override
  String get settingsSummaryOther =>
      'Mises à jour, cache, confidentialité, à propos';

  @override
  String settingsSummaryMentions({required String mentions}) {
    String _temp0 = intl.Intl.selectLogic(mentions, {
      'on': 'Mentions activées',
      'other': 'Mentions désactivées',
    });
    return '$_temp0';
  }

  @override
  String settingsSummaryGoLiveMentions({
    required String goLive,
    required String mentions,
  }) {
    String _temp0 = intl.Intl.selectLogic(goLive, {
      'on': 'Notifications de live activées',
      'other': 'Notifications de live désactivées',
    });
    String _temp1 = intl.Intl.selectLogic(mentions, {
      'on': 'mentions activées',
      'other': 'mentions désactivées',
    });
    return '$_temp0 · $_temp1';
  }

  @override
  String get settingsUnableToReachTwitch => 'Impossible de joindre Twitch';

  @override
  String get settingsCheckConnection =>
      'Vérifiez votre connexion Internet, puis réessayez';

  @override
  String get settingsReconnect => 'Réessayer';

  @override
  String get settingsAccountCardDetail =>
      'Session Twitch, utilisateurs bloqués, twitch.tv, déconnexion';

  @override
  String get settingsAnonymous => 'Anonyme';

  @override
  String get settingsWatchingWithoutAccount => 'Visionnage sans compte';

  @override
  String get settingsLoginPitch =>
      'Connectez-vous pour discuter dans le chat, voir les lives des chaînes que vous suivez, et plus encore.';

  @override
  String get settingsLoginDisclaimer =>
      'ONSET ne demande que les autorisations nécessaires, via l’API officielle de Twitch. Vous pourrez les consulter avant de les accorder.';

  @override
  String get settingsTokenLoginTip =>
      'Vous avez copié un jeton ? Appuyez de manière prolongée sur cette carte pour vous connecter avec ce jeton.';

  @override
  String get settingsTokenLoginHint => 'se connecter avec un jeton copié';

  @override
  String get settingsYourAccount => 'Votre compte';

  @override
  String get settingsMyChannel => 'Ma chaîne';

  @override
  String get settingsOnTwitch => 'Sur twitch.tv';

  @override
  String get settingsTwitchSecurity => 'Sécurité et confidentialité';

  @override
  String get settingsTwitchSecurityDetail =>
      'Mot de passe, e-mail, téléphone, double authentification – sur twitch.tv';

  @override
  String get settingsTwitchConnections => 'Connexions';

  @override
  String get settingsTwitchConnectionsDetail =>
      'Comptes associés – sur twitch.tv';

  @override
  String get settingsLogOut => 'Se déconnecter';

  @override
  String get settingsLogOutTitle => 'Déconnexion';

  @override
  String get settingsLogOutMessage => 'Voulez-vous vraiment vous déconnecter ?';

  @override
  String settingsJoined({required DateTime date}) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMM(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Membre depuis $dateString';
  }

  @override
  String get settingsYourProfile => 'Votre profil';

  @override
  String get settingsUnblock => 'Débloquer';

  @override
  String settingsUnblockName({required String name}) {
    return 'Débloquer $name';
  }

  @override
  String settingsUnblockMessage({required String name}) {
    return 'Voulez-vous vraiment débloquer « $name » ?';
  }

  @override
  String get settingsBlock => 'Bloquer';

  @override
  String settingsBlockMessage({required String name}) {
    return 'Voulez-vous vraiment bloquer « $name » ? Cette personne n’apparaîtra plus dans les listes de chaînes, les résultats de recherche et les messages du chat.';
  }

  @override
  String get commonYes => 'Oui';

  @override
  String get settingsNoBlockedUsers => 'Aucun utilisateur bloqué';

  @override
  String settingsBlockedCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count utilisateurs bloqués',
      one: '$count utilisateur bloqué',
    );
    return '$_temp0';
  }

  @override
  String get settingsBlockedNote =>
      'Les utilisateurs bloqués n’apparaissent plus dans les listes de chaînes, les résultats de recherche et les messages du chat. Tirez vers le bas pour actualiser.';

  @override
  String get authForeignTokenNotice =>
      'Ce jeton a été créé pour une autre application – certaines fonctionnalités risquent d’être indisponibles.';

  @override
  String get authSessionEndedNotice =>
      'Votre session Twitch a pris fin. Reconnectez-vous depuis les paramètres.';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get settingsAccentColorChange => 'Changer la couleur d’accent';

  @override
  String get settingsAccentColorLive =>
      'S’applique partout dès que vous la choisissez';

  @override
  String get settingsStreamCard => 'Carte de live';

  @override
  String get settingsPageHome => 'Écran d’accueil';

  @override
  String get settingsPageHomeDetail => 'Miniatures, onglets et sections';

  @override
  String get settingsThumbnails => 'Miniatures';

  @override
  String get thumbnailSizeNone => 'Aucune';

  @override
  String get thumbnailSizeSmall => 'Petites';

  @override
  String get thumbnailSizeMedium => 'Moyennes';

  @override
  String get thumbnailSizeLarge => 'Grandes';

  @override
  String get homeSectionTags => 'Tags des lives';

  @override
  String get settingsHomeTop => 'Haut de l’écran';

  @override
  String get settingsCompactHeader => 'En-tête compact';

  @override
  String get settingsCompactHeaderDetail =>
      'Sur téléphone, le logo et les onglets tiennent sur une ligne';

  @override
  String get homeSectionFilters => 'Filtres';

  @override
  String get homeSectionFiltersDetail =>
      'La rangée avec la langue et les tags les plus utilisés';

  @override
  String get homeSectionLive => 'Onglet En direct';

  @override
  String get homeSectionClips => 'Onglet Clips';

  @override
  String get continueWatchingPlaceTop => 'En haut';

  @override
  String get continueWatchingPlaceBelowLive => 'Sous les lives';

  @override
  String get continueWatchingPlaceHidden => 'Masqué';

  @override
  String get homeSectionCategories => 'Catégories suivies';

  @override
  String get homeSectionOffline => 'Chaînes hors ligne';

  @override
  String get settingsFollowedClipsFirst => 'Chaînes suivies en premier';

  @override
  String get settingsFollowedClipsFirstDetail =>
      'L’onglet Clips commence par les clips récents des chaînes que vous suivez';

  @override
  String get settingsBrowse => 'Parcourir';

  @override
  String get settingsStartTab => 'Ouvrir l’application sur';

  @override
  String get settingsLinks => 'Liens';

  @override
  String get settingsExternalBrowser =>
      'Ouvrir les liens dans un navigateur externe';

  @override
  String get settingsConfirmLinks => 'Demander avant d’ouvrir un lien';

  @override
  String get settingsConfirmLinksDetail =>
      'Indique où mène un lien du chat ou du profil d’une chaîne avant de l’ouvrir.';

  @override
  String get linkConfirmTitle => 'Ouvrir ce lien ?';

  @override
  String linkConfirmBody({required String host}) {
    return 'Ce lien mène à $host, en dehors d’ONSET.';
  }

  @override
  String get linkConfirmDontAsk => 'Ne plus demander';

  @override
  String get linkConfirmOpen => 'Ouvrir';

  @override
  String get settingsStreamLanguage => 'Langue des lives';

  @override
  String get streamLanguageAll => 'Toutes les langues';

  @override
  String get streamLanguageOther => 'Autre';

  @override
  String get settingsHideLabeled =>
      'Masquer les lives selon leur classification';

  @override
  String settingsHideLabeledValue({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classifications',
      one: '$count classification',
      zero: 'Aucune',
    );
    return '$_temp0';
  }

  @override
  String get settingsHideLabeledNote =>
      'Les lives qui portent ces classifications sont exclus des onglets En direct et Chaînes en direct, des catégories et des tags. Les chaînes suivies s’affichent toujours.';

  @override
  String get contentLabelDrugs =>
      'Drogues, intoxication ou consommation excessive de tabac';

  @override
  String get contentLabelSexualThemes => 'Thèmes sexuels';

  @override
  String get contentLabelViolentGraphic =>
      'Représentations violentes et explicites';

  @override
  String get contentLabelGambling => 'Jeux d’argent';

  @override
  String get contentLabelProfanity => 'Grossièretés ou vulgarité marquées';

  @override
  String get contentLabelMatureGame => 'Jeu classé pour adultes';

  @override
  String get contentLabelPolitics =>
      'Politique et questions sociales sensibles';

  @override
  String get settingsLowLatencyPlayer => 'Lecteur à faible latence';

  @override
  String get settingsLowLatencyPlayerSwitch =>
      'Lecteur à faible latence (Amazon IVS)';

  @override
  String get settingsLowLatencyPlayerDetail =>
      'Lit le live avec le lecteur Amazon IVS, qui repose sur la même technologie vidéo que Twitch, pour une faible latence. Désactivez cette option pour utiliser le lecteur web d’origine de Twitch.';

  @override
  String get settingsAutoLatency => 'Latence automatique';

  @override
  String get settingsAutoLatencyDetail =>
      'Garde le live au plus près du direct en le lisant très légèrement plus vite quand il prend du retard, sans le recharger. Si la lecture se bloque trop souvent en « Ultra », les lives suivants passent en « Standard » pendant un moment. S’applique à la prochaine ouverture d’un live.';

  @override
  String get settingsLiveCatchUp => 'Rattrapage du direct';

  @override
  String get settingsLiveCatchUpDetail =>
      '« Accélérer » lit un peu plus vite jusqu’à rattraper le direct (la latence automatique le fait quand elle est activée). « Revenir au direct » rejoint le direct d’un coup après un blocage. S’applique à la prochaine ouverture d’un live.';

  @override
  String get liveCatchUpSpeedUp => 'Accélérer';

  @override
  String get liveCatchUpJumpToLive => 'Revenir au direct';

  @override
  String get liveRewind => 'Revenir en arrière';

  @override
  String get liveRewindLive => 'Direct';

  @override
  String get liveRewindBackToLive => 'Revenir au direct';

  @override
  String liveRewindBehind({required String time}) {
    return '−$time';
  }

  @override
  String liveRewindBehindSemantics({required String time}) {
    return '$time de retard sur le direct';
  }

  @override
  String get liveRewindUnavailable =>
      'Impossible de revenir en arrière sur ce live.';

  @override
  String get liveRewindLiveChat => 'Chat en direct';

  @override
  String get settingsBufferProfile => 'Profil de mémoire tampon';

  @override
  String get settingsBufferProfileDetail =>
      '« Ultra » garde une mémoire tampon encore plus réduite pour baisser la latence, mais la lecture risque de s’interrompre plus souvent sur une connexion Internet faible. S’applique à la prochaine ouverture d’un live.';

  @override
  String get bufferProfileStandard => 'Standard';

  @override
  String get bufferProfileUltra => 'Ultra';

  @override
  String get playerConfigAuto => 'Auto';

  @override
  String get playerConfigJumpToLiveAuto => 'Revenir au direct + auto';

  @override
  String playerConfigUltraStalled({
    required String mode,
    required String buffer,
  }) {
    return '$mode · $buffer (blocages en « Ultra »)';
  }

  @override
  String get settingsPlayback => 'Lecture';

  @override
  String get settingsEnableVideo => 'Activer la vidéo';

  @override
  String get settingsHighestQuality => 'Qualité maximale par défaut';

  @override
  String get settingsFastRendering => 'Utiliser le rendu vidéo rapide';

  @override
  String get settingsFastRenderingDetail =>
      'Utilise une méthode de rendu WebView plus rapide. Désactivez cette option si l’application plante pendant que vous regardez un live.';

  @override
  String get settingsKeepAwake => 'Garder l’écran allumé';

  @override
  String get settingsKeepAwakeDetail =>
      'Empêche la mise en veille de l’écran tant qu’une chaîne est ouverte.';

  @override
  String get settingsBackgroundAudio => 'Audio en arrière-plan';

  @override
  String get settingsBackgroundAudioDetail =>
      'Poursuit la lecture d’un live quand vous quittez l’application ou éteignez l’écran, avec les commandes de lecture dans une notification.';

  @override
  String get settingsBackgroundAudioHeadphonesOnly =>
      'Uniquement avec un casque ou des écouteurs';

  @override
  String get settingsBackgroundAudioHeadphonesOnlyDetail =>
      'Met le live en pause quand vous quittez l’application sans casque ni écouteurs connectés.';

  @override
  String get settingsAutoPip => 'Picture-in-picture automatique';

  @override
  String get settingsAutoPipDetail =>
      'Garde une vidéo en cours de lecture dans une fenêtre flottante quand vous quittez l’application.';

  @override
  String get settingsMiniPlayerOnBack =>
      'Le bouton retour ouvre le mini-lecteur';

  @override
  String get settingsMiniPlayerOnBackDetail =>
      'Garde un live en lecture dans une petite fenêtre pendant que vous naviguez dans l’application.';

  @override
  String get settingsOverlay => 'Interface du lecteur';

  @override
  String get settingsCustomOverlay =>
      'Utiliser l’interface de lecteur personnalisée';

  @override
  String get settingsCustomOverlayDetail =>
      'Remplace l’interface web par défaut de Twitch par une version adaptée aux mobiles.';

  @override
  String get settingsToggleOverlay =>
      'Changer d’interface par un appui prolongé';

  @override
  String get settingsToggleOverlayDetail =>
      'Un appui prolongé sur le lecteur fait passer de l’interface de Twitch à l’interface personnalisée, et inversement.';

  @override
  String get settingsShowLatency => 'Afficher la latence';

  @override
  String get settingsShowLatencyDetail =>
      'Affiche la latence du live dans l’interface du lecteur. Avec le lecteur à faible latence, appuyez dessus pour afficher les statistiques vidéo en direct.';

  @override
  String get settingsLandscapeSwipes => 'Balayer la vidéo en paysage';

  @override
  String get settingsLandscapeSwipesDetail =>
      'Vers la gauche ou la droite : live suivant ou précédent de vos chaînes suivies. Vers le haut ou le bas : volume à droite de l’image, luminosité à gauche.';

  @override
  String get settingsVideosAndContent => 'Vidéos et contenu';

  @override
  String get settingsVodAutoplay => 'Lecture automatique des vidéos';

  @override
  String get settingsVodAutoplayDetail =>
      'Choisissez quand les vidéos se lancent automatiquement';

  @override
  String get vodAutoplayAlways => 'Données mobiles et Wi-Fi';

  @override
  String get vodAutoplayWifiOnly => 'Wi-Fi uniquement';

  @override
  String get vodAutoplayNever => 'Jamais';

  @override
  String get settingsWarnMature =>
      'Prévenir avant un contenu pour public averti';

  @override
  String get settingsWarnMatureDetail =>
      'Affiche un avertissement avant une chaîne classée pour un public averti.';

  @override
  String get settingsCaptions => 'Sous-titres';

  @override
  String get settingsClosedCaptions => 'Afficher les sous-titres';

  @override
  String get settingsClosedCaptionsDetail =>
      'Affiche les sous-titres sur les lives et les vidéos qui en proposent. S’il y a plusieurs pistes, choisissez-en une dans le menu du lecteur.';

  @override
  String get settingsCaptionSize => 'Taille des sous-titres';

  @override
  String get captionSizeSmall => 'Petite';

  @override
  String get captionSizeMedium => 'Moyenne';

  @override
  String get captionSizeLarge => 'Grande';

  @override
  String get captionSizeExtraLarge => 'Très grande';

  @override
  String get settingsCaptionBackground => 'Fond des sous-titres';

  @override
  String get captionBackgroundBlack => 'Noir';

  @override
  String get captionBackgroundTranslucent => 'Translucide';

  @override
  String get captionBackgroundNone => 'Aucun';

  @override
  String get settingsCaptionSample => 'Voici l’apparence des sous-titres.';

  @override
  String get webTokenTitle => 'Jeton web Twitch (2K)';

  @override
  String get webTokenExpired =>
      'Session Twitch expirée – reconnectez-vous pour retrouver la 2K';

  @override
  String get webTokenUnset =>
      'Non défini – connectez-vous pour le récupérer automatiquement';

  @override
  String get webTokenActive => 'Actif – récupéré automatiquement, 2K demandée';

  @override
  String get webTokenNotSet => 'Non défini';

  @override
  String get webTokenExplanation =>
      'Certains lives ne proposent leur qualité 2K (1440p HEVC) qu’aux spectateurs connectés. Ce jeton est normalement récupéré tout seul quand vous vous connectez, puis actualisé à chaque lancement : vous ne devriez jamais avoir à y toucher. Ne le saisissez à la main qu’en cas d’échec : collez la valeur du cookie « auth-token » de twitch.tv, copiée depuis un navigateur.';

  @override
  String get webTokenIsSet => 'Un jeton est défini.';

  @override
  String get webTokenNoneSet => 'Aucun jeton défini.';

  @override
  String get webTokenClear => 'Effacer';

  @override
  String get webTokenNewField => 'Nouvel auth-token';

  @override
  String get webTokenFieldHint => 'Collez pour remplacer – jamais affiché';

  @override
  String get webTokenReplace => 'Remplacer';

  @override
  String get webTokenSave => 'Enregistrer';

  @override
  String get settingsMessageSizing => 'Taille des messages';

  @override
  String get settingsChatPreview => 'Aperçu';

  @override
  String get settingsChatPreviewBadgeEmote =>
      'Aperçu des badges et des emotes.';

  @override
  String get settingsChatPreviewText => 'Bonjour ! Voici un aperçu du texte.';

  @override
  String get settingsChatPreviewSpacing =>
      'Et un autre, sans emote, pour l’espacement !';

  @override
  String get settingsBadgeScale => 'Échelle des badges';

  @override
  String get settingsEmoteScale => 'Échelle des emotes';

  @override
  String get settingsMessageScale => 'Échelle des messages';

  @override
  String settingsScaleValue({required double scale}) {
    final intl.NumberFormat scaleNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 2,
        );
    final String scaleString = scaleNumberFormat.format(scale);

    return '$scaleString ×';
  }

  @override
  String get settingsMessageSpacing => 'Espacement des messages';

  @override
  String settingsSpacingValue({required int pixels}) {
    return '$pixels px';
  }

  @override
  String get settingsFontSize => 'Taille de police';

  @override
  String get settingsMessageAppearance => 'Apparence des messages';

  @override
  String get settingsShowDeleted => 'Afficher les messages supprimés';

  @override
  String get settingsShowDeletedDetail =>
      'Rétablit le texte d’origine des messages supprimés.';

  @override
  String get settingsAnimateEmotes => 'Animer les emotes';

  @override
  String get settingsAnimateEmotesDetail =>
      'Si l’option est désactivée, seule la première image des emotes animées s’affiche dans le chat.';

  @override
  String get settingsAnimatedGifs => 'GIF animés';

  @override
  String get settingsAnimatedGifsDetail =>
      'Si l’option est désactivée, seule la première image des GIF envoyés dans le chat s’affiche.';

  @override
  String get settingsShowGifs => 'Afficher les GIF dans le chat';

  @override
  String get settingsShowGifsDetail =>
      'Si l’option est désactivée, le titre du GIF s’affiche à la place du GIF.';

  @override
  String get settingsLinkPreviews => 'Aperçu des clips et des vidéos';

  @override
  String get settingsLinkPreviewsDetail =>
      'Affiche une carte sous les messages qui contiennent un lien vers un clip ou une vidéo Twitch.';

  @override
  String get settingsModerationNotices =>
      'Afficher les exclusions temporaires et les bannissements';

  @override
  String get settingsModerationNoticesDetail =>
      'Ajoute une ligne quand un modérateur exclut temporairement ou bannit quelqu’un.';

  @override
  String get settingsMessageDividers => 'Afficher les séparateurs de messages';

  @override
  String get settingsTimestamps => 'Horodatage des messages';

  @override
  String get settingsUserCardTimes => 'Heures sur le profil';

  @override
  String get settingsUserCardTimesDetail =>
      'Affiche l’heure et la date de chaque message sur le profil d’un utilisateur.';

  @override
  String get settingsReadableNameColors => 'Couleurs de pseudo lisibles';

  @override
  String get settingsReadableNameColorsDetail =>
      'Éclaircit ou assombrit les couleurs de pseudo difficiles à lire sur le fond.';

  @override
  String get settingsReadableNameColorsLocked =>
      'Toujours activé tant que le contraste du chat est augmenté.';

  @override
  String get settingsIncreaseChatContrast => 'Augmenter le contraste du chat';

  @override
  String get settingsIncreaseChatContrastDetail =>
      'Renforce le contraste entre les couleurs de pseudo et le fond.';

  @override
  String get timestampDisabled => 'Désactivé';

  @override
  String get timestampTwelve => '12 heures';

  @override
  String get timestampTwentyFour => '24 heures';

  @override
  String get settingsDelayAndLatency => 'Délai et latence';

  @override
  String get settingsSyncDelay =>
      'Synchroniser le délai des messages avec la latence';

  @override
  String get settingsSyncDelayDetail =>
      'Retient chaque message le temps du retard de la vidéo sur le direct, pour que le chat corresponde à ce que vous voyez. Vos propres messages s’affichent immédiatement.';

  @override
  String get settingsChatDelayMargin => 'Marge du chat';

  @override
  String get settingsChatDelayMarginDetail =>
      'Retient le chat un peu plus longtemps que le retard de la vidéo, pour que les messages n’arrivent jamais avant le moment qu’ils commentent.';

  @override
  String get settingsMessageDelay => 'Délai des messages';

  @override
  String settingsMessageDelayValue({required int seconds}) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds secondes',
      one: '$seconds seconde',
    );
    return '$_temp0';
  }

  @override
  String get settingsMessageDelayDetail =>
      'Ajoute un délai avant l’affichage de chaque message dans le chat.';

  @override
  String get settingsMessageDelayDetailIos =>
      'Ajoute un délai avant l’affichage de chaque message dans le chat. Un délai de 15 secondes est recommandé sur iOS.';

  @override
  String get settingsLayout => 'Disposition';

  @override
  String get settingsEmoteButtonLeft => 'Placer le bouton des emotes à gauche';

  @override
  String get settingsEmoteButtonLeftDetail =>
      'Place le bouton du menu des emotes à gauche pour éviter les appuis accidentels.';

  @override
  String get settingsPersistTabs => 'Conserver les onglets du chat';

  @override
  String get settingsPersistTabsDetail =>
      'Les onglets de chat secondaires sont conservés quand vous changez de chaîne.';

  @override
  String get settingsPortraitChatHeight => 'Hauteur du chat en portrait';

  @override
  String get settingsPortraitChatHeightDetail =>
      'Vous pouvez aussi faire glisser la barre sous la vidéo.';

  @override
  String get portraitChatHeightLow => 'Basse';

  @override
  String get portraitChatHeightMedium => 'Moyenne';

  @override
  String get portraitChatHeightHigh => 'Haute';

  @override
  String get portraitChatHeightCustom => 'Personnalisée';

  @override
  String get settingsAlerts => 'Alertes';

  @override
  String get settingsFirstTimeChatters =>
      'Mettre en avant les premiers messages';

  @override
  String get settingsUserNotices => 'Afficher les événements';

  @override
  String get settingsUserNoticesDetail =>
      'Affiche les événements comme les abonnements et les réabonnements, les annonces et les raids.';

  @override
  String get settingsHideChatSystemMessages => 'Masquer les messages système';

  @override
  String get settingsHideChatSystemMessagesDetail =>
      'Masque les lignes de connexion au chat, de reconnexion et de bienvenue, et les annonces de Drops. Les erreurs restent affichées.';

  @override
  String get settingsCollapseGiftBombs => 'Regrouper les abonnements offerts';

  @override
  String get settingsCollapseGiftBombsDetail =>
      'Réduit à sa première ligne tout envoi d’au moins cinq abonnements offerts à la communauté ; appuyez sur « destinataires » pour voir qui en a reçu un.';

  @override
  String get settingsHideGiftSubNotices => 'Masquer les abonnements offerts';

  @override
  String get settingsHideGiftSubNoticesDetail =>
      'Les abonnements offerts, les cadeaux à la communauté et les abonnements bonus des sponsors ne s’affichent plus dans le chat.';

  @override
  String get settingsHideGiftCount => 'Masquer le total des cadeaux';

  @override
  String get settingsHideGiftCountDetail =>
      'N’affiche plus le nombre d’abonnements offerts par un spectateur sur la chaîne.';

  @override
  String get settingsShowHypeTrains => 'Afficher les Hype Trains';

  @override
  String get settingsShowHypeTrainsDetail =>
      'Affiche la progression, les niveaux et les récompenses du Hype Train au-dessus du chat.';

  @override
  String get settingsCommunityHighlights =>
      'Afficher les temps forts de la communauté';

  @override
  String get settingsCommunityHighlightsDetail =>
      'Affiche les sondages, les prédictions, les messages épinglés, les abonnements offerts à la communauté, les raids, les objectifs de la chaîne et votre réabonnement à partager au-dessus du chat.';

  @override
  String get settingsCelebrations => 'Afficher les célébrations';

  @override
  String get settingsCelebrationsDetail =>
      'Lance une animation sur la chaîne quand quelqu’un offre des abonnements.';

  @override
  String get settingsCelebrationsOnVideo => 'Célébrations sur la vidéo';

  @override
  String get settingsCelebrationsOnVideoDetail =>
      '« Complètes » : l’animation s’affiche par-dessus la vidéo. « Discrètes » : la vidéo reste dégagée et une ligne l’annonce dans le chat.';

  @override
  String get celebrationsFull => 'Complètes';

  @override
  String get celebrationsSubtle => 'Discrètes';

  @override
  String get settingsAutocomplete => 'Saisie automatique';

  @override
  String get settingsAutocompleteBar =>
      'Afficher la barre de saisie automatique';

  @override
  String get settingsAutocompleteBarDetail =>
      'Affiche une barre d’emotes et de mentions correspondantes pendant la saisie.';

  @override
  String get settingsLandscape => 'Mode paysage';

  @override
  String get settingsChatLeft => 'Placer le chat à gauche';

  @override
  String get settingsVerticalChat => 'Forcer le chat vertical';

  @override
  String get settingsVerticalChatDetail =>
      'Conçu pour les tablettes et les autres grands écrans.';

  @override
  String get settingsNotchSide => 'Occuper le côté de l’encoche';

  @override
  String get settingsNotchSideDetail =>
      'Occupe l’espace disponible autour de l’encoche sur les appareils qui en ont une.';

  @override
  String get notchSideNone => 'Aucun';

  @override
  String get notchSideLeft => 'Gauche';

  @override
  String get notchSideRight => 'Droite';

  @override
  String get notchSideBoth => 'Les deux';

  @override
  String get settingsOverlayOpacity => 'Opacité du chat superposé';

  @override
  String settingsOverlayOpacityValue({required int percent}) {
    return '$percent %';
  }

  @override
  String get settingsOverlayOpacityDetail =>
      'Règle l’opacité (la transparence) du chat superposé à la vidéo en plein écran.';

  @override
  String get settingsTapToCloseOverlay =>
      'Appuyer pour fermer le chat superposé';

  @override
  String get settingsTapToCloseOverlayDetail =>
      'Un appui sur une zone vide du chat superposé à la vidéo le masque.';

  @override
  String get settingsChatSwitching =>
      'Appuyer deux fois sur la vidéo en paysage';

  @override
  String get settingsChatSwitchingOverlay => 'Chat superposé à la vidéo';

  @override
  String get settingsChatSwitchingDetail =>
      'Un double appui sur la vidéo passe à la disposition suivante parmi celles activées ici. Gardez-en au moins deux.';

  @override
  String get settingsChatSwitchingColumn => 'Chat à côté de la vidéo';

  @override
  String get settingsChatSwitchingHidden => 'Sans chat';

  @override
  String get settingsFiltersGroup => 'Filtres du chat et mots-clés masqués';

  @override
  String get settingsFiltersOn => 'Activés';

  @override
  String get settingsFiltersOff => 'Désactivés';

  @override
  String get settingsWholeWords => 'Mots entiers uniquement';

  @override
  String get settingsWholeWordsDetail =>
      'Ne masque que les mots entiers, pas les parties de mots.';

  @override
  String get settingsEmotesAndBadges => 'Emotes et badges';

  @override
  String get settingsShowTwitchEmotes => 'Afficher les emotes Twitch';

  @override
  String get settingsShowTwitchBadges => 'Afficher les badges Twitch';

  @override
  String get settingsShow7tvEmotes => 'Afficher les emotes 7TV';

  @override
  String get settingsShowBttvEmotes => 'Afficher les emotes BTTV';

  @override
  String get settingsShowBttvBadges => 'Afficher les badges BTTV';

  @override
  String get settingsShowFfzEmotes => 'Afficher les emotes FFZ';

  @override
  String get settingsShowFfzBadges => 'Afficher les badges FFZ';

  @override
  String get settingsShow7tvBadges => 'Afficher les badges 7TV';

  @override
  String get settingsShow7tvPaints => 'Afficher les peintures de pseudo 7TV';

  @override
  String get settingsShow7tvPersonalEmotes =>
      'Afficher les emotes personnelles 7TV';

  @override
  String get settingsShowBttvPersonalEmotes =>
      'Afficher les emotes personnelles BTTV';

  @override
  String get settingsShowFfzRoomBadges =>
      'Afficher les badges FFZ de modérateur et de VIP de la chaîne';

  @override
  String get settingsShowEmoteChangeNotices =>
      'Annoncer les changements d’emotes dans le chat';

  @override
  String get settingsShowEmoteChangeNoticesSubtitle =>
      'Quand la chaîne ajoute, retire ou renomme une emote 7TV ou BTTV.';

  @override
  String get settingsRecentMessages => 'Messages récents';

  @override
  String get chatFiltersEnable => 'Activer le filtrage du chat';

  @override
  String get chatFiltersExplanation =>
      'Choisissez ce que vous souhaitez filtrer dans le chat, sur toutes les chaînes. Sur les chaînes que vous modérez, vous verrez toujours tous les messages.';

  @override
  String get chatFiltersGroup => 'Filtres';

  @override
  String get chatFilterDiscrimination => 'Discrimination';

  @override
  String get chatFilterDiscriminationDetail =>
      'Propos négatifs sur l’origine, le genre, l’orientation sexuelle ou d’autres caractéristiques';

  @override
  String get chatFilterSexual => 'Langage sexuellement explicite';

  @override
  String get chatFilterSexualDetail =>
      'Allusions à des actes sexuels, à du contenu sexuel ou à des parties du corps';

  @override
  String get chatFilterHarassment => 'Harcèlement';

  @override
  String get chatFilterHarassmentDetail =>
      'Propos agressifs ou de harcèlement sexuel envers d’autres personnes';

  @override
  String get chatFilterProfanity => 'Grossièretés';

  @override
  String get chatFilterProfanityDetail =>
      'Jurons, injures ou autres obscénités';

  @override
  String get chatFiltersNote =>
      'L’AutoMod de Twitch analyse chaque message du chat en direct et classe certains mots dans une catégorie ; seuls ces mots sont masqués, donc un message sans mot classé s’affiche toujours. Les mots masqués apparaissent sous forme d’étoiles : appuyez dessus pour voir le message. Le chat des anciennes diffusions n’est pas filtré.';

  @override
  String get mutedKeywordsTitle => 'Mots-clés masqués';

  @override
  String mutedKeywordsCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mots-clés',
      one: '$count mot-clé',
      zero: 'Aucun',
    );
    return '$_temp0';
  }

  @override
  String get mutedKeywordsHint => 'Mots-clés à masquer';

  @override
  String get mutedKeywordsAdd => 'Ajouter le mot-clé';

  @override
  String get mutedKeywordsEmpty => 'Aucun mot-clé masqué';

  @override
  String mutedKeywordsRemove({required String word}) {
    return 'Retirer « $word »';
  }

  @override
  String mutedKeywordsRemoved({required String word}) {
    return 'Mot-clé « $word » retiré';
  }

  @override
  String get commonUndo => 'Annuler';

  @override
  String get settingsChannelsYouFollow => 'Chaînes suivies';

  @override
  String get goLiveTitle => 'Notifications de live';

  @override
  String get goLiveAndroidOnly => 'Android uniquement.';

  @override
  String get goLiveLoggedOut =>
      'Connectez-vous pour recevoir une notification quand une chaîne que vous suivez lance un live.';

  @override
  String get goLiveBlocked =>
      'Les notifications sont bloquées pour cette application. Autorisez-les dans les paramètres du système.';

  @override
  String get goLiveOnDetail =>
      'Vérification toutes les 90 secondes quand ONSET est ouvert ou en lecture, et environ toutes les 15 minutes sinon, si le système le permet. Désactivez la cloche d’une chaîne depuis son menu.';

  @override
  String get goLiveOffDetail =>
      'Recevez une notification quand une chaîne que vous suivez lance un live.';

  @override
  String get goLiveLogInAgain =>
      'Reconnectez-vous pour recevoir les notifications de live.';

  @override
  String get goLiveReadFailed =>
      'Impossible de lire le réglage des notifications de live.';

  @override
  String get goLiveTurnOnFailed =>
      'Impossible d’activer les notifications de live.';

  @override
  String get goLiveTurnOffFailed =>
      'Impossible de désactiver les notifications de live.';

  @override
  String get notificationsAllowInSystem =>
      'Autorisez les notifications de cette application dans les paramètres du système.';

  @override
  String get notificationPermissionTitle => 'Autoriser les notifications ?';

  @override
  String get notificationPermissionMessage =>
      'ONSET peut vous prévenir quand une chaîne que vous suivez lance un live, quand quelqu’un vous mentionne dans le chat et quand commence un live pour lequel vous avez activé un rappel. Votre appareil vous demandera ensuite l’autorisation.';

  @override
  String get notificationPermissionNotNow => 'Plus tard';

  @override
  String get notificationPermissionContinue => 'Continuer';

  @override
  String get goLiveBellFailed => 'Impossible de modifier la cloche.';

  @override
  String get mentionTitle => 'Notifications de mention dans le chat';

  @override
  String get mentionLoggedOut =>
      'Connectez-vous pour recevoir une notification quand quelqu’un vous mentionne dans le chat.';

  @override
  String get mentionBlocked =>
      'Les notifications sont bloquées pour cette application.';

  @override
  String get mentionAllow => 'Autoriser';

  @override
  String get mentionDetail =>
      'Vous prévient quand quelqu’un vous mentionne dans le chat d’une chaîne que vous regardez, pendant qu’ONSET est en arrière-plan ou en Picture-in-picture.';

  @override
  String get settingsUpdates => 'Mises à jour';

  @override
  String get settingsReleaseNotes => 'Notes de version';

  @override
  String get settingsWhatsNew => 'Quoi de neuf après une mise à jour';

  @override
  String get settingsWhatsNewDetail =>
      'Ouvre une fois les notes de version au démarrage d’ONSET';

  @override
  String get settingsUpdateNotice => 'Quand une mise à jour est disponible';

  @override
  String get updateNoticeOffer => 'La proposer';

  @override
  String get updateNoticeBadge => 'Pastille sur Profil';

  @override
  String get updateNoticeOff => 'Ne pas vérifier';

  @override
  String get settingsUpdatesNote =>
      'ONSET recherche un build plus récent au démarrage et à chaque retour au premier plan, sauf si vous l’avez désactivé.';

  @override
  String get settingsStorage => 'Stockage et réinitialisation';

  @override
  String get settingsClearCache => 'Vider le cache des images';

  @override
  String get settingsCacheCleared => 'Cache des images vidé';

  @override
  String get settingsReset => 'Réinitialiser les paramètres';

  @override
  String get settingsResetTitle => 'Réinitialiser tous les paramètres';

  @override
  String get settingsResetMessage =>
      'Voulez-vous vraiment réinitialiser tous les paramètres ?';

  @override
  String get settingsResetConfirm => 'Réinitialiser';

  @override
  String get settingsResetDone => 'Tous les paramètres ont été réinitialisés';

  @override
  String get settingsPrivacy => 'Confidentialité';

  @override
  String get settingsCountDevice => 'Compter cet appareil';

  @override
  String get settingsCountDeviceDetail =>
      'Une fois par jour, ajoute un au nombre d’appareils qui utilisent ONSET, par pays et par version. Aucun compte ni identifiant n’est transmis.';

  @override
  String get settingsAbout => 'À propos';

  @override
  String get settingsSourceCode => 'Code source';

  @override
  String get settingsLicenses => 'Licences';

  @override
  String settingsLegalese({required String url}) {
    return 'ONSET est un logiciel libre distribué sous licence GNU AGPL-3.0-or-later, SANS AUCUNE GARANTIE. Code source : $url';
  }

  @override
  String get updatesUpToDate => 'ONSET est à jour';

  @override
  String get updatesPatchReady =>
      'Petite mise à jour prête. Fermez ONSET depuis les applications récentes, puis rouvrez-le.';

  @override
  String get updatesCheckFailed => 'Impossible de rechercher les mises à jour';

  @override
  String get updatesCheck => 'Rechercher des mises à jour';

  @override
  String updatesBuild({required int build}) {
    return 'Build $build';
  }

  @override
  String get updatesChecking => 'Recherche en cours';

  @override
  String get followedSortViewers => 'Spectateurs (décroissant)';

  @override
  String get followedSortRecent => 'Lancés récemment';

  @override
  String get followedSortName => 'Nom (A-Z)';

  @override
  String get followedSortCategory => 'Catégorie';

  @override
  String releaseKindAdded({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveautés',
      one: '$count nouveauté',
    );
    return '$_temp0';
  }

  @override
  String releaseKindImproved({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count améliorations',
      one: '$count amélioration',
    );
    return '$_temp0';
  }

  @override
  String releaseKindFixed({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count corrections',
      one: '$count correction',
    );
    return '$_temp0';
  }

  @override
  String releaseKindOther({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications',
      one: '$count modification',
    );
    return '$_temp0';
  }

  @override
  String get releaseNotesWhatsNew => 'QUOI DE NEUF';

  @override
  String releaseNotesWhatsNewIn({required String version}) {
    return 'QUOI DE NEUF DANS LA $version';
  }

  @override
  String releaseNotesUpdatedTo({required String version}) {
    return 'Version $version installée';
  }

  @override
  String releaseNotesWasOn({required String version}) {
    return 'Vous utilisiez la $version';
  }

  @override
  String releaseNotesWasOnSince({required String version}) {
    return 'Vous utilisiez la $version. Voici ce qui a changé depuis.';
  }

  @override
  String get releaseNotesOtherVersions => 'Autres versions';

  @override
  String get releaseNotesGotIt => 'J’ai compris';

  @override
  String get releaseNotesVersions => 'Versions';

  @override
  String get releaseNotesFootnote =>
      'Les notes de version s’ouvrent d’elles-mêmes après une mise à jour vers une nouvelle version.';

  @override
  String releaseNotesPoints({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points',
      one: '$count point',
    );
    return '$_temp0';
  }

  @override
  String get releaseNotesLatest => 'Dernière';

  @override
  String get releaseNotesLatestBadge => 'DERNIÈRE';

  @override
  String get releaseNotesNewer => 'Plus récente';

  @override
  String get releaseNotesOlder => 'Plus ancienne';

  @override
  String get releaseNotesEmpty => 'Aucune note de version pour l’instant';

  @override
  String get releaseNotesEmptyDetail =>
      'Les nouveautés de chaque version d’ONSET s’affichent ici, et cette page s’ouvre d’elle-même après une mise à jour.';

  @override
  String get updateAllowTitle => 'Autoriser les mises à jour';

  @override
  String get updateAllowMessage =>
      'Android vous demande d’autoriser ONSET à installer des applications. Activez « Autoriser cette source » sur l’écran suivant, puis revenez.';

  @override
  String get updateOpenSettings => 'Ouvrir les paramètres';

  @override
  String get updateNotAllowed =>
      'ONSET n’est pas autorisé à installer des mises à jour';

  @override
  String get updateCorrupted =>
      'Le fichier téléchargé est corrompu – réessayez';

  @override
  String get updateInstallFailed =>
      'Android n’a pas pu installer la mise à jour';

  @override
  String get updateDownloadFailed => 'Échec du téléchargement';

  @override
  String updateSize({required double megabytes}) {
    final intl.NumberFormat megabytesNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String megabytesString = megabytesNumberFormat.format(megabytes);

    return '$megabytesString Mo';
  }

  @override
  String get updateChecked => 'Empreinte SHA-256 vérifiée avant l’installation';

  @override
  String get updateAvailable => 'Mise à jour disponible';

  @override
  String get updateNow => 'Mettre à jour';

  @override
  String get updateLater => 'Plus tard';

  @override
  String get updateInstalling => 'Installation de la mise à jour';

  @override
  String get updateDownloading => 'Téléchargement de la mise à jour';

  @override
  String updateProgress({required double received, required double total}) {
    final intl.NumberFormat receivedNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String receivedString = receivedNumberFormat.format(received);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String totalString = totalNumberFormat.format(total);

    return '$receivedString / $totalString Mo';
  }

  @override
  String get updateTagline => 'Le Twitch à faible latence';

  @override
  String get updateStatInstalled => 'INSTALLÉ';

  @override
  String get updateStatNew => 'NOUVEAU';

  @override
  String get updateStatSize => 'TAILLE';

  @override
  String get updateStop => 'Arrêter le téléchargement';

  @override
  String updatePercent({required int percent}) {
    return '$percent %';
  }

  @override
  String get updatePill => 'Mise à jour';

  @override
  String streamPreviewSemantics({required String name}) {
    return '$name, aperçu du live';
  }

  @override
  String get streamEnlargeHint => 'agrandir';

  @override
  String streamViewers({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString spectateurs',
      one: '$countString spectateur',
    );
    return '$_temp0';
  }

  @override
  String streamViewersCompact({required int count}) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString spectateurs',
      one: '$countString spectateur',
    );
    return '$_temp0';
  }

  @override
  String streamWatching({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString spectateurs',
      one: '$countString spectateur',
    );
    return '$_temp0';
  }

  @override
  String streamWatchingShort({required int count, required String viewers}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$viewers spectateurs',
      one: '$viewers spectateur',
    );
    return '$_temp0';
  }

  @override
  String streamWatchStreakSemantics({required int value}) {
    return 'Série de visionnage : $value';
  }

  @override
  String streamStreak({required int value}) {
    return 'Série $value';
  }

  @override
  String get streamNoCategory => 'Aucune catégorie';

  @override
  String streamTagsSemantics({required String tags}) {
    return 'Tags : $tags';
  }

  @override
  String streamTagSemantics({required String tag}) {
    return 'Tag $tag';
  }

  @override
  String get streamWatch => 'Regarder';

  @override
  String get streamOffline => 'Hors ligne';

  @override
  String get streamWatchLatestBroadcast => 'Voir la dernière diffusion';

  @override
  String get streamEndedPlayingBroadcast =>
      'Le live est terminé. Lecture de son ancienne diffusion.';

  @override
  String streamLiveAgain({required String name}) {
    return '$name est de nouveau en direct.';
  }

  @override
  String streamFollowingForYears({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Suivie depuis $count ans',
      one: 'Suivie depuis $count an',
    );
    return '$_temp0';
  }

  @override
  String streamFollowingForMonths({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Suivie depuis $count mois',
      one: 'Suivie depuis $count mois',
    );
    return '$_temp0';
  }

  @override
  String streamFollowingForDays({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Suivie depuis $count jours',
      one: 'Suivie depuis $count jour',
    );
    return '$_temp0';
  }

  @override
  String streamFollowingForHours({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Suivie depuis $count heures',
      one: 'Suivie depuis $count heure',
    );
    return '$_temp0';
  }

  @override
  String streamFollowingForMinutes({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Suivie depuis $count minutes',
      one: 'Suivie depuis $count minute',
    );
    return '$_temp0';
  }

  @override
  String get followedCategoriesTitle => 'Catégories';

  @override
  String get apiErrorUnableToConnect => 'Impossible de joindre Twitch';

  @override
  String get apiErrorNetwork =>
      'Pas de connexion Internet. Vérifiez votre réseau.';

  @override
  String get apiErrorConnectionTimeout =>
      'Impossible de joindre Twitch à temps. Réessayez.';

  @override
  String get apiErrorSendTimeout => 'L’envoi a pris trop de temps. Réessayez.';

  @override
  String get apiErrorReceiveTimeout =>
      'Le serveur a mis trop de temps à répondre. Réessayez.';

  @override
  String get apiErrorCancelled => 'La requête a été annulée';

  @override
  String get apiErrorCertificate => 'Erreur de certificat de sécurité';

  @override
  String get apiErrorUnexpected => 'Une erreur inattendue est survenue';

  @override
  String get apiErrorBadRequest => 'Requête non valide';

  @override
  String get apiErrorUnauthorized => 'Connectez-vous pour continuer';

  @override
  String get apiErrorForbidden => 'Accès refusé. Autorisations insuffisantes';

  @override
  String get apiErrorNotFound => 'Contenu introuvable';

  @override
  String get apiErrorConflict => 'Le contenu a changé entre-temps. Actualisez';

  @override
  String get apiErrorInvalid => 'Données non valides';

  @override
  String get apiErrorRateLimited =>
      'Trop de requêtes. Patientez avant de réessayer';

  @override
  String get apiErrorServer => 'Erreur du serveur. Réessayez plus tard';

  @override
  String get apiErrorUnavailable => 'Service temporairement indisponible';

  @override
  String get apiErrorMaintenance =>
      'Service en maintenance. Réessayez plus tard';

  @override
  String get apiErrorServerTimeout => 'Le serveur ne répond pas. Réessayez';

  @override
  String apiErrorHttp({required int status}) {
    return 'Erreur HTTP $status';
  }

  @override
  String get apiErrorUserNotFound => 'Cet utilisateur n’existe pas';

  @override
  String get apiErrorChannelNotFound => 'Cette chaîne n’existe pas';

  @override
  String get apiErrorCategoryNotFound => 'Catégorie introuvable';

  @override
  String get apiErrorTokenProxyTimeout =>
      'Le serveur d’ONSET n’a pas répondu à temps';

  @override
  String get streamSortViewersHigh => 'Spectateurs (décroissant)';

  @override
  String get streamSortRecommended => 'Recommandés';

  @override
  String get streamSortViewersLow => 'Spectateurs (croissant)';

  @override
  String get streamSortRecent => 'Lancés récemment';

  @override
  String get streamSortTooltip => 'Trier les lives';

  @override
  String get followedSortTooltip => 'Trier les chaînes en direct';

  @override
  String streamSortedBy({required String sort}) {
    return 'Tri : $sort';
  }

  @override
  String get streamListTagUnavailable =>
      'Les lives de ce tag sont indisponibles pour le moment';

  @override
  String streamListSortFailed({
    required String sort,
    required String fallback,
  }) {
    return 'Twitch n’a pas pu trier par « $sort ». Le tri « $fallback » fonctionne toujours.';
  }

  @override
  String get streamListLoadFailed =>
      'Une erreur est survenue lors du chargement des lives';

  @override
  String get streamListPinnedFailed =>
      'Une erreur est survenue lors du chargement des lives épinglés';

  @override
  String get streamListOfflineFailed =>
      'Une erreur est survenue lors du chargement des chaînes hors ligne';

  @override
  String get streamListAllHidden =>
      'Tous les lives de cette liste portent une classification que vous masquez';

  @override
  String get streamListShowHidden => 'Les afficher';

  @override
  String get streamListEmptyFollowed => 'Aucune chaîne suivie en direct';

  @override
  String get streamListEmptyTop => 'Aucun live pour le moment';

  @override
  String get streamListEmptyLive => 'Aucun live en cours';

  @override
  String get streamListPinned => 'Épinglées';

  @override
  String get streamListAll => 'Toutes';

  @override
  String get streamListLiveNow => 'En direct';

  @override
  String streamListHiddenCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lives masqués par vos préférences de contenu',
      one: '$count live masqué par vos préférences de contenu',
    );
    return '$_temp0';
  }

  @override
  String get streamListShow => 'Afficher';

  @override
  String get followedVideosTitle => 'Vidéos des chaînes suivies';

  @override
  String get contentWarningTitle => 'Un instant…';

  @override
  String get contentWarningAudience =>
      'Ce contenu est destiné à certains publics.';

  @override
  String contentWarningAudienceOf({required String name}) {
    return 'Le contenu de la chaîne $name est destiné à certains publics.';
  }

  @override
  String contentWarningMayContain({required String labels}) {
    return 'Il peut contenir : $labels';
  }

  @override
  String get contentWarningStart => 'Commencer à regarder';

  @override
  String get contentWarningBack => 'Retour';

  @override
  String audienceLabelMature({required String labels}) {
    return 'Pour certains publics : $labels';
  }

  @override
  String get audienceLabelPaidPromotion => 'Inclut une promotion rémunérée';

  @override
  String get audienceLabelHide => 'Masquer les mentions';

  @override
  String liveFeedHidden({required String name}) {
    return 'Vous ne verrez plus $name dans l’onglet En direct.';
  }

  @override
  String get liveFeedUndo => 'Annuler';

  @override
  String get liveFeedAllCategories => 'Toutes';

  @override
  String get liveFeedPreviewUnavailable => 'Aperçu indisponible';

  @override
  String get liveFeedContentWarningSemantics =>
      'Avertissement de contenu. Lire l’aperçu';

  @override
  String get liveFeedContentWarning =>
      'Avertissement de contenu · Lire l’aperçu';

  @override
  String get liveFeedPlayPreview => 'Lire l’aperçu';

  @override
  String get liveFeedUnmute => 'Réactiver le son';

  @override
  String get liveFeedMute => 'Couper le son';

  @override
  String get liveFeedSoundOn => 'Son activé';

  @override
  String get liveFeedMuted => 'Son coupé';

  @override
  String get liveFeedWatchWithChat => 'Regarder avec le chat';

  @override
  String liveFeedFollowOnTwitch({required String name}) {
    return 'Suivre $name sur Twitch';
  }

  @override
  String get liveFeedFollow => 'Suivre';

  @override
  String liveFeedPreviewSemantics({required String name}) {
    return '$name, aperçu du live. Ouvre la chaîne';
  }

  @override
  String get liveFeedChannelActions => 'Actions sur la chaîne';

  @override
  String get liveFeedNotInterested => 'Ça ne m’intéresse pas';

  @override
  String get liveFeedShare => 'Partager';

  @override
  String get liveFeedSwipeHint => 'BALAYEZ POUR PASSER AU LIVE SUIVANT';

  @override
  String get liveFeedUpNext => 'À SUIVRE';

  @override
  String get liveFeedUpNextHelp =>
      'Balayez l’aperçu vers le haut ou appuyez sur un live de la liste. Les aperçus démarrent toujours sans son.';

  @override
  String get liveFeedLoadingMore => 'Chargement d’autres chaînes en direct';

  @override
  String get liveFeedEnd =>
      'Vous avez fait le tour des chaînes en direct pour le moment';

  @override
  String get liveFeedBackToFirst => 'Revenir au début';

  @override
  String get commonSeeAll => 'Tout voir';

  @override
  String get searchTabTop => 'Tout';

  @override
  String get searchTabChannels => 'Chaînes';

  @override
  String get searchTabCategories => 'Catégories';

  @override
  String get searchTabVideos => 'Vidéos';

  @override
  String get searchClear => 'Effacer';

  @override
  String get searchHint => 'Rechercher';

  @override
  String searchSeeAllSemantics({required String section}) {
    return 'Tout voir : $section';
  }

  @override
  String get searchHistory => 'Historique';

  @override
  String searchRemoveFromHistory({required String query}) {
    return 'Retirer « $query » de l’historique';
  }

  @override
  String get searchNoHistory => 'Aucune recherche récente';

  @override
  String get searchCategoriesFailed => 'Impossible de charger les catégories';

  @override
  String get searchCategoriesUnavailable =>
      'Impossible d’obtenir les catégories';

  @override
  String get searchNoCategories => 'Aucune catégorie correspondante';

  @override
  String get searchChannelNotFound => 'Chaîne introuvable';

  @override
  String get searchChannelsFailed => 'Impossible de charger les chaînes';

  @override
  String searchGoToChannel({required String query}) {
    return 'Aller à la chaîne « $query »';
  }

  @override
  String get searchVideosFailed => 'Impossible de charger les vidéos';

  @override
  String get searchNoResults => 'Aucun résultat';

  @override
  String browseLiveChannels({required String where}) {
    return 'Chaînes en direct $where';
  }

  @override
  String get browseAcrossTwitch => 'sur tout Twitch';

  @override
  String get categoriesEmpty => 'Aucune catégorie pour le moment';

  @override
  String get categoriesLoadFailed =>
      'Une erreur est survenue lors du chargement des catégories';

  @override
  String get categoriesRailTitle => 'Catégories';

  @override
  String get categoriesRailNote => 'Les plus regardées d’abord';

  @override
  String get categorySectionLive => 'En direct';

  @override
  String get categorySectionVideos => 'Vidéos';

  @override
  String get categorySectionClips => 'Clips';

  @override
  String get categoryNoVideos => 'Aucune vidéo dans cette catégorie';

  @override
  String get categoryEyebrow => 'CATÉGORIE';

  @override
  String get categoryFollowOnTwitch => 'Suivre sur Twitch';

  @override
  String get followedVideosToday => 'Aujourd’hui';

  @override
  String get followedVideosYesterday => 'Hier';

  @override
  String get followedVideosThisWeek => 'Cette semaine';

  @override
  String get followedVideosOlder => 'Plus anciennes';

  @override
  String get followedVideosEmpty => 'Aucune vidéo récente';

  @override
  String get followedVideosSubtitle =>
      'Les dernières vidéos des chaînes que vous suivez';

  @override
  String get followedVideosRefresh => 'Actualiser';

  @override
  String get followedVideosLoadFailed =>
      'Une erreur est survenue lors du chargement des vidéos';

  @override
  String get continueWatchingTitle => 'Continuer à regarder';

  @override
  String get continueWatchingRemove => 'Retirer de « Continuer à regarder »';

  @override
  String get continueWatchingRemoved => 'Retirée de « Continuer à regarder »';

  @override
  String continueWatchingResumeAt({required String time}) {
    return 'Reprendre à $time';
  }

  @override
  String get continueWatchingEmpty => 'Rien à reprendre';

  @override
  String get savedToday => 'aujourd’hui';

  @override
  String get savedYesterday => 'hier';

  @override
  String savedDaysAgo({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count jours',
      one: 'il y a $count jour',
    );
    return '$_temp0';
  }

  @override
  String savedWeeksAgo({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count sem.',
      one: 'il y a $count sem.',
    );
    return '$_temp0';
  }

  @override
  String savedMonthsAgo({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count mois',
      one: 'il y a $count mois',
    );
    return '$_temp0';
  }

  @override
  String get timeAgoJustNow => 'À l’instant';

  @override
  String timeAgoMinutes({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count minutes',
      one: 'Il y a $count minute',
    );
    return '$_temp0';
  }

  @override
  String timeAgoHours({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count heures',
      one: 'Il y a $count heure',
    );
    return '$_temp0';
  }

  @override
  String get timeAgoYesterday => 'Hier';

  @override
  String timeAgoDays({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count jours',
      one: 'Il y a $count jour',
    );
    return '$_temp0';
  }

  @override
  String timeAgoWeeks({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count semaines',
      one: 'Il y a $count semaine',
    );
    return '$_temp0';
  }

  @override
  String timeAgoMonths({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count mois',
      one: 'Il y a $count mois',
    );
    return '$_temp0';
  }

  @override
  String timeAgoYears({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count ans',
      one: 'Il y a $count an',
    );
    return '$_temp0';
  }

  @override
  String videoViews({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString vues',
      one: '$countString vue',
    );
    return '$_temp0';
  }

  @override
  String videoViewsCompact({required int count}) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString vues',
      one: '$countString vue',
    );
    return '$_temp0';
  }

  @override
  String videoViewsShort({required int count, required String views}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$views vues',
      one: '$views vue',
    );
    return '$_temp0';
  }

  @override
  String get clipUntitled => 'Clip sans titre';

  @override
  String get clipsPlayerSemantics =>
      'Lecteur de clip. Appuyez deux fois pour lire ou mettre en pause';

  @override
  String get clipsCannotPlay => 'Impossible de lire ce clip ici';

  @override
  String get clipsLoadingMore => 'Chargement d’autres clips pour vous';

  @override
  String get clipsLoadFailed => 'Impossible de charger les clips';

  @override
  String get clipsEmpty => 'Aucun clip pour le moment';

  @override
  String get clipsOpen => 'Ouvrir le clip';

  @override
  String clipsNextSemantics({required String channel, required String title}) {
    return 'Clip suivant, $channel, $title';
  }

  @override
  String get clipsNext => 'SUIVANT';

  @override
  String get clipsSwipeHint => 'Balayez pour passer au clip suivant';

  @override
  String get clipsLoadMoreFailed => 'Impossible de charger d’autres clips';

  @override
  String get clipsEnd =>
      'C’est tout pour le moment ! Découvrez d’autres clips des lives précédents';

  @override
  String get clipsUpNext => 'À suivre dans Clips';

  @override
  String get clipsUpNextHelp => 'Balayez la vidéo ou choisissez un clip';

  @override
  String clipOpenChannel({required String channel}) {
    return 'Ouvrir $channel';
  }

  @override
  String clipOpenChannelClippedBy({
    required String channel,
    required String curator,
  }) {
    return 'Ouvrir $channel, clip créé par $curator';
  }

  @override
  String clipClippedBy({required String curator}) {
    return 'Créé par $curator';
  }

  @override
  String get clipWatchFullVideo => 'Regarder la vidéo complète';

  @override
  String get clipCopyLink => 'Copier le lien';

  @override
  String get clipShare => 'Partager';

  @override
  String clipsShowingTop({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voici les $count premiers clips',
      one: 'Voici le premier clip',
    );
    return '$_temp0';
  }

  @override
  String get clipsCategoryNotFound => 'Catégorie introuvable';

  @override
  String get clipsChannelNotFound => 'Chaîne introuvable';

  @override
  String get clipsListFailed => 'Impossible de charger les clips';

  @override
  String clipsMoreFrom({required String channel}) {
    return 'Autres clips de la chaîne $channel';
  }

  @override
  String get clipLinkCopied => 'Lien copié';

  @override
  String get clipCopyClipLink => 'Copier le lien du clip';

  @override
  String get clipDetailsFailed => 'Impossible de charger les détails du clip';

  @override
  String get clipSyncedToClip => 'synchronisé avec le clip';

  @override
  String get clipNoRecordedChat => 'Ce clip n’a pas de chat enregistré.';

  @override
  String playbackSubscriberOnly({required String subject}) {
    String _temp0 = intl.Intl.selectLogic(subject, {
      'clip': 'Ce clip est réservé aux abonnés.',
      'other': 'Cette vidéo est réservée aux abonnés.',
    });
    return '$_temp0';
  }

  @override
  String playbackProxy({required String subject}) {
    String _temp0 = intl.Intl.selectLogic(subject, {
      'clip': 'Twitch bloque ce clip tant qu’un VPN ou un proxy est utilisé',
      'other':
          'Twitch bloque cette vidéo tant qu’un VPN ou un proxy est utilisé',
    });
    return '$_temp0';
  }

  @override
  String playbackWifiRequired({required String subject}) {
    String _temp0 = intl.Intl.selectLogic(subject, {
      'clip': 'Connectez-vous à un réseau Wi-Fi pour regarder ce clip',
      'other': 'Connectez-vous à un réseau Wi-Fi pour regarder cette vidéo',
    });
    return '$_temp0';
  }

  @override
  String playbackUnsupportedDevice({required String subject}) {
    String _temp0 = intl.Intl.selectLogic(subject, {
      'clip': 'Votre appareil ne peut pas lire ce clip',
      'other': 'Votre appareil ne peut pas lire cette vidéo',
    });
    return '$_temp0';
  }

  @override
  String playbackGeoBlocked({required String subject}) {
    String _temp0 = intl.Intl.selectLogic(subject, {
      'clip': 'Ce clip n’est pas disponible dans votre région',
      'other': 'Cette vidéo n’est pas disponible dans votre région',
    });
    return '$_temp0';
  }

  @override
  String playbackNotFound({required String subject}) {
    String _temp0 = intl.Intl.selectLogic(subject, {
      'clip': 'Ce clip n’est plus disponible',
      'other': 'Cette vidéo n’est plus disponible',
    });
    return '$_temp0';
  }

  @override
  String playbackFailed({required String subject}) {
    String _temp0 = intl.Intl.selectLogic(subject, {
      'clip': 'Impossible de lire ce clip',
      'other': 'Impossible de lire cette vidéo',
    });
    return '$_temp0';
  }

  @override
  String get playbackSubscribeDetail =>
      'Abonnez-vous pour regarder et soutenir cette chaîne.';

  @override
  String get clipPeriodLastDay => '24 heures';

  @override
  String get clipPeriodLastWeek => '7 jours';

  @override
  String get clipPeriodLastMonth => '30 jours';

  @override
  String get clipPeriodAllTime => 'Depuis toujours';

  @override
  String get clipSortTop => 'Les plus vus';

  @override
  String get clipSortTrending => 'Tendances';

  @override
  String get profileTabHome => 'Accueil';

  @override
  String get profileTabVideos => 'Vidéos';

  @override
  String get profileTabClips => 'Clips';

  @override
  String get profileTabSchedule => 'Planning';

  @override
  String get profileTabAbout => 'À propos';

  @override
  String get profileRefreshFailed => 'Impossible d’actualiser cette chaîne';

  @override
  String get profileOpenFailed =>
      'Impossible d’ouvrir cette chaîne. Vérifiez votre connexion Internet.';

  @override
  String get profileShare => 'Partager';

  @override
  String get profileMore => 'Plus d’options';

  @override
  String get profileLoadFailed =>
      'Impossible de charger le profil de cette chaîne';

  @override
  String get profileNoDetails => 'Aucun détail';

  @override
  String get profileScheduleFailed => 'Impossible de charger le planning';

  @override
  String get profileNotFound => 'Chaîne introuvable';

  @override
  String profileFollowers({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString followers',
      one: '$countString follower',
    );
    return '$_temp0';
  }

  @override
  String profileFollowersShort({
    required int count,
    required String followers,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$followers followers',
      one: '$followers follower',
    );
    return '$_temp0';
  }

  @override
  String profileJoined({required DateTime date}) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMM(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Membre depuis $dateString';
  }

  @override
  String get profilePartner => 'Partenaire';

  @override
  String get profileAffiliate => 'Affilié';

  @override
  String profileAboutTitle({required String name}) {
    return 'À propos de la chaîne $name';
  }

  @override
  String get profileNoBio => 'Aucune bio pour l’instant.';

  @override
  String get profilePanelImage => 'Image du panneau';

  @override
  String get profileWatchLive => 'Regarder le live';

  @override
  String get profileChat => 'Chat';

  @override
  String profileNextStreamAt({required String time}) {
    return 'Prochain live · $time';
  }

  @override
  String get profileComingUp => 'À venir';

  @override
  String get profileRecentBroadcasts => 'Diffusions récentes';

  @override
  String get profilePopularClips => 'Clips populaires';

  @override
  String get recapsTitle => 'Récaps de live';

  @override
  String get recapLabel => 'Récap';

  @override
  String get recapUntitled => 'Récap sans titre';

  @override
  String recapClipCount({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString clips',
      one: '$countString clip',
    );
    return '$_temp0';
  }

  @override
  String recapOpen({required String title, required String details}) {
    return 'Regarder le récap $title, $details';
  }

  @override
  String get recapReport => 'Signaler';

  @override
  String get recapUnavailable => 'Ce récap n’est plus disponible.';

  @override
  String get profileThumbnail => 'Miniature';

  @override
  String get videoUntitled => 'Sans titre';

  @override
  String get profileRecording => 'En cours';

  @override
  String get profileWatched => 'Regardée';

  @override
  String get profileSubscribersOnly => 'Réservé aux abonnés';

  @override
  String profileLastLive({required String when}) {
    return 'Dernier live $when';
  }

  @override
  String get profileRerun => 'Rediffusion';

  @override
  String get profileRerunBadge => 'REDIFF';

  @override
  String get profileLive => 'En direct';

  @override
  String get profileReminderSet => 'Rappel activé';

  @override
  String get profileRemindMe => 'Me le rappeler';

  @override
  String get startsNow => 'imminent';

  @override
  String startsInMinutes({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count minutes',
      one: 'dans $count minute',
    );
    return '$_temp0';
  }

  @override
  String startsInHours({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count heures',
      one: 'dans $count heure',
    );
    return '$_temp0';
  }

  @override
  String startsInDays({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count jours',
      one: 'dans $count jour',
    );
    return '$_temp0';
  }

  @override
  String get profileReminderRefused =>
      'Autorisez les notifications de cette application dans les paramètres du système.';

  @override
  String get profileReminderFailed => 'Impossible de programmer le rappel.';

  @override
  String get profileStreamUntitled => 'Live sans titre';

  @override
  String get profileNoSchedule => 'Aucun live prévu';

  @override
  String profileNextStreamIn({required String when, required String time}) {
    return 'Prochain live $when · $time';
  }

  @override
  String get profileCancelled => 'Annulé';

  @override
  String get profilePastBroadcasts => 'Anciennes diffusions';

  @override
  String get profileNoPastBroadcasts => 'Aucune ancienne diffusion';

  @override
  String get profileHighlights => 'Temps forts';

  @override
  String get profileNoHighlights => 'Aucun temps fort';

  @override
  String get profileUploads => 'Mises en ligne';

  @override
  String get profileNoUploads => 'Aucune mise en ligne';

  @override
  String get videosListFailed => 'Impossible de charger les vidéos';

  @override
  String videosShowingMostViewed({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voici les $count vidéos les plus vues',
      one: 'Voici la vidéo la plus vue',
    );
    return '$_temp0';
  }

  @override
  String videosShowingMostRecent({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voici les $count vidéos les plus récentes',
      one: 'Voici la vidéo la plus récente',
    );
    return '$_temp0';
  }

  @override
  String get videoProcessing => 'En traitement';

  @override
  String get videoUntitledBroadcast => 'Diffusion sans titre';

  @override
  String get activityTitle => 'Activité';

  @override
  String get activityNote =>
      'Les notifications envoyées par ONSET sur cet appareil.';

  @override
  String get activityRemove => 'Supprimer la notification';

  @override
  String get activityEmpty => 'Parfait ! Vous êtes à jour';

  @override
  String get activityEmptyDetail =>
      'Revenez bientôt pour voir les alertes qui vous concernent et celles des chaînes que vous suivez.';

  @override
  String get activityMostRecent => 'Récentes';

  @override
  String get activityEarlier => 'Plus anciennes';

  @override
  String get activityMarkAllRead => 'Tout marquer comme lu';

  @override
  String get activityOptions => 'Options';

  @override
  String get activityUnread => 'Non lue';

  @override
  String get activityNoWhispers =>
      'Aucun chuchotement pour l’instant. Ceux que vous recevez quand l’application est ouverte s’affichent ici.';

  @override
  String get activityKindLive => 'En direct';

  @override
  String get activityKindMention => 'Mentions dans le chat';

  @override
  String get activityKindReminder => 'Événements';

  @override
  String get whispersTitle => 'Chuchotements';

  @override
  String whispersUnreadCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count non lus',
      one: '$count non lu',
    );
    return '$_temp0';
  }

  @override
  String get whispersAllRead => 'Tout est lu';

  @override
  String get whispersChoose => 'Choisissez une conversation';

  @override
  String get whispersEmpty => 'Aucun chuchotement pour l’instant';

  @override
  String get whispersEmptyDetail =>
      'Les chuchotements reçus pendant que l’application est ouverte s’affichent ici.';

  @override
  String get whisperSessionNote =>
      'Twitch ne conserve aucun historique que l’application puisse afficher : seuls les chuchotements de cette session apparaissent ici.';

  @override
  String whisperHint({required String name}) {
    return 'Chuchoter à $name';
  }

  @override
  String get whisperSend => 'Envoyer';

  @override
  String get whisperYou => 'Vous';

  @override
  String get whisperOpen => 'Ouvrir';

  @override
  String get whisperStatusRefused =>
      'Twitch refuse d’envoyer vos chuchotements à cette application. Déconnectez-vous puis reconnectez-vous pour les autoriser.';

  @override
  String get whisperStatusInterrupted =>
      'Reconnexion… les chuchotements reviendront bientôt.';

  @override
  String get whisperStatusUnavailable =>
      'Twitch n’envoie pas de chuchotements à cette application pour le moment. Une nouvelle tentative aura lieu à votre retour dans l’application.';

  @override
  String get whisperStatusOff =>
      'Connectez-vous pour recevoir des chuchotements.';

  @override
  String get playerBack10 => 'Reculer de 10 secondes';

  @override
  String get playerForward10 => 'Avancer de 10 secondes';

  @override
  String get playerChangeChatLayout => 'Changer la disposition du chat';

  @override
  String get playerHideChatOverlay => 'Masquer le chat superposé';

  @override
  String get playerShowChatOverlay => 'Afficher le chat superposé';

  @override
  String get overlayChatMove => 'Déplacer le chat';

  @override
  String get overlayChatResize => 'Redimensionner le chat';

  @override
  String get followedDrawerTitle => 'Chaînes suivies';

  @override
  String get followedDrawerLive => 'En direct';

  @override
  String get followedDrawerEmpty => 'Vous ne suivez encore aucune chaîne.';

  @override
  String get followedDrawerFailed =>
      'Impossible de charger vos chaînes suivies.';

  @override
  String get playerStopLooping => 'Ne plus lire en boucle';

  @override
  String get playerLoop => 'Lire en boucle';

  @override
  String get playerSettings => 'Paramètres';

  @override
  String get vodLockScreen => 'Verrouiller l’écran';

  @override
  String get vodUnlockScreen => 'Déverrouiller l’écran';

  @override
  String get playerReplay => 'Revoir';

  @override
  String get playerPlay => 'Lire';

  @override
  String get playerPause => 'Mettre en pause';

  @override
  String playerElapsed({required String elapsed, required String total}) {
    return 'Temps écoulé : $elapsed sur $total';
  }

  @override
  String get playerPictureInPicture => 'Picture-in-picture';

  @override
  String get playerFitScreen => 'Adapter à l’écran';

  @override
  String get playerFillScreen => 'Remplir l’écran';

  @override
  String get playerExitFullScreen => 'Quitter le plein écran';

  @override
  String get playerFullScreen => 'Plein écran';

  @override
  String get playerSpeed => 'Vitesse de lecture';

  @override
  String get playerQuality => 'Qualité';

  @override
  String get playerVolume => 'Volume';

  @override
  String get playerCaptions => 'Sous-titres';

  @override
  String get playerCaptionsDetail => 'Si la vidéo en propose';

  @override
  String get playerSpeedNormal => 'Normale';

  @override
  String get playerSemantics => 'Lecteur vidéo';

  @override
  String get playerHideControls => 'masquer les commandes';

  @override
  String get playerShowControls => 'afficher les commandes';

  @override
  String get channelFollow => 'Suivre';

  @override
  String get channelFollowing => 'Suivie';

  @override
  String channelFollowTooltip({required String name}) {
    return 'Suivre $name';
  }

  @override
  String channelFollowingTooltip({required String name}) {
    return 'Vous suivez $name';
  }

  @override
  String followDone({required String name}) {
    return 'Vous suivez désormais $name.';
  }

  @override
  String unfollowDone({required String name}) {
    return 'Vous ne suivez plus $name.';
  }

  @override
  String followError({required String status}) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'tooManyFollows':
          'Vous suivez trop de chaînes. Ne suivez plus l’une d’elles, puis réessayez.',
      'unverifiedEmail':
          'Vérifiez votre adresse e-mail sur Twitch pour suivre.',
      'unverifiedPhone':
          'Vérifiez votre numéro de téléphone sur Twitch pour suivre.',
      'unverifiedPhoneAndEmail':
          'Vérifiez votre adresse e-mail et votre numéro de téléphone sur Twitch pour suivre.',
      'forbidden': 'Twitch n’autorise pas ce suivi.',
      'refused': 'Twitch a refusé ce suivi.',
      'noWebSession':
          'ONSET n’est pas connecté à votre session web Twitch. Connectez-vous pour la relier.',
      'signedOut':
          'Twitch a refusé la session web d’ONSET. Reconnectez-vous pour la rétablir.',
      'needsTvSession':
          'Le contrôle anti-robot de Twitch a refusé ce suivi. Connectez une session Twitch pour suivre depuis ONSET.',
      'tvSessionExpired':
          'Votre session Twitch a expiré. Reconnectez-la, puis réessayez.',
      'integrityRefused':
          'Twitch a refusé ce suivi avec l’erreur « failed integrity check ». Réessayez dans quelques minutes.',
      'gqlError': 'Twitch a répondu par une erreur. Réessayez.',
      'other': 'Impossible de joindre Twitch. Réessayez.',
    });
    return '$_temp0';
  }

  @override
  String get followSignInNeeded =>
      'Connectez-vous à ONSET pour suivre des chaînes et des catégories.';

  @override
  String get followLogInAction => 'Se connecter';

  @override
  String get twitchTvSessionTitle => 'Session Twitch';

  @override
  String get twitchTvSessionDetail =>
      'Suivre, récupérer des points et faire des prédictions sans contrôle anti-robot.';

  @override
  String twitchTvSessionState({required String state}) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'connected': 'Connectée',
      'expired': 'Expirée',
      'other': 'Non connectée',
    });
    return '$_temp0';
  }

  @override
  String get twitchTvDisconnectTitle => 'Déconnecter la session Twitch ?';

  @override
  String get twitchTvDisconnectBody =>
      'Les suivis, la récupération de points, les prédictions et les autres actions sur le compte risquent de ne plus fonctionner tant que vous ne la reconnectez pas.';

  @override
  String get twitchTvDisconnect => 'Déconnecter';

  @override
  String get twitchTvConnectTitle => 'Connecter votre session Twitch';

  @override
  String get twitchTvConnectBody =>
      'Ouvrez la page d’activation, vérifiez qu’elle affiche le code ci-dessous, puis autorisez l’accès avec le compte Twitch que vous utilisez dans ONSET.';

  @override
  String get twitchTvConnectCodeLabel => 'Votre code';

  @override
  String get twitchTvConnectCopy => 'Copier le code';

  @override
  String get twitchTvConnectCopied => 'Code copié.';

  @override
  String get twitchTvConnectOpen => 'Ouvrir la page d’activation';

  @override
  String get twitchTvConnectRequesting =>
      'Obtention d’un code auprès de Twitch…';

  @override
  String get twitchTvConnectWaiting =>
      'En attente de votre autorisation sur Twitch…';

  @override
  String twitchTvConnectResult({required String status}) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'connected':
          'Session Twitch connectée. Les actions sur le compte passent désormais par elle.',
      'expired': 'Ce code a expiré. Demandez-en un nouveau pour réessayer.',
      'denied': 'La demande a été refusée sur Twitch.',
      'wrongAccount':
          'Vous avez autorisé un autre compte Twitch. Utilisez le compte connecté à ONSET.',
      'other': 'Impossible de joindre Twitch. Réessayez.',
    });
    return '$_temp0';
  }

  @override
  String get twitchTvConnectNewCode => 'Obtenir un nouveau code';

  @override
  String get twitchTvConnectAction => 'Connecter';

  @override
  String get twitchTvPromptTitle => 'Connecter une session Twitch ?';

  @override
  String get twitchTvPromptBody =>
      'Le contrôle anti-robot de Twitch a refusé cette action. Avec une session Twitch, ONSET peut suivre, récupérer des points et faire des prédictions sans passer par ce contrôle.';

  @override
  String get twitchTvPromptLater => 'Plus tard';

  @override
  String get twitchTvLoginOfferBody =>
      'Avec une session Twitch, ONSET peut suivre, récupérer des points, ouvrir des coffres et faire des prédictions sans passer par le contrôle anti-robot de Twitch. Il suffit d’un code fourni par Twitch.';

  @override
  String unfollowConfirmTitle({required String name}) {
    return 'Ne plus suivre $name ?';
  }

  @override
  String get unfollowConfirmBody =>
      'Cela modifie ce que suit votre compte Twitch.';

  @override
  String get unfollowAction => 'Ne plus suivre';

  @override
  String followConfirmTitle({required String name}) {
    return 'Suivre $name ?';
  }

  @override
  String get followDeepLinkBody =>
      'Un lien demande à ONSET de suivre cette chaîne avec votre compte Twitch.';

  @override
  String get reportOpenOnTwitchAction => 'Ouvrir twitch.tv';

  @override
  String followSuggestionsTitle({required String name}) {
    return 'Vous suivez $name';
  }

  @override
  String get followSuggestionsSubtitle =>
      'Aussi en direct dans la même catégorie';

  @override
  String get followAll => 'Tout suivre';

  @override
  String followAllConfirmTitle({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Suivre ces $count chaînes ?',
      one: 'Suivre cette chaîne ?',
    );
    return '$_temp0';
  }

  @override
  String get followAllConfirmBody =>
      'Chacune est ajoutée aux chaînes suivies de votre compte Twitch.';

  @override
  String followAllDone({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous suivez désormais $count chaînes de plus.',
      one: 'Vous suivez désormais $count chaîne de plus.',
    );
    return '$_temp0';
  }

  @override
  String followAllStopped({
    required int done,
    required String name,
    required String reason,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: 'Vous avez suivi $done chaînes, mais le suivi de $name a échoué.',
      one: 'Vous avez suivi $done chaîne, mais le suivi de $name a échoué.',
      zero: 'Le suivi de $name a échoué.',
    );
    return '$_temp0 $reason';
  }

  @override
  String followCalloutLine({required String name}) {
    return 'Le live vous plaît ? Suivez $name pour savoir quand la chaîne lance un live.';
  }

  @override
  String get chatSyncTitle => 'Compte Twitch';

  @override
  String get chatSyncInSync =>
      'Les emotes animées, les GIF et les couleurs lisibles correspondent à votre compte Twitch.';

  @override
  String chatSyncDiffers({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réglages du chat diffèrent de votre compte Twitch.',
      one: '$count réglage du chat diffère de votre compte Twitch.',
    );
    return '$_temp0';
  }

  @override
  String get chatSyncUseAccount => 'Utiliser mes réglages Twitch';

  @override
  String get chatSyncUseAccountDetail =>
      'Reprend les emotes animées, les GIF et les couleurs lisibles de votre compte.';

  @override
  String get chatSyncSave => 'Enregistrer sur mon compte Twitch';

  @override
  String get chatSyncSaveDetail =>
      'Twitch utilisera alors ces réglages du chat sur vos autres appareils.';

  @override
  String get chatSyncSaveConfirmTitle => 'Modifier votre compte Twitch ?';

  @override
  String chatSyncSaveConfirmBody({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count réglages du chat changent sur votre compte Twitch, pas seulement dans ONSET.',
      one:
          '$count réglage du chat change sur votre compte Twitch, pas seulement dans ONSET.',
    );
    return '$_temp0';
  }

  @override
  String get chatSyncSaveAction => 'Enregistrer';

  @override
  String get chatSyncApplied =>
      'Vos réglages du chat Twitch sont maintenant appliqués.';

  @override
  String get chatSyncUnavailable =>
      'Impossible de charger les réglages du chat de votre compte Twitch. Reconnectez-vous ou réessayez plus tard.';

  @override
  String get giftSettingsTitle => 'Abonnements offerts';

  @override
  String get giftFollowedOnly =>
      'Bloquer les abonnements offerts sur les chaînes que vous ne suivez pas';

  @override
  String get giftFollowedOnlyDetail =>
      'Personne ne peut vous offrir d’abonnement sur une chaîne que vous ne suivez pas.';

  @override
  String get giftHideCount =>
      'Masquer le nombre d’abonnements que vous avez offerts';

  @override
  String get giftHideCountDetail =>
      'Les autres ne verront pas combien d’abonnements vous avez offerts.';

  @override
  String get giftSettingsConfirmTitle => 'Modifier ce réglage Twitch ?';

  @override
  String get giftSettingsConfirmBody =>
      'Il change sur votre compte Twitch, pas seulement dans ONSET.';

  @override
  String get giftSettingsChange => 'Modifier';

  @override
  String get giftSettingsUnavailable =>
      'Impossible de charger vos réglages d’abonnements offerts. Reconnectez-vous ou réessayez plus tard.';

  @override
  String channelRestrictedBanner({required String name}) {
    return 'Le compte de $name est temporairement restreint pour non-respect des règles de la communauté de Twitch.';
  }

  @override
  String get channelSubscribe => 'S’abonner';

  @override
  String channelSubscribeTooltip({required String name}) {
    return 'S’abonner à $name · ouvre twitch.tv';
  }

  @override
  String get channelProfile => 'Profil de la chaîne';

  @override
  String get channelVideos => 'Vidéos';

  @override
  String channelWebFallback({required String notice}) {
    return 'Passage au lecteur web. $notice';
  }

  @override
  String get channelSwipeDownForPip =>
      'Balayez vers le bas pour passer en Picture-in-picture';

  @override
  String get channelResizeVideo => 'Redimensionner la vidéo';

  @override
  String get channelResizeVideoHint =>
      'Faites glisser pour changer la taille de la vidéo, appuyez deux fois pour revenir à la pleine largeur';

  @override
  String channelUptimeMinutes({required int minutes}) {
    return '$minutes min';
  }

  @override
  String channelUptimeHours({required int hours, required String minutes}) {
    return '$hours h $minutes';
  }

  @override
  String channelWatchStreak({required int value}) {
    return 'Série $value';
  }

  @override
  String get channelAlsoLive => 'AUTRES CHAÎNES SUIVIES EN DIRECT';

  @override
  String get channelChat => 'Chat';

  @override
  String get channelChatSynced => 'synchronisé avec la vidéo';

  @override
  String channelChatDelay({required int seconds}) {
    return '$seconds s de délai';
  }

  @override
  String get channelChatSettings => 'Paramètres du chat';

  @override
  String get livePlayerQualityAndSettings => 'Qualité et paramètres';

  @override
  String get livePlayerMute => 'Couper le son';

  @override
  String get livePlayerUnmute => 'Réactiver le son';

  @override
  String get livePlayerRefresh => 'Actualiser';

  @override
  String get livePlayerEnterFullScreen => 'Passer en plein écran';

  @override
  String get livePlayerExitFullScreen => 'Quitter le plein écran';

  @override
  String get livePlayerShowChat => 'Afficher le chat';

  @override
  String get livePlayerHideChat => 'Masquer le chat';

  @override
  String get livePlayerEnterLandscape => 'Passer en mode paysage';

  @override
  String get livePlayerExitLandscape => 'Quitter le mode paysage';

  @override
  String get livePlayerEnterPip => 'Passer en Picture-in-picture';

  @override
  String get livePlayerExitPip => 'Quitter le Picture-in-picture';

  @override
  String get livePlayerStreamQuality => 'Qualité du live';

  @override
  String get livePlayerAudioOnly => 'Audio uniquement';

  @override
  String get livePlayerQualityUnavailable => 'Non disponible pour vous';

  @override
  String livePlayerQualityUnavailableBitrate({required String bitrate}) {
    return '$bitrate · Non disponible pour vous';
  }

  @override
  String get livePlayerMeasurement => 'Mesure';

  @override
  String get livePlayerVideoStats => 'Statistiques vidéo';

  @override
  String get livePlayerVideoStatsDetail =>
      'Latence, mémoire tampon, débit et images par-dessus la vidéo';

  @override
  String get livePlayerResetStats => 'Réinitialiser les statistiques';

  @override
  String get livePlayerResetStatsDetail => 'Mesurer à nouveau la latence';

  @override
  String get livePlayerPlayback => 'Lecture';

  @override
  String get livePlayerShareChannel => 'Partager la chaîne';

  @override
  String livePlayerSharedChatTitle({required String title}) {
    return 'Chat partagé · $title';
  }

  @override
  String get sharedChatStarted => 'Chat partagé lancé';

  @override
  String get sharedChatOngoing => 'Ce chat est partagé';

  @override
  String sharedChatStartedBody({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les messages de $count autres chaînes s’affichent aussi ici.',
      one: 'Les messages d’une autre chaîne s’affichent aussi ici.',
    );
    return '$_temp0';
  }

  @override
  String get sharedChatWith => 'Chat partagé avec';

  @override
  String get livePlayerUptime => 'Durée du live';

  @override
  String get livePlayerViewerCount => 'Nombre de spectateurs';

  @override
  String get liveCaptionsDetail => 'Si le live en propose';

  @override
  String liveCaptionsTrack({required int number}) {
    return 'Sous-titres $number';
  }

  @override
  String freePreviewTitle({required String name}) {
    return 'Ce live de la chaîne $name est réservé aux abonnés';
  }

  @override
  String freePreviewTitleTier2({required String name}) {
    return 'Ce live de la chaîne $name est réservé aux abonnés de niveau 2 et 3';
  }

  @override
  String freePreviewTitleTier3({required String name}) {
    return 'Ce live de la chaîne $name est réservé aux abonnés de niveau 3';
  }

  @override
  String freePreviewRemaining({required String time}) {
    return 'Aperçu gratuit : encore $time';
  }

  @override
  String get freePreviewHide => 'Masquer';

  @override
  String get freePreviewEndedTitle => 'Votre aperçu gratuit est terminé';

  @override
  String freePreviewEndedBody({required String name}) {
    return 'Abonnez-vous sur twitch.tv pour continuer à regarder et soutenir $name.';
  }

  @override
  String get freePreviewWebPlayer => 'Essayer le lecteur web';

  @override
  String liveRefusedSubscribersOnly({required String name}) {
    return 'Ce live de la chaîne $name est réservé aux abonnés.';
  }

  @override
  String get liveRefusedGeoblocked =>
      'Ce live n’est pas disponible dans votre région.';

  @override
  String liveRefusedBanned({required String name}) {
    return 'Votre compte est banni de la chaîne $name.';
  }

  @override
  String get liveRefusedUnauthorized =>
      'Twitch refuse ce live au lecteur de l’application.';

  @override
  String get liveRefused => 'Twitch refuse ce live.';

  @override
  String get liveRefusedProxy =>
      'Twitch bloque ce live tant qu’un VPN ou un proxy est utilisé.';

  @override
  String get liveRefusedWifiRequired =>
      'Connectez-vous à un réseau Wi-Fi pour regarder ce live.';

  @override
  String get liveRefusedUnsupportedDevice =>
      'Votre appareil ne peut pas lire ce live.';

  @override
  String liveRefusedBecause({required String reason}) {
    return 'Twitch refuse ce live : $reason';
  }

  @override
  String latencySeconds({required String value}) {
    return '$value s';
  }

  @override
  String get latencyPillTooltip => 'Latence avec le diffuseur';

  @override
  String get latencyPillTooltipWeb =>
      'Lecteur web de Twitch · latence avec le diffuseur';

  @override
  String latencyPillWeb({required String latency}) {
    return 'Web · $latency';
  }

  @override
  String get latencyPillTooltipStats =>
      'Latence avec le diffuseur · appuyez pour les statistiques vidéo';

  @override
  String latencyPillSemantics({required String latency}) {
    return 'Latence : $latency';
  }

  @override
  String latencyMegabits({required String value}) {
    return '$value Mbit/s';
  }

  @override
  String latencyKilobits({required int value}) {
    return '$value kbit/s';
  }

  @override
  String get latencyStatsLatency => 'Latence';

  @override
  String get latencyStatsSpread => 'Méd. / p90 / max';

  @override
  String get latencyStatsBuffer => 'Tampon';

  @override
  String get latencyStatsBitrate => 'Débit';

  @override
  String latencyStatsBitrateValue({
    required String bitrate,
    required String network,
  }) {
    return '$bitrate · réseau $network';
  }

  @override
  String get latencyStatsFrames => 'Images';

  @override
  String latencyStatsFramesValue({
    required String fps,
    required String dropped,
    required String decoded,
  }) {
    return '$fps i/s · $dropped perdues / $decoded';
  }

  @override
  String get latencyStatsLowLatency => 'Faible latence';

  @override
  String get latencyStatsOn => 'activée';

  @override
  String get latencyStatsOff => 'désactivée';

  @override
  String get latencyStatsSpeed => 'Vitesse';

  @override
  String latencyStatsRate({required String rate}) {
    return '$rate ×';
  }

  @override
  String get latencyStatsMode => 'Mode';

  @override
  String get latencyStatsPlayer => 'Lecteur';

  @override
  String get latencyStatsPlayerNative => 'à faible latence (Amazon IVS)';

  @override
  String get playerSwitches => 'Quand le lecteur web a pris le relais';

  @override
  String get playerSwitchesDetail =>
      'Les dernières fois où le lecteur à faible latence a laissé la place, et pourquoi';

  @override
  String get playerSwitchesEmpty => 'Aucun pour l’instant.';

  @override
  String get playerSwitchesClear => 'Effacer la liste';

  @override
  String get playerSwitchRefused =>
      'Twitch a refusé le live (réservé aux abonnés, région ou bannissement)';

  @override
  String get playerSwitchNoPlayer =>
      'Le lecteur à faible latence n’a pas pu démarrer';

  @override
  String get playerSwitchPlayback =>
      'Le lecteur à faible latence n’a pas pu lire le live';

  @override
  String get playerSwitchConnection => 'Le live n’a pas réussi à se charger';

  @override
  String get playerSwitchManual => 'Vous avez choisi le lecteur web';

  @override
  String get latencyStatsAutoLatency => 'Latence auto';

  @override
  String get latencyStatsNextStreams => 'Lives suivants';

  @override
  String get latencyStatsStartup => 'Démarrage';

  @override
  String get latencyStatsRebuffers => 'Blocages';

  @override
  String get latencyStatsLiveJumps => 'Retours au direct';

  @override
  String get latencyStatsSlowFrames => 'Images lentes';

  @override
  String get latencyStatsWatch => 'Visionnage';

  @override
  String get latencyAutoOff => 'désactivée';

  @override
  String latencyAutoWithTarget({
    required String status,
    required String latency,
  }) {
    return '$status · cible $latency';
  }

  @override
  String latencyAutoStopped({required String reason}) {
    return 'arrêtée : $reason';
  }

  @override
  String latencyAutoHeld({required String reason}) {
    return 'suspendue : $reason';
  }

  @override
  String get latencyAutoSettling => 'stabilisation';

  @override
  String latencyAutoSettlingSeconds({required int seconds}) {
    return 'stabilisation $seconds s';
  }

  @override
  String get latencyAutoSteady => 'à la cible';

  @override
  String latencyAutoCatchingUp({required String rate}) {
    return 'rattrapage $rate ×';
  }

  @override
  String latencyAutoDraining({required String rate}) {
    return 'résorption $rate ×';
  }

  @override
  String latencyAutoDrainingBecause({
    required String rate,
    required String reason,
  }) {
    return 'résorption $rate × ($reason)';
  }

  @override
  String get latencyReasonGaveUp => 'abandon';

  @override
  String get latencyReasonHeld => 'en attente';

  @override
  String get latencyReasonAd => 'publicité';

  @override
  String get latencyReasonNoBufferReading => 'aucune mesure du tampon';

  @override
  String get latencyReasonNoLatencyReading => 'aucune mesure de la latence';

  @override
  String get latencyReasonNoLatencyTicks =>
      'mesures de la latence interrompues';

  @override
  String get latencyReasonNotLowLatency => 'live sans faible latence';

  @override
  String get latencyReasonPaused => 'en pause';

  @override
  String get latencyReasonReconnecting => 'reconnexion';

  @override
  String get latencyReasonBuffering => 'chargement';

  @override
  String get latencyReasonRateRefused => 'le lecteur a refusé la vitesse';

  @override
  String get latencyReasonRateNotKept => 'le lecteur n’a pas tenu la vitesse';

  @override
  String get latencyReasonStalls => 'blocages après le rattrapage';

  @override
  String get latencyReasonDrainStalls => 'blocages pendant la résorption';

  @override
  String latencyReasonStuckFast({required String rate}) {
    return 'le lecteur est resté à $rate ×';
  }

  @override
  String latencyReasonNotBackToNormal({required String rate}) {
    return 'le lecteur n’est pas revenu à $rate ×';
  }

  @override
  String latencyBufferFallback({required String time}) {
    return 'Standard jusqu’à $time (blocages en « Ultra »)';
  }

  @override
  String get clipCreateTitle => 'Créer un clip';

  @override
  String get clipCreateButton => 'Créer un clip';

  @override
  String get clipCreateGenerating => 'Création du clip…';

  @override
  String get clipCreateRendering => 'Rendu du clip en cours';

  @override
  String get clipCreateLogIn => 'Connectez-vous pour créer des clips.';

  @override
  String get clipCreateLogInAction => 'Se connecter';

  @override
  String get clipCreateMissingScope =>
      'Pour créer des clips, votre connexion Twitch doit disposer d’une autorisation qu’elle n’a pas encore. Reconnectez-vous à Twitch pour l’accorder.';

  @override
  String get clipCreateReconnect => 'Se reconnecter à Twitch';

  @override
  String get clipCreateShare => 'Partager';

  @override
  String get clipCreateLinkCopied => 'Lien du clip copié';

  @override
  String get clipCreateThumbnail => 'Miniature du clip';

  @override
  String get clipCreateFailedMissingScope =>
      'Votre connexion Twitch ne permet pas de créer des clips.';

  @override
  String get clipCreateFailedRestricted =>
      'Impossible de créer un clip de cette chaîne pour le moment : les clips y sont peut-être désactivés ou réservés aux followers ou aux abonnés, ou votre compte y est banni ou exclu temporairement.';

  @override
  String get clipCreateFailedOffline =>
      'Seuls les lives en cours peuvent faire l’objet d’un clip.';

  @override
  String get clipCreateFailedNotClippable =>
      'Cette chaîne n’autorise pas les clips dans cette catégorie.';

  @override
  String clipCreateIneligible({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'notSubscribed': 'Abonnez-vous à cette chaîne pour créer un clip.',
      'notFollowing': 'Suivez cette chaîne pour créer un clip.',
      'followingTooShort':
          'Vous ne suivez pas cette chaîne depuis assez longtemps pour créer un clip.',
      'djCategory':
          'Dans la catégorie DJs, seules les chaînes du programme DJ de Twitch peuvent faire l’objet d’un clip.',
      'participatingDj':
          'Les chaînes du programme DJ de Twitch ne peuvent pas faire l’objet d’un clip.',
      'other': 'Vous ne pouvez pas créer de clip de cette chaîne.',
    });
    return '$_temp0';
  }

  @override
  String clipCreateFollowLength({required String duration}) {
    return 'Vous devez suivre cette chaîne depuis au moins $duration pour créer un clip.';
  }

  @override
  String leadModConfirmTitle({required String change, required String name}) {
    String _temp0 = intl.Intl.selectLogic(change, {
      'add': 'Attribuer le rôle de modérateur principal à $name ?',
      'other': 'Retirer le rôle de modérateur principal à $name ?',
    });
    return '$_temp0';
  }

  @override
  String get leadModConfirmBody =>
      'Ce rôle sera modifié sur votre chaîne Twitch.';

  @override
  String leadModConfirmAction({required String change}) {
    String _temp0 = intl.Intl.selectLogic(change, {
      'add': 'Attribuer',
      'other': 'Retirer',
    });
    return '$_temp0';
  }

  @override
  String get profileDjBadge => 'DJ officiel de Twitch';

  @override
  String get clipCreateFailedRateLimited =>
      'Trop de clips en même temps. Réessayez dans un instant.';

  @override
  String get clipCreateFailedUnknown => 'Hum… Une erreur est survenue';

  @override
  String get commonHide => 'Masquer';

  @override
  String commonPercent({required int value}) {
    return '$value %';
  }

  @override
  String celebrationEffect({required String effect}) {
    String _temp0 = intl.Intl.selectLogic(effect, {
      'fireworks': 'Feu d’artifice',
      'rain': 'Pluie',
      'float': 'Envolée',
      'flamethrower': 'Lance-flammes',
      'extinctionEvent': 'Extinction de masse',
      'other': 'Étincelles',
    });
    return '$_temp0';
  }

  @override
  String celebrationChatLine({required String effect}) {
    return 'Célébration : $effect';
  }

  @override
  String celebrationChatLineGiftedSubs({required String effect}) {
    return 'Célébration des abonnements offerts : $effect';
  }

  @override
  String highlightKind({required String kind}) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'poll': 'Sondage',
      'prediction': 'Prédiction',
      'pinned': 'Épinglé',
      'raid': 'Raid',
      'giftBomb': 'Abonnements offerts',
      'incomingRaid': 'Raid entrant',
      'other': 'Temps fort',
    });
    return '$_temp0';
  }

  @override
  String highlightNew({required String kind}) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'poll': 'Nouveau sondage',
      'prediction': 'Nouvelle prédiction',
      'pinned': 'Nouveau message épinglé',
      'raid': 'Nouveau raid',
      'giftBomb': 'Nouveaux abonnements offerts',
      'incomingRaid': 'Nouveau raid entrant',
      'other': 'Nouveau temps fort',
    });
    return '$_temp0';
  }

  @override
  String highlightAndMore({required String label, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'et $count autres',
      one: 'et $count autre',
    );
    return '$label $_temp0';
  }

  @override
  String get highlightPrevious => 'Temps fort précédent';

  @override
  String get highlightNext => 'Temps fort suivant';

  @override
  String highlightPosition({required int index, required int count}) {
    return 'Temps fort $index sur $count';
  }

  @override
  String get highlightTwitchChat => 'Chat Twitch';

  @override
  String get highlightThisChannel => 'Cette chaîne';

  @override
  String highlightTimeLeft({required String time}) {
    return 'Encore $time';
  }

  @override
  String highlightVotes({required int count}) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString votes',
      one: '$countString vote',
    );
    return '$_temp0';
  }

  @override
  String get highlightFinalResults => 'Résultats finaux';

  @override
  String get highlightFinalResultsLower => 'résultats finaux';

  @override
  String highlightPollLeads({required String choice, required int percent}) {
    return '$choice est en tête avec $percent pour cent';
  }

  @override
  String get highlightVote => 'Voter sur Twitch';

  @override
  String get highlightPredictionsOpen => 'Prédictions ouvertes';

  @override
  String get highlightPredictionsClosed => 'Prédictions verrouillées';

  @override
  String get highlightPredictionWaiting => 'En attente du résultat';

  @override
  String get highlightPredictionResult => 'Résultat';

  @override
  String get highlightPredictionCanceled => 'Annulée · points remboursés';

  @override
  String highlightWinnerLower({required String outcome}) {
    return 'gagnant : $outcome';
  }

  @override
  String highlightOutcomeShare({
    required String outcome,
    required int percent,
  }) {
    return '$outcome $percent pour cent';
  }

  @override
  String highlightTimeToPredict({required String time}) {
    return 'Encore $time pour prédire';
  }

  @override
  String highlightWinner({required String outcome}) {
    return 'Gagnant : $outcome';
  }

  @override
  String get highlightPredict => 'Prédire sur Twitch';

  @override
  String get highlightWinnerMark => 'Gagnant';

  @override
  String highlightPoints({required int count}) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString points',
      one: '$countString point',
    );
    return '$_temp0';
  }

  @override
  String highlightPredictors({required int count}) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString participants',
      one: '$countString participant',
    );
    return '$_temp0';
  }

  @override
  String highlightTopPredictor({required String name}) {
    return 'Plus grosse mise : $name';
  }

  @override
  String highlightPinnedFrom({required String sender, required String text}) {
    return 'Message épinglé, envoyé par $sender : $text';
  }

  @override
  String highlightPinnedBy({required String name}) {
    return 'par $name';
  }

  @override
  String get highlightHideForMe => 'Masquer pour moi';

  @override
  String chatPinnedBy({required String name}) {
    return 'Message épinglé par $name.';
  }

  @override
  String get chatPinnedNew => 'Un message a été épinglé.';

  @override
  String raidViewers({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString spectateurs',
      one: '$countString spectateur',
    );
    return '$_temp0';
  }

  @override
  String raidStay({required String source}) {
    return 'Vous restez sur $source';
  }

  @override
  String raidStayDetail({required String target}) {
    return 'Le raid part sans vous vers $target';
  }

  @override
  String raidLeftFor({required String target}) {
    return 'Le raid est parti vers $target';
  }

  @override
  String raidWentAlong({required int count, required String viewers}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$viewers l’ont suivi',
      one: '$viewers l’a suivi',
    );
    return '$_temp0';
  }

  @override
  String get raidCancelled => 'Raid annulé';

  @override
  String raidStaysLive({required String source}) {
    return '$source reste en direct';
  }

  @override
  String raidRaidingWith({
    required String source,
    required String target,
    required String viewers,
  }) {
    return '$source lance un raid sur $target avec $viewers';
  }

  @override
  String raidRaiding({required String source, required String target}) {
    return '$source lance un raid sur $target';
  }

  @override
  String raidHeadingTo({required String target}) {
    return 'En route vers $target';
  }

  @override
  String raidToHasLeft({required String target}) {
    return 'Le raid vers $target est parti';
  }

  @override
  String raidWatchTarget({required String target}) {
    return 'Regarder $target';
  }

  @override
  String get raidBadge => 'RAID';

  @override
  String raidGoAlong({required String viewers}) {
    return '$viewers · départ automatique';
  }

  @override
  String raidLeavesIn({required String time}) {
    return 'Départ dans $time';
  }

  @override
  String get raidGoNow => 'Y aller';

  @override
  String raidGoNowTarget({required String target}) {
    return 'Aller sur $target maintenant';
  }

  @override
  String get raidStayHere => 'Rester ici';

  @override
  String get raidHeadingOut => 'Départ…';

  @override
  String raidIncoming({
    required int count,
    required String name,
    required String viewers,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name lance un raid avec $viewers spectateurs',
      one: '$name lance un raid avec $viewers spectateur',
    );
    return '$_temp0';
  }

  @override
  String get raidSayHi => 'Dites bonjour dans le chat';

  @override
  String raidComingWithYou({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString spectateurs vous accompagnent',
      one: '$countString spectateur vous accompagne',
    );
    return '$_temp0';
  }

  @override
  String giftBombGifting({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'offre $count abonnements',
      one: 'offre $count abonnement',
    );
    return '$_temp0';
  }

  @override
  String giftBombSemantics({required int count, required String name}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name offre $count abonnements',
      one: '$name offre $count abonnement',
    );
    return '$_temp0';
  }

  @override
  String giftBombAllHandedOut({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'les $count abonnements ont été distribués',
      one: 'l’abonnement a été distribué',
    );
    return '$_temp0';
  }

  @override
  String giftBombHandedOutSemantics({
    required int received,
    required int count,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      received,
      locale: localeName,
      other: '$received sur $count distribués',
      one: '$received sur $count distribué',
    );
    return '$_temp0';
  }

  @override
  String giftBombProgress({
    required int receivedCount,
    required String received,
    required int total,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      receivedCount,
      locale: localeName,
      other: '$received sur $total distribués',
      one: '$received sur $total distribué',
    );
    return '$_temp0';
  }

  @override
  String giftBombDone({required int count}) {
    return '$count sur $count · merci !';
  }

  @override
  String get htTitle => 'Hype Train';

  @override
  String htTrainTitle({required String variant}) {
    String _temp0 = intl.Intl.selectLogic(variant, {
      'goldenKappa': 'Hype Train Kappa doré',
      'treasure': 'Hype Train trésor',
      'community': 'Hype Train collectif',
      'mythic': 'Hype Train mythique',
      'other': 'Hype Train',
    });
    return '$_temp0';
  }

  @override
  String htSharedTrainTitle({required String variant}) {
    String _temp0 = intl.Intl.selectLogic(variant, {
      'goldenKappa': 'Hype Train Kappa doré partagé',
      'community': 'Hype Train collectif partagé',
      'mythic': 'Hype Train mythique partagé',
      'other': 'Hype Train partagé',
    });
    return '$_temp0';
  }

  @override
  String htLevelShort({required int level}) {
    return 'NIV. $level';
  }

  @override
  String get htSubtitle => 'Abonnements, cadeaux ou Bits !';

  @override
  String get htFinalLevel => 'Dernier niveau !';

  @override
  String get htAthApproaching =>
      'Le record de la chaîne est presque battu. Continuez à la soutenir.';

  @override
  String get htAthApproachingCompact =>
      'Le record de la chaîne est presque battu.';

  @override
  String get htAthReached =>
      'Nouveau record en cours ! Continuez jusqu’à la fin du compte à rebours.';

  @override
  String get htAthReachedShared =>
      'Nouveau record partagé en cours ! Continuez jusqu’à la fin du compte à rebours.';

  @override
  String htTreasureLocked({required int level, required int discount}) {
    return 'Niveau $level : −$discount % sur les abonnements offerts !';
  }

  @override
  String htTreasureUnlockedSubtitle({required int discount}) {
    return '−$discount % dès 5 abonnements offerts jusqu’à la fin du train';
  }

  @override
  String htCommunityLocked({required int level}) {
    return 'Atteignez le niveau $level et le chat recevra aussi des emotes !';
  }

  @override
  String htCommunityUnlockedSubtitle({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString emotes pour le chat',
      one: '$countString emote pour le chat',
    );
    return '$_temp0';
  }

  @override
  String htLevelComplete({required int level}) {
    return 'Niveau $level terminé !';
  }

  @override
  String htStarted({required String variant}) {
    String _temp0 = intl.Intl.selectLogic(variant, {
      'goldenKappa': 'Le Hype Train Kappa doré démarre !',
      'treasure': 'Un Hype Train trésor arrive !',
      'community': 'Un Hype Train collectif arrive !',
      'mythic': 'Un Hype Train mythique arrive !',
      'other': 'Le Hype Train démarre !',
    });
    return '$_temp0';
  }

  @override
  String htSharedStarted({required String variant}) {
    String _temp0 = intl.Intl.selectLogic(variant, {
      'goldenKappa': 'Le Hype Train Kappa doré partagé démarre !',
      'other': 'Le Hype Train partagé démarre !',
    });
    return '$_temp0';
  }

  @override
  String get htLevelUp => 'hyyyyypeeee';

  @override
  String htCompleted({required String variant}) {
    String _temp0 = intl.Intl.selectLogic(variant, {
      'goldenKappa': 'Hype Train Kappa doré réussi !',
      'treasure': 'Hype Train trésor réussi !',
      'community': 'Hype Train collectif réussi !',
      'mythic': 'Hype Train mythique réussi !',
      'other': 'Hype Train réussi !',
    });
    return '$_temp0';
  }

  @override
  String htSharedCompleted({required String variant}) {
    String _temp0 = intl.Intl.selectLogic(variant, {
      'goldenKappa': 'Hype Train Kappa doré partagé réussi !',
      'other': 'Hype Train partagé réussi !',
    });
    return '$_temp0';
  }

  @override
  String get htTreasureUnlockedMarquee => 'HYPE TRAIN TRÉSOR DÉBLOQUÉ !';

  @override
  String get htCommunityUnlockedMarquee =>
      'RÉCOMPENSES COLLECTIVES DÉBLOQUÉES !';

  @override
  String get htMerging =>
      'Ça va chauffer ! Vos forces s’unissent et les niveaux grimpent !';

  @override
  String get htSummaryRecord =>
      'Record absolu pulvérisé !\nVous avez atteint de nouveaux sommets de soutien !';

  @override
  String htSummary({required String variant, required int level}) {
    String _temp0 = intl.Intl.selectLogic(variant, {
      'treasure':
          'Quel soutien !\nNiveau $level du Hype Train trésor terminé !',
      'community':
          'Quel soutien !\nNiveau $level du Hype Train collectif terminé !',
      'mythic':
          'Quel soutien !\nNiveau $level du Hype Train mythique terminé !',
      'other': 'Quel soutien !\nNiveau $level terminé !',
    });
    return '$_temp0';
  }

  @override
  String get htAthReachedTitle => 'Record absolu pulvérisé !';

  @override
  String get htSomeone => 'Quelqu’un';

  @override
  String htContributionBits({required int count, required String name}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name vient d’utiliser $countString Bits !',
      one: '$name vient d’utiliser $countString Bit !',
    );
    return '$_temp0';
  }

  @override
  String htContributionGift({
    required int count,
    required String name,
    required int tier,
  }) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name vient d’offrir $countString abonnements de niveau $tier !',
      one: '$name vient d’offrir $countString abonnement de niveau $tier !',
    );
    return '$_temp0';
  }

  @override
  String htContributionSub({required String name, required int tier}) {
    return '$name vient de s’abonner au niveau $tier !';
  }

  @override
  String htContributionOther({required String name}) {
    return '$name vient de faire avancer le train !';
  }

  @override
  String htSubs({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString abonnements',
      one: '$countString abonnement',
    );
    return '$_temp0';
  }

  @override
  String htBits({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Bits',
      one: '$countString Bit',
    );
    return '$_temp0';
  }

  @override
  String htInstructionStart({required String variant}) {
    String _temp0 = intl.Intl.selectLogic(variant, {
      'goldenKappa':
          'Vous avez peu de temps pour gagner une emote Kappa dorée exclusive, valable 24 h.',
      'community': 'Waouh, un Hype Train collectif, c’est rare !',
      'mythic': 'Waouh, un Hype Train mythique, c’est rare !',
      'other': 'Vous avez peu de temps pour gagner des emotes exclusives.',
    });
    return '$_temp0';
  }

  @override
  String htInstructionTreasureReachLevel({
    required int level,
    required int discount,
  }) {
    return 'Atteignez le niveau $level pendant ce train pour obtenir $discount % de réduction sur les abonnements offerts !';
  }

  @override
  String get htInstructionTreasureOneAway =>
      'Encore un niveau pour débloquer une réduction jusqu’à la fin de ce train. Continuez !';

  @override
  String htInstructionTreasureUnlocked({required int discount}) {
    return 'Vous avez débloqué $discount % de réduction dès 5 abonnements offerts ! Profitez-en !';
  }

  @override
  String htCommunityUnlocked({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vous avez débloqué $countString emotes pour le chat ! Passez au niveau suivant pour en offrir davantage.',
      one:
          'Vous avez débloqué $countString emote pour le chat ! Passez au niveau suivant pour en offrir davantage.',
    );
    return '$_temp0';
  }

  @override
  String get htInstructionCommunityRewards =>
      'Les emotes pour le chat arrivent !';

  @override
  String get htInstructionSeeYouNextTime =>
      'Rendez-vous au prochain Hype Train partagé !';

  @override
  String htSharedLevel({required int level, required int percent}) {
    return 'NIV. $level, $percent %';
  }

  @override
  String get htSharedLevelReached => 'Niveau du train partagé atteint';

  @override
  String htContinuesIn({required int level}) {
    return 'Le train de niveau $level reprend dans';
  }

  @override
  String htOtherChannelRecord({required String name}) {
    return 'Nouveau record absolu partagé pour la chaîne $name !';
  }

  @override
  String get htSharedRecordReached => 'Record du train partagé battu !';

  @override
  String get htSharedNew => 'Nouveau Hype Train partagé';

  @override
  String htApproachingTitle({required String variant}) {
    String _temp0 = intl.Intl.selectLogic(variant, {
      'goldenKappa': 'Un Hype Train Kappa doré approche !',
      'treasure': 'Un Hype Train trésor est tout proche !',
      'community': 'Un Hype Train collectif est tout proche !',
      'mythic': 'Un Hype Train mythique est tout proche !',
      'other': 'Un Hype Train approche !',
    });
    return '$_temp0';
  }

  @override
  String htApproachingSubtitle({required String train}) {
    return 'Lancez un $train : abonnements, cadeaux ou Bits';
  }

  @override
  String htApproachingMore({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Encore $count personnes doivent s’abonner, offrir des abonnements ou utiliser des Bits',
      one:
          'Encore $count personne doit s’abonner, offrir des abonnements ou utiliser des Bits',
    );
    return '$_temp0';
  }

  @override
  String get htApproachingShort => 'Imminent';

  @override
  String htApproachingQuestion({required String variant}) {
    String _temp0 = intl.Intl.selectLogic(variant, {
      'goldenKappa': 'Qu’est-ce qu’un Hype Train Kappa doré ?',
      'other': 'Qu’est-ce qu’un Hype Train ?',
    });
    return '$_temp0';
  }

  @override
  String htApproachingExplanationFirst({required String variant}) {
    String _temp0 = intl.Intl.selectLogic(variant, {
      'goldenKappa':
          'Un Hype Train Kappa doré démarre lorsque plusieurs personnes s’abonnent, utilisent des Bits ou offrent des abonnements à la communauté.',
      'other':
          'Un Hype Train démarre lorsque plusieurs personnes s’abonnent, utilisent des Bits ou offrent des abonnements à la communauté.',
    });
    return '$_temp0';
  }

  @override
  String htApproachingExplanationSecond({required String variant}) {
    String _temp0 = intl.Intl.selectLogic(variant, {
      'goldenKappa':
          'Une fois le Hype Train Kappa doré lancé, la communauté remplit la jauge de hype avec d’autres abonnements, abonnements offerts ou Bits. Toutes les personnes dont la contribution donne droit aux récompenses reçoivent l’emote Kappa dorée pendant 24 heures, en plus des emotes habituelles.',
      'other':
          'Une fois le Hype Train lancé, la communauté remplit la jauge de hype avec d’autres abonnements, abonnements offerts ou Bits. Chaque personne qui contribue reçoit une emote unique selon le plus haut niveau terminé.',
    });
    return '$_temp0';
  }

  @override
  String get htRewards => 'Bravo ! Les emotes arrivent chez les soutiens';

  @override
  String get htGoldenRewards =>
      'Bravo ! Les soutiens profitent de l’emote Kappa dorée exclusive pendant 24 h';

  @override
  String get htExpired =>
      'Vous avez raté le train. Ce sera pour la prochaine fois !';

  @override
  String get htGoldenExpired =>
      'Le Hype Train Kappa doré est passé depuis longtemps. Ce sera pour la prochaine fois !';

  @override
  String get htConductorsHeader => 'CONDUCTEURS DE LA HYPE';

  @override
  String get htConductorsDescription =>
      'Les plus grands soutiens de ce Hype Train.';

  @override
  String get htRewardsHeader => 'RÉCOMPENSES DISPONIBLES';

  @override
  String get htRewardsDescription =>
      'Vous pouvez obtenir une emote par train en vous abonnant, en offrant des abonnements ou en utilisant plus de 100 Bits au total pendant l’événement. Les emotes exclusives sont distribuées à la fin du Hype Train et restent disponibles jusqu’à la fin de la saison en cours.';

  @override
  String get htGoldenRewardsDescription =>
      'Contribuez en vous abonnant, en offrant des abonnements ou en utilisant plus de 100 Bits au total pendant l’événement pour obtenir une emote Kappa dorée exclusive pendant 24 heures, en plus des emotes habituelles.';

  @override
  String get htContributionsHeader => 'CONTRIBUTIONS';

  @override
  String htLevelEmotes({required int level}) {
    return 'Emotes du niveau $level';
  }

  @override
  String get htMoreInfo => 'Plus d’infos';

  @override
  String get htLearnMore => 'En savoir plus';

  @override
  String get htUnlockedSoFar => 'Déjà débloquées';

  @override
  String get htComingUp => 'À venir';

  @override
  String get htNothingMore => 'Rien d’autre à afficher pour l’instant';

  @override
  String htLevelTarget({
    required int level,
    required int subs,
    required int bits,
  }) {
    final intl.NumberFormat subsNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String subsString = subsNumberFormat.format(subs);
    final intl.NumberFormat bitsNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String bitsString = bitsNumberFormat.format(bits);

    String _temp0 = intl.Intl.pluralLogic(
      subs,
      locale: localeName,
      other: '$subsString abonnements de niveau 1',
      one: '$subsString abonnement de niveau 1',
    );
    String _temp1 = intl.Intl.pluralLogic(
      bits,
      locale: localeName,
      other: '$bitsString Bits',
      one: '$bitsString Bit',
    );
    return 'Pour terminer le niveau $level, il faut un soutien total équivalent à $_temp0 ou $_temp1';
  }

  @override
  String htSubsConductor({required int count, required String name}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name a apporté $countString abonnements !',
      one: '$name a apporté $countString abonnement !',
    );
    return '$_temp0';
  }

  @override
  String htBitsConductor({required int count, required String name}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name a utilisé $countString Bits',
      one: '$name a utilisé $countString Bit',
    );
    return '$_temp0';
  }

  @override
  String get htNoSubsConductor =>
      'Abonnez-vous ou offrez un abonnement pour prendre cette place !';

  @override
  String get htNoBitsConductor =>
      'Utilisez des Bits pour prendre cette place !';

  @override
  String htChannelRecord({required int percent, required int level}) {
    return 'Record absolu de la chaîne ! Niveau $level à $percent %';
  }

  @override
  String htTreasureCardUnlocked({required int discount}) {
    return 'Économisez $discount % dès 5 abonnements offerts, uniquement pendant ce train. En voiture !';
  }

  @override
  String htTreasureCardLocked({required int level, required int discount}) {
    return 'Atteignez le niveau $level de ce train pour débloquer une réduction temporaire de $discount % sur les abonnements offerts !';
  }

  @override
  String htMythicCard({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Débloquez 1 emote exclusive parmi $count, valable 24 heures !',
      one: 'Débloquez 1 emote exclusive parmi $count, valable 24 heures !',
    );
    return '$_temp0';
  }

  @override
  String htCardLevelRecord({required int level}) {
    return 'Record absolu · Niveau $level';
  }

  @override
  String htCardLevel({required String train, required int level}) {
    return '$train · Niveau $level';
  }

  @override
  String get htCollapse => 'Réduire le Hype Train';

  @override
  String get htExpand => 'Afficher le Hype Train';

  @override
  String get htDetailsHint => 'afficher les détails';

  @override
  String get htSemanticsApproaching => 'Hype Train imminent';

  @override
  String htSemanticsMinutes({required int minutes}) {
    return '$minutes min';
  }

  @override
  String htSemanticsSeconds({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count secondes',
      one: '$count seconde',
    );
    return '$_temp0';
  }

  @override
  String htSemanticsOngoing({
    required int level,
    required int percent,
    required String time,
  }) {
    return 'Hype Train niveau $level, $percent pour cent, encore $time';
  }

  @override
  String htSemanticsEnded({required int level}) {
    return 'Hype Train terminé au niveau $level';
  }

  @override
  String get htSemanticsExpired => 'Hype Train expiré';

  @override
  String htRewardLocked({required String name}) {
    return 'Récompense verrouillée : $name';
  }

  @override
  String htRewardUnlocked({required String name}) {
    return 'Récompense débloquée : $name';
  }

  @override
  String chatDurationSeconds({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count secondes',
      one: '$count seconde',
    );
    return '$_temp0';
  }

  @override
  String chatDurationMinutes({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '$count minute',
    );
    return '$_temp0';
  }

  @override
  String chatDurationHours({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heures',
      one: '$count heure',
    );
    return '$_temp0';
  }

  @override
  String chatDurationDays({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String chatDurationWeeks({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semaines',
      one: '$count semaine',
    );
    return '$_temp0';
  }

  @override
  String chatDurationMonths({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois',
      one: '$count mois',
    );
    return '$_temp0';
  }

  @override
  String chatShortSeconds({required int seconds}) {
    return '$seconds s';
  }

  @override
  String chatShortMinutes({required int minutes}) {
    return '$minutes min';
  }

  @override
  String chatShortMinutesSeconds({required int minutes, required int seconds}) {
    return '$minutes min $seconds s';
  }

  @override
  String chatShortHours({required int hours}) {
    return '$hours h';
  }

  @override
  String chatShortHoursMinutes({required int hours, required int minutes}) {
    return '$hours h $minutes min';
  }

  @override
  String get chatConnecting => 'Connexion au chat…';

  @override
  String chatWelcome({required String name}) {
    return 'Bienvenue dans le chat de la chaîne $name !';
  }

  @override
  String chatReconnected({required int attempts, required int seconds}) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: 'Chat reconnecté ($attempts tentatives, $seconds s)',
      one: 'Chat reconnecté ($attempts tentative, $seconds s)',
    );
    return '$_temp0';
  }

  @override
  String chatReconnectingIn({
    required int seconds,
    required int attempt,
    required int max,
  }) {
    return 'Reconnexion dans $seconds s… (tentative $attempt sur $max)';
  }

  @override
  String chatReconnecting({required int attempt, required int max}) {
    return 'Reconnexion… (tentative $attempt sur $max)';
  }

  @override
  String get chatDisconnected =>
      'Chat déconnecté. Vérifiez votre connexion Internet.';

  @override
  String get chatReconnect => 'Se reconnecter';

  @override
  String get chatReconnectingNotice => 'Reconnexion au chat…';

  @override
  String get chatExpandedAnnouncement => 'Chat agrandi';

  @override
  String get chatCollapsedAnnouncement => 'Chat réduit';

  @override
  String chatSyncIn({required int seconds}) {
    return 'Synchronisation du chat dans $seconds s…';
  }

  @override
  String chatSevenTvEmoteAdded({required String name, required String emote}) {
    return '$name a ajouté l’emote 7TV « $emote » au chat.';
  }

  @override
  String chatSevenTvEmoteRemoved({
    required String name,
    required String emote,
  }) {
    return '$name a retiré l’emote 7TV « $emote » du chat.';
  }

  @override
  String chatSevenTvEmoteRenamed({
    required String name,
    required String old,
    required String emote,
  }) {
    return '$name a renommé l’emote 7TV « $old » en « $emote ».';
  }

  @override
  String chatSevenTvEmoteSetSwitched({
    required String name,
    required String set,
  }) {
    return '$name a remplacé les emotes 7TV de la chaîne par l’ensemble « $set ».';
  }

  @override
  String get chatSevenTvSomeone => 'Quelqu’un';

  @override
  String chatBttvEmoteAdded({required String emote}) {
    return 'L’emote BTTV « $emote » a été ajoutée au chat.';
  }

  @override
  String chatBttvEmoteRemoved({required String emote}) {
    return 'L’emote BTTV « $emote » a été retirée du chat.';
  }

  @override
  String chatBttvEmoteRenamed({required String old, required String emote}) {
    return 'L’emote BTTV « $old » a été renommée « $emote ».';
  }

  @override
  String chatMessageTooLong({required int max}) {
    return 'Les messages sont limités à $max caractères';
  }

  @override
  String get chatWaitCommand =>
      'Patientez, exécution de la commande précédente…';

  @override
  String get chatWaitMessage => 'Patientez, envoi du message précédent…';

  @override
  String get chatCannotSendDisconnected =>
      'Impossible d’envoyer le message : le chat est déconnecté. Reconnexion…';

  @override
  String get chatMaybeNotSent =>
      'Le message n’a peut-être pas été envoyé. Réessayez.';

  @override
  String get chatClearedByModerator => 'Le chat a été effacé par un modérateur';

  @override
  String chatHelpCommands({required String commands}) {
    return 'Commandes : $commands';
  }

  @override
  String get chatLogInToWhisper => 'Connectez-vous pour chuchoter.';

  @override
  String chatWhisperSent({required String name}) {
    return 'Chuchotement envoyé à $name. La conversation est dans vos chuchotements.';
  }

  @override
  String chatWhisperSentNoReplies({required String name}) {
    return 'Chuchotement envoyé à $name. Les réponses ne pourront pas arriver dans cette application avant votre prochaine connexion.';
  }

  @override
  String chatWhisperNoUser({required String login}) {
    return 'Impossible de chuchoter. Aucun utilisateur nommé $login.';
  }

  @override
  String chatUserCardNoUser({required String login}) {
    return 'Impossible d’ouvrir le profil. Aucun utilisateur nommé $login.';
  }

  @override
  String chatUserCardFailed({required String login}) {
    return 'Impossible d’ouvrir le profil du compte $login.';
  }

  @override
  String chatWhisperFailedBecause({required String reason}) {
    return 'Impossible de chuchoter. $reason';
  }

  @override
  String get chatWhisperFailed => 'Impossible de chuchoter.';

  @override
  String get chatLogInToChangeColor =>
      'Connectez-vous pour changer de couleur.';

  @override
  String get chatColorChanged => 'Couleur du pseudo modifiée.';

  @override
  String get chatColorFailedHex =>
      'Impossible de changer la couleur de votre pseudo (les couleurs hexadécimales nécessitent Turbo ou Prime).';

  @override
  String chatAlreadyBlocked({required String name}) {
    return 'Utilisateur déjà bloqué : $name.';
  }

  @override
  String chatBlockedUser({required String name}) {
    return 'Utilisateur bloqué : $name.';
  }

  @override
  String chatUnblockedUser({required String name}) {
    return 'Utilisateur débloqué : $name.';
  }

  @override
  String chatBlockFailed({required String login}) {
    return 'Impossible de bloquer $login.';
  }

  @override
  String chatUnblockFailed({required String login}) {
    return 'Impossible de débloquer $login.';
  }

  @override
  String get chatLogInToModerate => 'Connectez-vous pour modérer.';

  @override
  String get chatCommandArgUser => 'utilisateur';

  @override
  String get chatCommandArgMessage => 'message';

  @override
  String get chatCommandArgColor => 'couleur';

  @override
  String get chatCommandArgReason => 'motif';

  @override
  String get chatCommandArgLength => 'durée';

  @override
  String get chatCommandArgSeconds => 'secondes';

  @override
  String get chatCommandArgMessageId => 'ID du message';

  @override
  String chatCommandDescription({required String command}) {
    String _temp0 = intl.Intl.selectLogic(command, {
      'me': 'Parler à la troisième personne',
      'color': 'Changer la couleur de votre pseudo',
      'block': 'Bloquer un utilisateur',
      'unblock': 'Débloquer un utilisateur',
      'w': 'Chuchoter à un utilisateur',
      'user': 'Afficher le profil d’un utilisateur',
      'disconnect': 'Se reconnecter au chat',
      'help': 'Afficher la liste des commandes',
      'ban': 'Bannir un utilisateur du chat',
      'unban': 'Lever le bannissement d’un utilisateur',
      'timeout':
          'Exclure temporairement un utilisateur (10m par défaut ; s, m, h, d, w)',
      'untimeout': 'Lever l’exclusion temporaire d’un utilisateur',
      'warn': 'Avertir un utilisateur',
      'delete': 'Supprimer un message',
      'clear': 'Supprimer tous les messages',
      'slow': 'Activer le mode lent (30s par défaut)',
      'slowoff': 'Désactiver le mode lent',
      'followers': 'Activer le mode followers uniquement (m, h, d, w, mo)',
      'followersoff': 'Désactiver le mode followers uniquement',
      'subscribers': 'Activer le mode abonnés uniquement',
      'subscribersoff': 'Désactiver le mode abonnés uniquement',
      'emoteonly': 'Activer le mode emotes uniquement',
      'emoteonlyoff': 'Désactiver le mode emotes uniquement',
      'uniquechat': 'Activer le mode chat unique (pas de messages répétés)',
      'uniquechatoff': 'Désactiver le mode chat unique',
      'announce': 'Envoyer une annonce',
      'announceblue': 'Envoyer une annonce bleue',
      'announcegreen': 'Envoyer une annonce verte',
      'announceorange': 'Envoyer une annonce orange',
      'announcepurple': 'Envoyer une annonce violette',
      'shoutout': 'Faire une dédicace à une chaîne',
      'shield': 'Activer le mode bouclier',
      'shieldoff': 'Désactiver le mode bouclier',
      'monitor': 'Surveiller les messages d’un utilisateur',
      'unmonitor': 'Arrêter de surveiller un utilisateur',
      'restrict':
          'Restreindre un utilisateur (seuls les modérateurs voient ses messages)',
      'unrestrict': 'Lever la restriction d’un utilisateur',
      'mods': 'Afficher la liste des modérateurs',
      'vips': 'Afficher la liste des VIP',
      'mod': 'Attribuer le rôle de modérateur',
      'unmod': 'Retirer le rôle de modérateur',
      'vip': 'Attribuer le statut VIP',
      'unvip': 'Retirer le statut VIP',
      'leadmod': 'Attribuer le rôle de modérateur principal',
      'unleadmod': 'Retirer le rôle de modérateur principal',
      'marker': 'Ajouter un repère au live',
      'commercial':
          'Lancer une publicité (30, 60, 90, 120, 150 ou 180 secondes)',
      'raid': 'Lancer un raid vers une chaîne',
      'unraid': 'Annuler le raid',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String chatCommandUsage({required String usage}) {
    return 'Utilisation : $usage';
  }

  @override
  String chatCommandBadLength({required String length}) {
    return 'Durée non reconnue : « $length ». Utilisez par exemple 30, 10m, 2h, 1d ou 1w.';
  }

  @override
  String get chatCommandTimeoutRange =>
      'Une exclusion temporaire dure de 1 seconde à 2 semaines.';

  @override
  String get chatCommandSlowRange =>
      'Le délai du mode lent va de 3 à 120 secondes.';

  @override
  String get chatCommandFollowAgeRange =>
      'L’ancienneté de suivi va de 0 minute à 3 mois (par exemple 10m, 1w, 3mo).';

  @override
  String get chatCommandUnknownColor =>
      'Couleur inconnue. Essayez blue, coral, hotpink… ou #RRGGBB (Turbo ou Prime).';

  @override
  String chatCommandNotInApp({required String command}) {
    return '/$command n’est pas disponible dans cette application.';
  }

  @override
  String chatCommandUnknown({required String command}) {
    return 'Commande inconnue : /$command. Tapez /help pour voir les commandes disponibles.';
  }

  @override
  String chatModeName({required String mode}) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'slow': 'Mode lent',
      'followers': 'Mode followers uniquement',
      'subscribers': 'Mode abonnés uniquement',
      'emoteOnly': 'Mode emotes uniquement',
      'uniqueChat': 'Mode chat unique',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String chatModeChanged({required String mode, required String state}) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'slow': 'Mode lent',
      'followers': 'Mode followers uniquement',
      'subscribers': 'Mode abonnés uniquement',
      'emoteOnly': 'Mode emotes uniquement',
      'uniqueChat': 'Mode chat unique',
      'other': '',
    });
    String _temp1 = intl.Intl.selectLogic(state, {
      'on': 'activé',
      'other': 'désactivé',
    });
    return '$_temp0 $_temp1.';
  }

  @override
  String chatModeSlowOn({required String duration}) {
    return 'Mode lent activé ($duration).';
  }

  @override
  String chatModeFollowersOn({required String duration}) {
    return 'Mode followers uniquement activé (followers depuis au moins $duration).';
  }

  @override
  String chatModFailed({required String command, required String reason}) {
    String _temp0 = intl.Intl.selectLogic(command, {
      'ban': 'de bannir',
      'timeout': 'd’exclure temporairement',
      'untimeout': 'de lever l’exclusion temporaire',
      'unban': 'de débannir',
      'warn': 'd’avertir',
      'delete': 'de supprimer le message',
      'clear': 'd’effacer le chat',
      'slowOn': 'd’activer le mode lent',
      'slowOff': 'de désactiver le mode lent',
      'followersOn': 'd’activer le mode followers uniquement',
      'followersOff': 'de désactiver le mode followers uniquement',
      'subscribersOn': 'd’activer le mode abonnés uniquement',
      'subscribersOff': 'de désactiver le mode abonnés uniquement',
      'emoteOnlyOn': 'd’activer le mode emotes uniquement',
      'emoteOnlyOff': 'de désactiver le mode emotes uniquement',
      'uniqueChatOn': 'd’activer le mode chat unique',
      'uniqueChatOff': 'de désactiver le mode chat unique',
      'announce': 'd’envoyer l’annonce',
      'shoutout': 'd’envoyer la dédicace',
      'mods': 'd’afficher les modérateurs',
      'vips': 'd’afficher les VIP',
      'mod': 'd’attribuer le rôle de modérateur',
      'unmod': 'de retirer le rôle de modérateur',
      'vip': 'd’attribuer le statut VIP',
      'unvip': 'de retirer le statut VIP',
      'shieldOn': 'd’activer le mode bouclier',
      'shieldOff': 'de désactiver le mode bouclier',
      'marker': 'd’ajouter le repère',
      'commercial': 'de lancer la publicité',
      'raid': 'de lancer le raid',
      'unraid': 'd’annuler le raid',
      'monitor': 'de surveiller l’utilisateur',
      'unmonitor': 'd’arrêter la surveillance',
      'restrict': 'de restreindre l’utilisateur',
      'unrestrict': 'de lever la restriction',
      'blockTerm': 'd’ajouter le terme bloqué',
      'unblockTerm': 'de retirer le terme bloqué',
      'allowMessage': 'd’autoriser le message',
      'denyMessage': 'de refuser le message',
      'approveUnban': 'd’accepter la demande de débannissement',
      'denyUnban': 'de refuser la demande de débannissement',
      'createPoll': 'de lancer le sondage',
      'endPoll': 'de terminer le sondage',
      'createPrediction': 'de lancer la prédiction',
      'lockPrediction': 'de verrouiller la prédiction',
      'resolvePrediction': 'de confirmer le résultat',
      'cancelPrediction': 'd’annuler la prédiction',
      'fulfil': 'de valider la demande',
      'refund': 'de rembourser la demande',
      'updateStream': 'd’enregistrer les infos du live',
      'load': 'de charger la liste',
      'loadStream': 'de charger les infos du live',
      'other': 'd’effectuer cette action',
    });
    return 'Impossible $_temp0. $reason';
  }

  @override
  String chatModFailedUnexpected({required String command}) {
    String _temp0 = intl.Intl.selectLogic(command, {
      'ban': 'de bannir',
      'timeout': 'd’exclure temporairement',
      'untimeout': 'de lever l’exclusion temporaire',
      'unban': 'de débannir',
      'warn': 'd’avertir',
      'delete': 'de supprimer le message',
      'clear': 'd’effacer le chat',
      'slowOn': 'd’activer le mode lent',
      'slowOff': 'de désactiver le mode lent',
      'followersOn': 'd’activer le mode followers uniquement',
      'followersOff': 'de désactiver le mode followers uniquement',
      'subscribersOn': 'd’activer le mode abonnés uniquement',
      'subscribersOff': 'de désactiver le mode abonnés uniquement',
      'emoteOnlyOn': 'd’activer le mode emotes uniquement',
      'emoteOnlyOff': 'de désactiver le mode emotes uniquement',
      'uniqueChatOn': 'd’activer le mode chat unique',
      'uniqueChatOff': 'de désactiver le mode chat unique',
      'announce': 'd’envoyer l’annonce',
      'shoutout': 'd’envoyer la dédicace',
      'mods': 'd’afficher les modérateurs',
      'vips': 'd’afficher les VIP',
      'mod': 'd’attribuer le rôle de modérateur',
      'unmod': 'de retirer le rôle de modérateur',
      'vip': 'd’attribuer le statut VIP',
      'unvip': 'de retirer le statut VIP',
      'shieldOn': 'd’activer le mode bouclier',
      'shieldOff': 'de désactiver le mode bouclier',
      'marker': 'd’ajouter le repère',
      'commercial': 'de lancer la publicité',
      'raid': 'de lancer le raid',
      'unraid': 'd’annuler le raid',
      'monitor': 'de surveiller l’utilisateur',
      'unmonitor': 'd’arrêter la surveillance',
      'restrict': 'de restreindre l’utilisateur',
      'unrestrict': 'de lever la restriction',
      'blockTerm': 'd’ajouter le terme bloqué',
      'unblockTerm': 'de retirer le terme bloqué',
      'allowMessage': 'd’autoriser le message',
      'denyMessage': 'de refuser le message',
      'approveUnban': 'd’accepter la demande de débannissement',
      'denyUnban': 'de refuser la demande de débannissement',
      'createPoll': 'de lancer le sondage',
      'endPoll': 'de terminer le sondage',
      'createPrediction': 'de lancer la prédiction',
      'lockPrediction': 'de verrouiller la prédiction',
      'resolvePrediction': 'de confirmer le résultat',
      'cancelPrediction': 'd’annuler la prédiction',
      'fulfil': 'de valider la demande',
      'refund': 'de rembourser la demande',
      'updateStream': 'd’enregistrer les infos du live',
      'load': 'de charger la liste',
      'loadStream': 'de charger les infos du live',
      'other': 'd’effectuer cette action',
    });
    return 'Impossible $_temp0 (erreur inattendue).';
  }

  @override
  String get chatModCannotModerate =>
      'Twitch indique que vous ne pouvez pas modérer ce chat.';

  @override
  String chatTwitchReason({required String reason}) {
    return 'Raison de Twitch : « $reason »';
  }

  @override
  String chatModNoUser({required String login}) {
    return 'Aucun utilisateur nommé $login.';
  }

  @override
  String get chatModLogInAgain =>
      'Reconnectez-vous pour modérer depuis cette application.';

  @override
  String get chatModNotThrough => 'L’action n’a pas abouti. Réessayez.';

  @override
  String chatAutoModHeld({required String name}) {
    return 'Message de $name retenu par l’AutoMod.';
  }

  @override
  String get chatAutoModReview => 'Examiner';

  @override
  String get chatCommandArgChannel => 'chaîne';

  @override
  String get chatCommandArgDescription => 'texte';

  @override
  String chatModAction({
    required String action,
    required String moderator,
    required String user,
    required String duration,
  }) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'ban': '$moderator a banni $user.',
      'timeout': '$moderator a exclu temporairement $user ($duration).',
      'timeoutUnknown': '$moderator a exclu temporairement $user.',
      'unban': '$moderator a débanni $user.',
      'untimeout': '$moderator a levé l’exclusion temporaire visant $user.',
      'warn': '$moderator a averti $user.',
      'delete': '$moderator a supprimé un message envoyé par $user.',
      'clear': '$moderator a effacé le chat.',
      'mod': '$moderator a attribué le rôle de modérateur à $user.',
      'unmod': '$moderator a retiré le rôle de modérateur à $user.',
      'vip': '$moderator a attribué le statut VIP à $user.',
      'unvip': '$moderator a retiré le statut VIP à $user.',
      'raid': '$moderator a lancé un raid vers la chaîne $user.',
      'unraid': '$moderator a annulé le raid vers la chaîne $user.',
      'addBlockedTerm': '$moderator a ajouté un terme bloqué.',
      'removeBlockedTerm': '$moderator a retiré un terme bloqué.',
      'addPermittedTerm': '$moderator a ajouté un terme autorisé.',
      'removePermittedTerm': '$moderator a retiré un terme autorisé.',
      'approveUnbanRequest':
          '$moderator a accepté la demande de débannissement envoyée par $user.',
      'denyUnbanRequest':
          '$moderator a refusé la demande de débannissement envoyée par $user.',
      'emoteonly': '$moderator a activé le mode emotes uniquement.',
      'emoteonlyoff': '$moderator a désactivé le mode emotes uniquement.',
      'followers': '$moderator a activé le mode followers uniquement.',
      'followersoff': '$moderator a désactivé le mode followers uniquement.',
      'slow': '$moderator a activé le mode lent.',
      'slowoff': '$moderator a désactivé le mode lent.',
      'subscribers': '$moderator a activé le mode abonnés uniquement.',
      'subscribersoff': '$moderator a désactivé le mode abonnés uniquement.',
      'uniquechat': '$moderator a activé le mode chat unique.',
      'uniquechatoff': '$moderator a désactivé le mode chat unique.',
      'other': '$moderator a effectué une action de modération.',
    });
    return '$_temp0';
  }

  @override
  String chatModActionWithReason({
    required String line,
    required String reason,
  }) {
    return '$line Motif : « $reason ».';
  }

  @override
  String get chatModAnnounced => 'Annonce envoyée.';

  @override
  String chatModBroadcasterOnly({required String command}) {
    return '$command ne fonctionne que sur votre propre chaîne.';
  }

  @override
  String chatModCommercialStarted({required String duration}) {
    return 'Publicité lancée ($duration).';
  }

  @override
  String get chatModMarkerAdded => 'Repère ajouté au live.';

  @override
  String chatModModeratorList({required int count, required String names}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Modérateurs ($count) : $names',
      one: 'Modérateur ($count) : $names',
    );
    return '$_temp0';
  }

  @override
  String get chatModRaidCanceled => 'Raid annulé.';

  @override
  String chatModRaidStarted({required String name}) {
    return 'Préparation du raid vers la chaîne $name.';
  }

  @override
  String chatModRoleChanged({required String change, required String name}) {
    String _temp0 = intl.Intl.selectLogic(change, {
      'moderatorAdded': 'Rôle de modérateur attribué : $name.',
      'moderatorRemoved': 'Rôle de modérateur retiré : $name.',
      'vipAdded': 'Statut VIP attribué : $name.',
      'vipRemoved': 'Statut VIP retiré : $name.',
      'leadModeratorAdded': 'Rôle de modérateur principal attribué : $name.',
      'leadModeratorRemoved': 'Rôle de modérateur principal retiré : $name.',
      'other': 'Rôle modifié : $name.',
    });
    return '$_temp0';
  }

  @override
  String chatModRoleListEmpty({required String role}) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'moderator': 'Cette chaîne n’a aucun modérateur.',
      'vip': 'Cette chaîne n’a aucun VIP.',
      'other': 'Personne n’a ce rôle.',
    });
    return '$_temp0';
  }

  @override
  String chatModShield({required String state}) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'on': 'Mode bouclier activé.',
      'other': 'Mode bouclier désactivé.',
    });
    return '$_temp0';
  }

  @override
  String chatModShoutoutSent({required String name}) {
    return 'Dédicace envoyée à la chaîne $name.';
  }

  @override
  String chatModSuspicion({required String change, required String name}) {
    String _temp0 = intl.Intl.selectLogic(change, {
      'monitor': 'Surveillance activée : $name.',
      'unmonitor': 'Surveillance levée : $name.',
      'restrict': 'Restriction activée : $name.',
      'unrestrict': 'Restriction levée : $name.',
      'other': 'Statut modifié : $name.',
    });
    return '$_temp0';
  }

  @override
  String get chatModViewList => 'Voir la liste';

  @override
  String chatModVipList({required int count, required String names}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'VIP ($count) : $names',
      one: 'VIP ($count) : $names',
    );
    return '$_temp0';
  }

  @override
  String chatShieldModeChangedBy({
    required String state,
    required String moderator,
  }) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'on': '$moderator a activé le mode bouclier.',
      'other': '$moderator a désactivé le mode bouclier.',
    });
    return '$_temp0';
  }

  @override
  String chatShoutoutNotice({required String name}) {
    return 'Dédicace à la chaîne $name ! Allez la découvrir.';
  }

  @override
  String get chatShoutoutView => 'Voir';

  @override
  String get modToolsActionLog => 'Actions de modération';

  @override
  String get modToolsActionLogCaption =>
      'Actions effectuées dans ce chat depuis son ouverture.';

  @override
  String get modToolsActionLogDetail => 'Qui a fait quoi, en direct';

  @override
  String get modToolsActionLogEmpty =>
      'Aucune action de modération pour l’instant';

  @override
  String get modToolsAdd => 'Ajouter';

  @override
  String get modToolsAddChoice => 'Ajouter un choix';

  @override
  String get modToolsAddOutcome => 'Ajouter un résultat';

  @override
  String get modToolsAllow => 'Autoriser';

  @override
  String get modToolsAnnounce => 'Envoyer une annonce';

  @override
  String get modToolsAnnounceCaption =>
      'L’annonce est mise en avant dans le chat, pour tout le monde.';

  @override
  String get modToolsAnnounceColor => 'Couleur';

  @override
  String modToolsAnnounceColorName({required String color}) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'primary': 'Couleur de la chaîne',
      'blue': 'Bleu',
      'green': 'Vert',
      'orange': 'Orange',
      'purple': 'Violet',
      'other': 'Couleur de la chaîne',
    });
    return '$_temp0';
  }

  @override
  String get modToolsAnnounceLabel => 'Texte de l’annonce';

  @override
  String get modToolsAnnounceSend => 'Envoyer';

  @override
  String get modToolsApprove => 'Accepter';

  @override
  String get modToolsAutoModCaption =>
      'Messages retenus par l’AutoMod, en attente de décision.';

  @override
  String get modToolsAutoModEmpty => 'Aucun message en attente';

  @override
  String get modToolsAutoModEmptyDetail => 'Rien à examiner';

  @override
  String modToolsAutoModPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages en attente',
      one: '$count message en attente',
    );
    return '$_temp0';
  }

  @override
  String get modToolsAutoModQueue => 'File de l’AutoMod';

  @override
  String get modToolsBlockedTermAdded => 'Terme bloqué ajouté.';

  @override
  String get modToolsBlockedTermRemoved => 'Terme bloqué retiré.';

  @override
  String get modToolsBlockedTermTooShort =>
      'Un terme bloqué doit comporter au moins 2 caractères.';

  @override
  String get modToolsBlockedTerms => 'Termes bloqués';

  @override
  String get modToolsBlockedTermsCaption =>
      'Les messages contenant ces termes n’apparaissent jamais dans le chat.';

  @override
  String get modToolsBlockedTermsEmpty => 'Aucun terme bloqué';

  @override
  String get modToolsCaptionBroadcaster =>
      'Vous êtes propriétaire de cette chaîne';

  @override
  String get modToolsCaptionModerator => 'Vous modérez cette chaîne';

  @override
  String get modToolsCategoryLabel => 'Catégorie';

  @override
  String get modToolsCategoryNone => 'Aucune catégorie';

  @override
  String get modToolsChannelLabel => 'Nom de la chaîne';

  @override
  String modToolsChoiceLabel({required int number}) {
    return 'Choix $number';
  }

  @override
  String get modToolsClearResolved => 'Effacer les messages traités';

  @override
  String get modToolsCommercial => 'Lancer une publicité';

  @override
  String get modToolsCommercialMessage =>
      'Tous les spectateurs verront la publicité. Choisissez sa durée.';

  @override
  String get modToolsCommercialStart => 'Lancer';

  @override
  String get modToolsCommercialTitle => 'Lancer une publicité ?';

  @override
  String get modToolsConfirm => 'Confirmer';

  @override
  String get modToolsDeny => 'Refuser';

  @override
  String get modToolsEntryDetail => 'AutoMod, termes, mode bouclier et plus';

  @override
  String get modToolsFulfil => 'Valider';

  @override
  String get modToolsFulfilled => 'Demande validée.';

  @override
  String modToolsHeldLevel({required String reason, required int level}) {
    return '$reason · niveau $level';
  }

  @override
  String modToolsHeldReason({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'automod': 'AutoMod',
      'blockedTerm': 'Terme bloqué',
      'blockedLink': 'Lien bloqué',
      'other': 'AutoMod',
    });
    return '$_temp0';
  }

  @override
  String modToolsHeldStatus({required String status}) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'pending': 'En attente',
      'approved': 'Autorisé',
      'denied': 'Refusé',
      'expired': 'Expiré',
      'other': 'En attente',
    });
    return '$_temp0';
  }

  @override
  String get modToolsLogInToEnable => 'Reconnectez-vous pour y accéder';

  @override
  String get modToolsMakeModerator => 'Attribuer le rôle de modérateur';

  @override
  String get modToolsMakeVip => 'Attribuer le statut VIP';

  @override
  String get modToolsMarker => 'Ajouter un repère';

  @override
  String get modToolsMarkerAdd => 'Ajouter';

  @override
  String get modToolsMarkerLabel => 'Description (facultative)';

  @override
  String get modToolsMarkerTitle => 'Ajouter un repère';

  @override
  String modToolsModeratorCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modérateurs',
      one: '$count modérateur',
    );
    return '$_temp0';
  }

  @override
  String get modToolsModerators => 'Modérateurs';

  @override
  String get modToolsMonitor => 'Surveiller ses messages';

  @override
  String get modToolsMoreActions => 'Autres actions de modération';

  @override
  String modToolsOutcomeLabel({required int number}) {
    return 'Résultat $number';
  }

  @override
  String get modToolsPermittedTerms => 'Termes autorisés';

  @override
  String get modToolsPollDuration => 'Durée';

  @override
  String get modToolsPollEnd => 'Terminer le sondage';

  @override
  String get modToolsPollEndMessage =>
      'Le vote s’arrête maintenant et les résultats s’affichent.';

  @override
  String get modToolsPollEndTitle => 'Terminer le sondage ?';

  @override
  String get modToolsPollEnded => 'Sondage terminé.';

  @override
  String get modToolsPollLive => 'Sondage en cours';

  @override
  String get modToolsPollStart => 'Lancer le sondage';

  @override
  String get modToolsPollStarted => 'Sondage lancé.';

  @override
  String get modToolsPolls => 'Sondages';

  @override
  String get modToolsPollsCaption => 'Posez une question au chat.';

  @override
  String get modToolsPredictionCancel => 'Annuler la prédiction';

  @override
  String get modToolsPredictionCancelMessage =>
      'Tous les participants récupèrent leurs points de chaîne.';

  @override
  String get modToolsPredictionCancelTitle => 'Annuler la prédiction ?';

  @override
  String get modToolsPredictionLive => 'Prédiction en cours';

  @override
  String get modToolsPredictionLock => 'Verrouiller';

  @override
  String get modToolsPredictionLockMessage =>
      'Plus personne ne pourra participer. Ce verrouillage est définitif.';

  @override
  String get modToolsPredictionLockTitle => 'Verrouiller la prédiction ?';

  @override
  String get modToolsPredictionLocked => 'Prédiction verrouillée';

  @override
  String get modToolsPredictionPickWinner => 'Choisir ce résultat';

  @override
  String modToolsPredictionPoints({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString points',
      one: '$countString point',
    );
    return '$_temp0';
  }

  @override
  String get modToolsPredictionResolve => 'Confirmer le résultat';

  @override
  String modToolsPredictionResolveMessage({required String outcome}) {
    return '« $outcome » l’emporte. Les points de chaîne reviennent aux participants qui l’ont choisi.';
  }

  @override
  String get modToolsPredictionResolveTitle => 'Confirmer le résultat ?';

  @override
  String get modToolsPredictionStart => 'Lancer la prédiction';

  @override
  String get modToolsPredictionStarted => 'Prédiction lancée.';

  @override
  String modToolsPredictionUpdated({required String state}) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'locked': 'Prédiction verrouillée.',
      'resolved': 'Résultat confirmé.',
      'canceled': 'Prédiction annulée.',
      'other': 'Prédiction mise à jour.',
    });
    return '$_temp0';
  }

  @override
  String modToolsPredictionUsers({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '$count participant',
    );
    return '$_temp0';
  }

  @override
  String get modToolsPredictionWindow => 'Durée pour participer';

  @override
  String get modToolsPredictions => 'Prédictions';

  @override
  String get modToolsPredictionsCaption =>
      'Laissez le chat miser des points de chaîne.';

  @override
  String get modToolsQuestionLabel => 'Intitulé';

  @override
  String get modToolsRaid => 'Lancer un raid';

  @override
  String get modToolsRaidCancel => 'Annuler le raid';

  @override
  String get modToolsRaidCancelMessage => 'Vos spectateurs restent ici.';

  @override
  String get modToolsRaidCancelTitle => 'Annuler le raid ?';

  @override
  String get modToolsRaidMessage =>
      'Vos spectateurs rejoindront cette chaîne à la fin du compte à rebours.';

  @override
  String get modToolsRaidStart => 'Lancer le raid';

  @override
  String get modToolsRaidTitle => 'Lancer un raid';

  @override
  String modToolsRedemptionReward({required String reward, required int cost}) {
    final intl.NumberFormat costNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String costString = costNumberFormat.format(cost);

    String _temp0 = intl.Intl.pluralLogic(
      cost,
      locale: localeName,
      other: '$costString points',
      one: '$costString point',
    );
    return '$reward · $_temp0';
  }

  @override
  String get modToolsRefund => 'Rembourser';

  @override
  String modToolsRefundMessage({required String name, required String reward}) {
    return 'Les points dépensés pour « $reward » seront rendus à $name.';
  }

  @override
  String get modToolsRefundTitle => 'Rembourser cette demande ?';

  @override
  String get modToolsRefunded => 'Demande remboursée.';

  @override
  String get modToolsRemove => 'Retirer';

  @override
  String get modToolsRemoveModerator => 'Retirer le rôle de modérateur';

  @override
  String modToolsRemoveTag({required String tag}) {
    return 'Retirer $tag';
  }

  @override
  String modToolsRemoveTermMessage({required String term}) {
    return 'Les messages contenant « $term » pourront de nouveau apparaître dans le chat.';
  }

  @override
  String get modToolsRemoveTermTitle => 'Retirer ce terme bloqué ?';

  @override
  String get modToolsRemoveVip => 'Retirer le statut VIP';

  @override
  String modToolsRequestedOn({required String date}) {
    return 'Envoyée le $date';
  }

  @override
  String get modToolsRestrict => 'Restreindre';

  @override
  String modToolsRestrictMessage({required String name}) {
    return 'Seuls les modérateurs verront les messages envoyés par $name.';
  }

  @override
  String get modToolsRestrictTitle => 'Restreindre cet utilisateur ?';

  @override
  String get modToolsRewardQueueWeb => 'File complète des récompenses';

  @override
  String get modToolsRewardRequests => 'Demandes de récompenses';

  @override
  String get modToolsRewardRequestsCaption =>
      'Twitch ne permet à cette application de gérer que les récompenses créées dans ONSET. La file complète est sur twitch.tv.';

  @override
  String get modToolsRewardRequestsEmpty => 'Aucune demande en attente';

  @override
  String modToolsRoleConfirmMessage({
    required String change,
    required String name,
  }) {
    String _temp0 = intl.Intl.selectLogic(change, {
      'addModerator': '$name pourra modérer ce chat.',
      'removeModerator': '$name ne pourra plus modérer ce chat.',
      'addVip': '$name recevra le badge VIP.',
      'removeVip': '$name perdra le badge VIP.',
      'other': 'Le rôle changera pour $name.',
    });
    return '$_temp0';
  }

  @override
  String modToolsRoleConfirmTitle({required String change}) {
    String _temp0 = intl.Intl.selectLogic(change, {
      'addModerator': 'Attribuer le rôle de modérateur ?',
      'removeModerator': 'Retirer le rôle de modérateur ?',
      'addVip': 'Attribuer le statut VIP ?',
      'removeVip': 'Retirer le statut VIP ?',
      'other': 'Modifier le rôle ?',
    });
    return '$_temp0';
  }

  @override
  String get modToolsSave => 'Enregistrer';

  @override
  String modToolsSeconds({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count s',
      one: '$count s',
    );
    return '$_temp0';
  }

  @override
  String get modToolsSectionChannel => 'Votre chaîne';

  @override
  String get modToolsSectionChat => 'Outils du chat';

  @override
  String get modToolsSectionLive => 'En direct';

  @override
  String get modToolsShieldMode => 'Mode bouclier';

  @override
  String get modToolsShieldModeDetail =>
      'Vos protections prédéfinies, en un geste';

  @override
  String get modToolsShieldModeOn => 'Mode bouclier activé';

  @override
  String get modToolsShoutout => 'Faire une dédicace';

  @override
  String get modToolsShoutoutDetail =>
      'Faire découvrir une autre chaîne au chat';

  @override
  String get modToolsShoutoutSend => 'Envoyer';

  @override
  String get modToolsShoutoutTitle => 'Faire une dédicace';

  @override
  String get modToolsShoutoutUser => 'Faire une dédicace';

  @override
  String get modToolsShowActionsInChat =>
      'Afficher les actions de modération dans le chat';

  @override
  String get modToolsStreamInfo => 'Modifier les infos du live';

  @override
  String get modToolsStreamInfoCaption => 'Titre, catégorie et tags';

  @override
  String get modToolsStreamInfoSaved => 'Infos du live enregistrées.';

  @override
  String get modToolsStreamTitleLabel => 'Titre';

  @override
  String get modToolsTagInvalid =>
      'Un tag ne peut contenir que des lettres et des chiffres (25 caractères au maximum).';

  @override
  String get modToolsTagLabel => 'Ajouter un tag';

  @override
  String modToolsTagLimit({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Un live peut avoir jusqu’à $count tags.',
      one: 'Un live peut avoir jusqu’à $count tag.',
    );
    return '$_temp0';
  }

  @override
  String get modToolsTags => 'Tags';

  @override
  String get modToolsTermLabel => 'Terme ou expression';

  @override
  String get modToolsTermTemporary => 'Temporaire';

  @override
  String get modToolsTitle => 'Outils de modération';

  @override
  String get modToolsUnbanCaption =>
      'Utilisateurs bannis qui demandent à revenir.';

  @override
  String modToolsUnbanDialogMessage({
    required String decision,
    required String name,
  }) {
    String _temp0 = intl.Intl.selectLogic(decision, {
      'approved':
          'Le bannissement sera levé pour $name. Vous pouvez ajouter une note à son intention.',
      'denied':
          'Le bannissement est maintenu pour $name. Vous pouvez ajouter une note à son intention.',
      'other': 'Vous pouvez ajouter une note pour $name.',
    });
    return '$_temp0';
  }

  @override
  String modToolsUnbanDialogTitle({required String decision}) {
    String _temp0 = intl.Intl.selectLogic(decision, {
      'approved': 'Accepter la demande ?',
      'denied': 'Refuser la demande ?',
      'other': 'Répondre à la demande ?',
    });
    return '$_temp0';
  }

  @override
  String get modToolsUnbanEmpty => 'Aucune demande de débannissement';

  @override
  String get modToolsUnbanNoteLabel => 'Note (facultative)';

  @override
  String get modToolsUnbanRequests => 'Demandes de débannissement';

  @override
  String modToolsUnbanResolved({
    required String decision,
    required String name,
  }) {
    String _temp0 = intl.Intl.selectLogic(decision, {
      'approved': 'Demande acceptée : $name.',
      'denied': 'Demande refusée : $name.',
      'other': 'Demande traitée : $name.',
    });
    return '$_temp0';
  }

  @override
  String get modToolsUnmonitor => 'Arrêter la surveillance';

  @override
  String get modToolsUnrestrict => 'Lever la restriction';

  @override
  String get modToolsUserActionsTitle => 'Actions de modération';

  @override
  String get modToolsUserLabel => 'Nom d’utilisateur';

  @override
  String modToolsUserPill({required String pill}) {
    String _temp0 = intl.Intl.selectLogic(pill, {
      'banned': 'Bannissement',
      'timedOut': 'Exclusion temporaire',
      'warned': 'Avertissement',
      'monitored': 'Sous surveillance',
      'restricted': 'Restriction',
      'other': 'Signalement',
    });
    return '$_temp0';
  }

  @override
  String modToolsVipCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count VIP',
      one: '$count VIP',
    );
    return '$_temp0';
  }

  @override
  String get modToolsVips => 'VIP';

  @override
  String modToolsVotes({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString votes',
      one: '$countString vote',
    );
    return '$_temp0';
  }

  @override
  String chatModBanned({required String name}) {
    return 'Vous avez banni $name.';
  }

  @override
  String chatModTimedOut({required String name, required String duration}) {
    return 'Vous avez exclu $name pendant $duration.';
  }

  @override
  String chatModUntimedOut({required String name}) {
    return 'Exclusion temporaire levée : $name.';
  }

  @override
  String chatModUnbanned({required String name}) {
    return 'Vous avez débanni $name.';
  }

  @override
  String chatModWarned({required String name}) {
    return 'Vous avez averti $name.';
  }

  @override
  String get chatModMessageDeleted => 'Message supprimé.';

  @override
  String get chatModCleared => 'Vous avez effacé le chat.';

  @override
  String chatNoticeBanned({required String name}) {
    return 'Bannissement définitif : $name.';
  }

  @override
  String chatNoticeTimedOut({required String name}) {
    return 'Exclusion temporaire : $name.';
  }

  @override
  String chatNoticeTimedOutFor({
    required String name,
    required String duration,
  }) {
    return 'Exclusion temporaire ($duration) : $name.';
  }

  @override
  String chatServerNotice({required String notice}) {
    String _temp0 = intl.Intl.selectLogic(notice, {
      'rateLimit':
          'Impossible d’envoyer votre message. Vous envoyez des messages trop vite.',
      'duplicate':
          'Impossible d’envoyer votre message. Il est identique à un message envoyé il y a moins de 30 secondes.',
      'subsOnly':
          'Impossible d’envoyer votre message. Le chat est en mode abonnés uniquement : abonnez-vous à la chaîne pour écrire.',
      'emoteOnly':
          'Impossible d’envoyer votre message. Le chat est en mode emotes uniquement.',
      'uniqueChat':
          'Impossible d’envoyer votre message. Le chat est en mode chat unique et votre message n’est pas original.',
      'followRequired':
          'Impossible d’envoyer votre message. Le chat est en mode followers uniquement : suivez la chaîne pour écrire.',
      'followedTooRecently':
          'Impossible d’envoyer votre message. Vous ne suivez pas cette chaîne depuis assez longtemps pour écrire.',
      'verifiedEmail':
          'Impossible d’envoyer votre message. Cette chaîne exige une adresse e-mail vérifiée : vérifiez la vôtre dans les paramètres de sécurité de Twitch.',
      'verifiedPhone':
          'Impossible d’envoyer votre message. Cette chaîne exige un numéro de téléphone vérifié : vérifiez le vôtre dans les paramètres de sécurité de Twitch.',
      'emailAliasBanned':
          'Impossible d’envoyer votre message. Votre adresse e-mail est bannie de cette chaîne.',
      'phoneAliasBanned':
          'Impossible d’envoyer votre message. Votre numéro de téléphone est banni de cette chaîne.',
      'channelSuspended': 'Cette chaîne n’existe pas ou est suspendue.',
      'accountSuspended':
          'Impossible d’envoyer votre message. Votre compte est suspendu.',
      'channelBlocked':
          'Impossible d’envoyer votre message. Votre compte n’est pas en règle sur cette chaîne.',
      'userRestricted':
          'Impossible d’envoyer votre message. Votre compte ne peut pas envoyer de messages pour le moment. En savoir plus sur appeals.twitch.tv.',
      'channelRestricted':
          'Impossible d’envoyer votre message. Cette chaîne ne peut pas recevoir de messages pour le moment.',
      'invalidReply':
          'Impossible d’envoyer votre réponse. Il n’est pas possible de répondre à ce message.',
      'unexpected': 'Impossible d’envoyer votre message. Réessayez.',
      'badCharacters':
          'Impossible d’envoyer votre message. Il contient trop de caractères que Twitch ne peut pas traiter.',
      'rejectedBySettings':
          'Impossible d’envoyer votre message. Il est contraire aux paramètres de modération de la chaîne.',
      'tooManyChats':
          'Trop de chats sont ouverts en même temps. Quittez-en un pour rejoindre celui-ci.',
      'warned':
          'Impossible d’envoyer votre message. Vous avez reçu un avertissement d’un modérateur : confirmez-en la lecture sur twitch.tv pour écrire de nouveau.',
      'banned':
          'Bannissement définitif : vous ne pouvez plus écrire dans ce chat.',
      'followersOnNow': 'Le chat est maintenant en mode followers uniquement.',
      'noPermission': 'Vous n’avez pas l’autorisation de faire cela.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String chatServerNoticeTimedOut({required String wait}) {
    return 'Exclusion temporaire : vous pourrez écrire de nouveau dans $wait.';
  }

  @override
  String chatServerNoticeSlowMode({required String wait}) {
    return 'Impossible d’envoyer votre message. Le chat est en mode lent : vous pourrez écrire de nouveau dans $wait.';
  }

  @override
  String chatServerNoticeUnknownCommand({required String command}) {
    return 'Commande inconnue : $command.';
  }

  @override
  String chatNoticeOwnMessageDeleted({required String message}) {
    return 'Votre message a été supprimé : « $message ».';
  }

  @override
  String get chatRestrictionBanned => 'Bannissement définitif';

  @override
  String get chatRestrictionTimedOut => 'Exclusion temporaire';

  @override
  String chatRestrictionTimedOutFor({required String wait}) {
    return 'Exclusion temporaire · $wait';
  }

  @override
  String chatRestrictionSlow({required String wait}) {
    return 'Mode lent · encore $wait';
  }

  @override
  String get chatRestrictionEmoteOnly => 'Mode emotes uniquement';

  @override
  String get chatRestrictionSubscribersOnly => 'Mode abonnés uniquement';

  @override
  String get chatRestrictionFollowersOnly => 'Followers uniquement';

  @override
  String chatRestrictionFollowersFor({required String duration}) {
    return 'Followers depuis $duration';
  }

  @override
  String chatRestrictionAccount({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'verifiedEmail': 'E-mail vérifié requis',
      'verifiedPhone': 'Téléphone vérifié requis',
      'emailAliasBanned': 'E-mail banni ici',
      'phoneAliasBanned': 'Téléphone banni ici',
      'accountRestricted': 'Compte restreint',
      'channelRestricted': 'Chat suspendu ici',
      'followRequired': 'Suivez la chaîne',
      'warned': 'Avertissement reçu',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String chatNewMessages({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux messages',
      one: '$count nouveau message',
    );
    return '$_temp0';
  }

  @override
  String get chatResumeScroll => 'Revenir en bas';

  @override
  String get chatHistoricalMessage => 'Message de l’historique';

  @override
  String chatSentFromCurrent({required String name}) {
    return 'Envoyé depuis la chaîne $name (celle-ci)';
  }

  @override
  String chatSentFrom({required String name}) {
    return 'Envoyé depuis la chaîne $name';
  }

  @override
  String get chatMessageDeletedInline => '<message supprimé>';

  @override
  String get chatDeletedUser => 'Utilisateur supprimé';

  @override
  String get chatFilteredWord => 'Mot filtré';

  @override
  String chatCheerSemantics({required String prefix, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$prefix $count Bits',
      one: '$prefix $count Bit',
    );
    return '$_temp0';
  }

  @override
  String chatEmoteStackWith({required String emotes}) {
    return 'avec $emotes';
  }

  @override
  String chatEmoteBy({required String name}) {
    return 'par $name';
  }

  @override
  String chatBadgeExplainer({required String kind}) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'broadcaster': 'Diffuse sur cette chaîne.',
      'moderator': 'Modère le chat de cette chaîne.',
      'leadModerator': 'Dirige l’équipe de modération de cette chaîne.',
      'vip': 'A reçu le statut de VIP sur cette chaîne.',
      'subscriber':
          'Abonnement à cette chaîne en cours ; le badge évolue avec l’ancienneté de l’abonnement.',
      'founder': 'Fait partie des premiers abonnés de cette chaîne.',
      'bits': 'A envoyé des Bits sur cette chaîne ; le badge indique le total.',
      'bitsLeader':
          'Fait partie des personnes qui envoient le plus de Bits sur cette chaîne.',
      'subGifter':
          'A offert des abonnements sur cette chaîne ; le badge indique combien.',
      'subGiftLeader':
          'Fait partie des personnes qui offrent le plus d’abonnements sur cette chaîne.',
      'partner': 'Partenaire Twitch.',
      'staff': 'Travaille chez Twitch.',
      'premium': 'A un abonnement Prime Gaming.',
      'turbo': 'A un abonnement Twitch Turbo.',
      'artist': 'Crée des illustrations pour cette chaîne.',
      'noAudio': 'Regarde sans le son.',
      'noVideo': 'Écoute sans la vidéo.',
      'predictions':
          'Participe à la prédiction en cours ; le badge indique la réponse choisie.',
      'hypeTrain': 'A participé à un Hype Train sur cette chaîne.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String chatBadgeExplainerElsewhere({
    required String kind,
    required String channel,
  }) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'broadcaster': 'Diffuse sur la chaîne $channel.',
      'moderator': 'Modère le chat de la chaîne $channel.',
      'leadModerator': 'Dirige l’équipe de modération de la chaîne $channel.',
      'vip': 'A reçu le statut de VIP sur la chaîne $channel.',
      'subscriber':
          'Abonnement à la chaîne $channel en cours ; le badge évolue avec l’ancienneté de l’abonnement.',
      'founder': 'Fait partie des premiers abonnés de la chaîne $channel.',
      'bits':
          'A envoyé des Bits sur la chaîne $channel ; le badge indique le total.',
      'bitsLeader':
          'Fait partie des personnes qui envoient le plus de Bits sur la chaîne $channel.',
      'subGifter':
          'A offert des abonnements sur la chaîne $channel ; le badge indique combien.',
      'subGiftLeader':
          'Fait partie des personnes qui offrent le plus d’abonnements sur la chaîne $channel.',
      'artist': 'Crée des illustrations pour la chaîne $channel.',
      'predictions':
          'Participe à la prédiction en cours de la chaîne $channel ; le badge indique la réponse choisie.',
      'hypeTrain': 'A participé à un Hype Train sur la chaîne $channel.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get chatCopyName => 'Copier le nom';

  @override
  String get chatCopyImageUrl => 'Copier l’URL de l’image';

  @override
  String get chatOpenInBrowser => 'Ouvrir dans le navigateur';

  @override
  String get chatMessageCopied => 'Message copié';

  @override
  String get chatCopyMessage => 'Copier le message';

  @override
  String get chatCopyMessageAndPaste => 'Copier et coller le message';

  @override
  String get chatReplyToMessage => 'Répondre au message';

  @override
  String get chatDeleteMessage => 'Supprimer le message';

  @override
  String get chatPinMessage => 'Épingler le message';

  @override
  String get chatUnpinMessage => 'Désépingler';

  @override
  String chatModPinChanged({required String state}) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'pinned': 'Message épinglé pendant 20 minutes.',
      'other': 'Message désépinglé.',
    });
    return '$_temp0';
  }

  @override
  String get chatFirstMessage => 'Premier message';

  @override
  String get chatHighlightedMessage => 'Message mis en avant';

  @override
  String chatCheeredIn({required String channel}) {
    return 'Bits envoyés sur la chaîne $channel';
  }

  @override
  String get chatSubsOnlyRedemption =>
      'Envoyé avec des points de chaîne en mode abonnés uniquement';

  @override
  String get chatAnimatedMessage => 'Message animé';

  @override
  String get chatMessageDeleted => 'Message supprimé';

  @override
  String chatMessageDeletedBy({required String moderator}) {
    return 'Supprimé par $moderator';
  }

  @override
  String chatMessageTimedOutBy({
    required String duration,
    required String moderator,
  }) {
    return 'TO $duration par $moderator';
  }

  @override
  String chatMessagePurgedBy({required String moderator}) {
    return 'Purgé par $moderator';
  }

  @override
  String chatMessageBannedBy({required String moderator}) {
    return 'Ban par $moderator';
  }

  @override
  String chatMessageModReason({required String reason}) {
    return 'Motif : « $reason »';
  }

  @override
  String get chatPermanentlyBanned => 'Bannissement définitif';

  @override
  String chatTimedOutForLength({required String duration}) {
    return 'Exclusion temporaire ($duration)';
  }

  @override
  String get chatAnnouncement => 'Annonce';

  @override
  String get chatMessageOptionsHint => 'afficher les options du message';

  @override
  String get chatCopyMessageHint => 'copier le message';

  @override
  String get chatReplies => 'Réponses';

  @override
  String get chatEmoteMenu => 'Menu des emotes';

  @override
  String get chatLogInToChat => 'Connectez-vous pour discuter';

  @override
  String get chatCancelReply => 'Annuler la réponse';

  @override
  String get chatEnterMessage => 'Envoyer un message';

  @override
  String get chatCannotChatNow => 'Envoi impossible';

  @override
  String get chatInputDisconnected => 'Chat déconnecté';

  @override
  String get chatInputConnecting => 'Connexion au chat…';

  @override
  String get chatSending => 'Envoi…';

  @override
  String get chatSend => 'Envoyer';

  @override
  String chatReplyIn({required String name}) {
    return 'Réponse · $name';
  }

  @override
  String get chatReply => 'Répondre';

  @override
  String chatInChannelDelayed({required String name, required int seconds}) {
    return '$name · délai $seconds s';
  }

  @override
  String chatDelayed({required int seconds}) {
    return 'Chat · délai $seconds s';
  }

  @override
  String chatInChannel({required String name}) {
    return 'Chat · $name';
  }

  @override
  String get chatInputPlaceholder => 'Envoyer un message';

  @override
  String get chatMoreOptions => 'Plus d’options';

  @override
  String chatCharactersLeft({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count caractères restants',
      one: '$count caractère restant',
    );
    return '$_temp0';
  }

  @override
  String get chatColorUpdated => 'Couleur du pseudo modifiée !';

  @override
  String get chatColorUpdateFailed =>
      'Impossible de modifier la couleur du pseudo. Réessayez.';

  @override
  String get chatDetailsChatOnly => 'Chat seul';

  @override
  String get chatDetailsShowVideo => 'Afficher la vidéo';

  @override
  String get chatDetailsRefreshAssets => 'Actualiser les emotes et les badges';

  @override
  String get chatDetailsUsernameColor => 'Couleur du pseudo';

  @override
  String get chatDetailsPointsPollsPredictions =>
      'Points de chaîne, sondages et prédictions';

  @override
  String get chatDetailsOpensTwitchChat => 'Ouvre le chat sur twitch.tv';

  @override
  String get chatDetailsTwitchChat => 'Chat Twitch';

  @override
  String get chatDetailsOpensTwitch => 'Ouvre twitch.tv';

  @override
  String get chatDetailsPreferences => 'Préférences';

  @override
  String get chatDetailsHideOffensive => 'Masquer les propos choquants';

  @override
  String get chatDetailsGiftSub => 'Offrir un abonnement';

  @override
  String get chatDetailsModes => 'Modes du chat';

  @override
  String get chatDetailsModesDetail => 'Lent, followers, effacer le chat…';

  @override
  String get chatDetailsChatters => 'Utilisateurs dans le chat';

  @override
  String get chatDetailsAddChat => 'Ajouter un chat';

  @override
  String get chatDetailsSleepTimer => 'Minuteur de mise en veille';

  @override
  String get chatSave => 'Enregistrer';

  @override
  String get chatColorPreview => 'Voici à quoi ressemblera votre pseudo';

  @override
  String chatColorName({required String color}) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'blue': 'Bleu',
      'blue_violet': 'Bleu-violet',
      'cadet_blue': 'Bleu cadet',
      'chocolate': 'Chocolat',
      'coral': 'Corail',
      'dodger_blue': 'Bleu Dodger',
      'firebrick': 'Rouge brique',
      'golden_rod': 'Verge d’or',
      'green': 'Vert',
      'hot_pink': 'Rose vif',
      'orange_red': 'Rouge orangé',
      'red': 'Rouge',
      'sea_green': 'Vert océan',
      'spring_green': 'Vert printemps',
      'yellow_green': 'Jaune-vert',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get chatModesAnyFollower => 'Tous les followers';

  @override
  String get chatModesClearTitle => 'Effacer le chat ?';

  @override
  String get chatModesClearMessage =>
      'Tous les messages sont supprimés pour tout le monde.';

  @override
  String get chatClear => 'Effacer';

  @override
  String get chatModesModerator => 'Modérateur';

  @override
  String chatBadgeModeratorBot({required String moderator}) {
    return '$moderator (bot)';
  }

  @override
  String chatModesSlowWait({required int seconds}) {
    return '$seconds s entre les messages';
  }

  @override
  String get chatModesClearChat => 'Effacer le chat';

  @override
  String chatModePill({required String mode}) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'emoteOnly': 'Emotes uniquement',
      'followers': 'Followers uniquement',
      'slow': 'Mode lent',
      'subscribers': 'Abonnés uniquement',
      'uniqueChat': 'Chat unique',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String chatModeExplainer({required String mode}) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'emoteOnly': 'Les messages ne peuvent contenir que des emotes.',
      'followersNow': 'Seuls les followers peuvent écrire dans le chat.',
      'followers':
          'Seuls les followers peuvent écrire dans le chat, après avoir suivi la chaîne pendant la durée indiquée.',
      'slow': 'Chacun doit attendre la durée indiquée entre deux messages.',
      'subscribers': 'Seuls les abonnés peuvent écrire dans le chat.',
      'uniqueChat':
          'Chaque message doit être unique : les messages répétés sont refusés.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get chatChattersFilter => 'Filtrer les utilisateurs';

  @override
  String chatChattersFound({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString utilisateurs trouvés',
      one: '$countString utilisateur trouvé',
    );
    return '$_temp0';
  }

  @override
  String get chatChattersNone => 'Aucun utilisateur trouvé';

  @override
  String get chatChattersNoMatch => 'Aucun utilisateur correspondant';

  @override
  String get gifTab => 'GIF';

  @override
  String get gifSearchHint => 'Rechercher sur GIPHY';

  @override
  String get gifPoweredBy => 'Powered by GIPHY';

  @override
  String get gifSendTitle => 'Envoyer ce GIF ?';

  @override
  String get gifSendDisclosure =>
      'Tout le chat le verra. Vous êtes responsable des GIF que vous envoyez : respectez les règles de la communauté de Twitch.';

  @override
  String get gifSend => 'Envoyer';

  @override
  String gifSendResult({required String status, required int seconds}) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Vous pourrez envoyer un autre GIF dans $seconds secondes.',
      one: 'Vous pourrez envoyer un autre GIF dans $seconds seconde.',
    );
    String _temp1 = intl.Intl.selectLogic(status, {
      'cooldown': '$_temp0',
      'refused': 'Twitch a refusé ce GIF.',
      'integrityRefused':
          'Le contrôle anti-robot de Twitch a refusé cette action. Connectez une session Twitch dans Paramètres › Compte, puis réessayez.',
      'signedOut': 'Reconnectez-vous pour envoyer des GIF depuis ONSET.',
      'other': 'Impossible d’envoyer le GIF. Réessayez.',
    });
    return '$_temp1';
  }

  @override
  String get gifUnavailable => 'Les GIF ne sont pas disponibles dans ce chat.';

  @override
  String get gifSubscribersOnly =>
      'Vous ne pouvez pas encore envoyer de GIF dans ce chat. Sur cette chaîne, les GIF sont un avantage réservé aux abonnés.';

  @override
  String get gifLoadFailed =>
      'Impossible de charger les GIF. Réessayez dans un instant.';

  @override
  String get gifNoResults => 'Aucun GIF trouvé. Essayez une autre recherche.';

  @override
  String get emoteMenuRecent => 'Récentes';

  @override
  String get emoteMenuClearRecent => 'Effacer les emotes récentes';

  @override
  String get chatAnimatedEmotesCallout =>
      'Vous pouvez désactiver les emotes animées dans Paramètres › Chat.';

  @override
  String get chatAnimatedEmotesCalloutShow => 'Me montrer';

  @override
  String get emoteMenuRecentCleared => 'Emotes récentes effacées';

  @override
  String get emoteMenuNoRecent => 'Aucune emote récente';

  @override
  String emoteMenuLocked({required String name}) {
    return '$name, verrouillée';
  }

  @override
  String emoteMenuAnimated({required String name}) {
    return '$name, emote animée';
  }

  @override
  String get emoteMenuRemoveRecent => 'Retirer des emotes récentes';

  @override
  String emoteMenuFollowerInfo({required String channel}) {
    return 'Les emotes de follower ne peuvent être utilisées que dans le chat de la chaîne $channel.';
  }

  @override
  String get emoteLimitedTime => 'Emote à durée limitée';

  @override
  String get emoteMenuChannel => 'Chaîne';

  @override
  String get emoteMenuGlobal => 'Globales';

  @override
  String get emoteMenuUnlocked => 'Débloquées';

  @override
  String get emoteMenuOther => 'Autres';

  @override
  String chatHeldDecision({required String decision}) {
    String _temp0 = intl.Intl.selectLogic(decision, {
      'approved': 'Les modérateurs ont approuvé votre message retenu',
      'denied': 'Les modérateurs ont refusé votre message retenu',
      'other': 'Votre message retenu ne peut plus être examiné',
    });
    return '$_temp0';
  }

  @override
  String chatHeldQuoted({required String decision, required String quote}) {
    return '$decision : « $quote »';
  }

  @override
  String get chatAddChatSearchFailed => 'Impossible de rechercher les chaînes';

  @override
  String get chatAddChatTitle => 'Ajouter un chat';

  @override
  String get chatAddChatSearch => 'Rechercher une chaîne';

  @override
  String get chatAddChatPrompt => 'Recherchez la chaîne à ajouter';

  @override
  String get chatAddChatNoChannels => 'Aucune chaîne trouvée';

  @override
  String get chatTabsSplit => 'Séparer les chats';

  @override
  String get chatTabsMerge => 'Fusionner les chats chargés';

  @override
  String get chatTabsDisconnect => 'Déconnecter';

  @override
  String get chatTabsRemove => 'Retirer';

  @override
  String get chatTabsOptions => 'Options de l’onglet';

  @override
  String get chatTabsMaximum => '10 chats ouverts au maximum';

  @override
  String get chatTabsAlreadyOpen =>
      'Cette chaîne est déjà ouverte : son chat est affiché';

  @override
  String get chatUserWhisper => 'Chuchoter';

  @override
  String get chatUserProfile => 'Profil';

  @override
  String get chatUserNoRecentMessages => 'Aucun message récent';

  @override
  String get chatUserRecentMessages => 'Messages récents';

  @override
  String chatUserBadgeMonths({required String name, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name · $count mois',
      one: '$name · $count mois',
    );
    return '$_temp0';
  }

  @override
  String chatUserAccountCreated({required String date}) {
    return 'Compte créé le $date';
  }

  @override
  String chatUserFollowingSince({required String date}) {
    return 'Suit la chaîne depuis le $date';
  }

  @override
  String get chatUserMessageHistory => 'Historique des messages';

  @override
  String chatUserMessageCount({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString messages sur cette chaîne',
      one: '$countString message sur cette chaîne',
    );
    return '$_temp0';
  }

  @override
  String chatUserMessageCountMore({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Plus de $countString messages sur cette chaîne',
      one: 'Plus de $countString message sur cette chaîne',
    );
    return '$_temp0';
  }

  @override
  String chatUserTimeoutCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count TO',
      one: '$count TO',
    );
    return '$_temp0';
  }

  @override
  String chatUserTimeoutCountMore({required int count}) {
    return '$count+ TO';
  }

  @override
  String chatUserBanCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bans',
      one: '$count ban',
    );
    return '$_temp0';
  }

  @override
  String chatUserBanCountMore({required int count}) {
    return '$count+ bans';
  }

  @override
  String chatUserCardCounts({required String start, required String next}) {
    return '$start · $next';
  }

  @override
  String get chatUserNoMessageHistory => 'Aucun message sur cette chaîne';

  @override
  String get chatUserMessageHistoryEnd => 'Aucun message plus ancien';

  @override
  String get chatUserMessageHistoryLoading =>
      'Chargement des messages plus anciens';

  @override
  String get chatFilteredTitle => 'Message masqué';

  @override
  String get chatFilteredBody =>
      'Ce message a été masqué par vos filtres du chat. L’afficher quand même ?';

  @override
  String get chatFilteredShow => 'Afficher le message';

  @override
  String get chatRulesTitle => 'Règles du chat';

  @override
  String get chatRulesHeading => 'Règles du chat';

  @override
  String get chatRulesAccept => 'J’ai compris';

  @override
  String chatRaidWelcomeSemantics({
    required String from,
    required String target,
  }) {
    return 'Vous avez rejoint le raid de la chaîne $from. Bienvenue dans le chat de la chaîne $target';
  }

  @override
  String chatRaidWelcomeFrom({required String name}) {
    return 'Vous avez rejoint le raid de la chaîne $name';
  }

  @override
  String chatRaidWelcomeTo({required String name}) {
    return 'Bienvenue dans le chat de la chaîne $name';
  }

  @override
  String chatGiftRecipientsReceived({
    required int received,
    required int count,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$received sur $count destinataires',
      one: '$received sur $count destinataire',
    );
    return '$_temp0';
  }

  @override
  String chatGiftRecipients({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count destinataires',
      one: '$count destinataire',
    );
    return '$_temp0';
  }

  @override
  String chatGiftRecipientsMore({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count autres',
      one: '+$count autre',
    );
    return '$_temp0';
  }

  @override
  String get chatAnonymousGifter => 'Anonyme';

  @override
  String get chatLinkUntitledClip => 'Clip sans titre';

  @override
  String get chatLinkUntitled => 'Sans titre';

  @override
  String get chatLinkClip => 'Clip';

  @override
  String get chatLinkVideo => 'Vidéo';

  @override
  String chatLinkViews({required int count, required String views}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$views vues',
      one: '$views vue',
    );
    return '$_temp0';
  }

  @override
  String chatModBarBanTitle({required String name}) {
    return 'Bannir $name ?';
  }

  @override
  String get chatModBarBan => 'Bannir';

  @override
  String chatModBarWarnTitle({required String name}) {
    return 'Avertir $name';
  }

  @override
  String get chatModBarWarn => 'Avertir';

  @override
  String get chatModBarPurge => '1 seconde (purge)';

  @override
  String get chatModBarTimeout => 'Exclure temporairement';

  @override
  String get chatModBarTimeoutShort => 'Exclure';

  @override
  String get chatModBarUnban => 'Débannir';

  @override
  String get chatModBarReason => 'Motif';

  @override
  String get chatModBarReasonOptional => 'Motif (facultatif)';

  @override
  String get pointsChannelPoints => 'Points de chaîne';

  @override
  String get pointsLogInForBalance => 'Connectez-vous pour voir votre solde.';

  @override
  String get pointsWebTokenForBalance =>
      'Pour afficher votre solde, ONSET a besoin de votre session web Twitch. Déconnectez-vous puis reconnectez-vous pour la relier.';

  @override
  String get pointsPredictionOpen => 'Prédiction ouverte';

  @override
  String get pointsPredictionLocked => 'Prédiction verrouillée';

  @override
  String get pointsRewards => 'Récompenses';

  @override
  String get pointsNoRewards => 'Cette chaîne n’a configuré aucune récompense.';

  @override
  String get pointsStreakNote =>
      'C’est Twitch qui compte les séries : regardez chaque live de la chaîne pour garder la vôtre.';

  @override
  String get streakHelpTitle => 'Où est ma série de visionnage ?';

  @override
  String get streakHelpBody =>
      'Twitch compte les lives que vous regardez à la suite sur cette chaîne. Une série s’affiche ici une fois comptée par Twitch, ce qui peut prendre quelques minutes après le début d’un live. Si vous manquez un live, la série est suspendue jusqu’au suivant, et le regarder en direct la sauve. Une chaîne peut aussi désactiver les séries : aucune ne démarre alors chez elle.';

  @override
  String get pointsBonusBlocked =>
      'Le contrôle anti-robot de Twitch a refusé le bonus. Connectez une session Twitch dans Paramètres › Compte, puis rouvrez la chaîne.';

  @override
  String get pointsBonusBlockedTvSession =>
      'Twitch a refusé le bonus avec l’erreur « failed integrity check ». Rouvrez la chaîne dans quelques minutes pour réessayer.';

  @override
  String get pointsCollectBonus => 'Récupérer le bonus';

  @override
  String pointsOutcomeTotals({required String points, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$points · $count participants',
      one: '$points · $count participant',
    );
    return '$_temp0';
  }

  @override
  String pointsBetOn({required String title, required String odds}) {
    return 'Miser sur $title, rapporte $odds fois la mise';
  }

  @override
  String pointsBetOnUnknown({required String title}) {
    return 'Miser sur $title, gain inconnu';
  }

  @override
  String get pointsTapToBet => 'Appuyez sur une issue pour miser.';

  @override
  String get pointsBetHeading => 'MISER SUR';

  @override
  String pointsBalance({required String points}) {
    return 'Solde : $points';
  }

  @override
  String pointsNeedAtLeast({required int points}) {
    return 'Il faut au moins $points points pour miser.';
  }

  @override
  String get pointsStake => 'Mise';

  @override
  String get pointsMax => 'Max';

  @override
  String get pointsField => 'Points';

  @override
  String get pointsNoOdds => 'Pas encore de cote.';

  @override
  String pointsPaysAbout({required String odds}) {
    return 'Rapporte environ $odds × si cette issue gagne (évolue avec chaque mise).';
  }

  @override
  String pointsBetAmount({required String points, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Miser $points points',
      one: 'Miser $points point',
    );
    return '$_temp0';
  }

  @override
  String get pointsBet => 'Miser';

  @override
  String pointsOdds({required String odds}) {
    return '$odds ×';
  }

  @override
  String pointsSpend({required String points}) {
    return 'Dépenser $points points ?';
  }

  @override
  String get pointsYourMessage => 'Votre message';

  @override
  String get pointsRedeem => 'Échanger';

  @override
  String pointsRedeemed({required String reward}) {
    return 'Récompense échangée : « $reward »';
  }

  @override
  String pointsRedeemRefused({required String code}) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'NOT_FOUND': 'Cette récompense n’existe plus.',
      'FORBIDDEN':
          'Vous ne pouvez pas échanger cette récompense sur cette chaîne.',
      'NOT_ENOUGH_POINTS':
          'Vous n’avez pas assez de points pour cette récompense.',
      'PROPERTIES_MISMATCH':
          'Cette récompense vient de changer. Vérifiez-la, puis réessayez.',
      'DUPLICATE_TRANSACTION': 'Cet échange a déjà été effectué.',
      'TRANSACTION_IN_PROGRESS': 'Cet échange est déjà en cours.',
      'DISABLED': 'Le streamer a désactivé cette récompense.',
      'STREAM_NOT_LIVE':
          'Cette récompense ne peut être échangée que pendant un live.',
      'MAX_PER_STREAM': 'Cette récompense est épuisée pour ce live.',
      'USER_BANNED':
          'Un bannissement sur cette chaîne vous empêche d’échanger des récompenses.',
      'CHANNEL_SETTINGS':
          'Votre message contient une expression bloquée par cette chaîne.',
      'MESSAGE_IS_COMMAND': 'Votre message ne peut pas commencer par « / ».',
      'MAX_PER_USER_PER_STREAM':
          'Vous avez atteint le nombre d’échanges autorisé pour cette récompense pendant ce live.',
      'GLOBAL_COOLDOWN':
          'Cette récompense n’est pas encore disponible. Réessayez dans un instant.',
      'other': 'Twitch a refusé : $code',
    });
    return '$_temp0';
  }

  @override
  String pointsRewardCooldown({required String time}) {
    return 'Disponible dans $time';
  }

  @override
  String get pointsRewardPaused => 'En pause';

  @override
  String get pointsRewardSoldOut => 'Épuisé pour ce live';

  @override
  String pointsRewardMissing({required int count, required String points}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il vous manque $points points',
      one: 'Il vous manque $points point',
    );
    return '$_temp0';
  }

  @override
  String pointsResult({required String status, required String reason}) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'success': 'C’est fait.',
      'integrityRefused':
          'Le contrôle anti-robot de Twitch a refusé cette action. Connectez une session Twitch dans Paramètres › Compte, puis réessayez.',
      'tvSessionRefused':
          'Twitch a refusé cette action avec l’erreur « failed integrity check ». Réessayez dans quelques minutes.',
      'tvSessionExpired':
          'Votre session Twitch a expiré. Reconnectez-la, puis réessayez.',
      'notAuthenticated':
          'Twitch a refusé la connexion. Reconnectez-vous pour dépenser des points.',
      'network':
          'Impossible de joindre Twitch. Vérifiez votre solde avant de réessayer : l’action a peut-être abouti.',
      'other': 'Twitch a refusé : $reason',
    });
    return '$_temp0';
  }

  @override
  String get pointsBusy => 'Déjà en cours.';

  @override
  String get pointsNoReason => 'aucune raison donnée';

  @override
  String pointsAutomaticReward({required String type}) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'highlight': 'Mettre mon message en avant',
      'randomEmote': 'Débloquer une emote d’abonné au hasard',
      'chosenEmote': 'Choisir une emote à débloquer',
      'modifiedEmote': 'Modifier une seule emote',
      'subOnlyMessage': 'Envoyer un message en mode abonnés uniquement',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get streakSaveTitle =>
      'Continuez à regarder pour sauver votre série de visionnage !';

  @override
  String streakSaveLive({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Regardez ce live pour sauver votre série actuelle de $count lives.',
      one: 'Regardez ce live pour sauver votre série actuelle de $count live.',
    );
    return '$_temp0';
  }

  @override
  String get streakExpiringTitle => 'Votre série de visionnage expire bientôt';

  @override
  String streakExpiring({required String name, required String time}) {
    return 'Regardez la chaîne $name dans les $time pour sauver votre série !';
  }

  @override
  String streakYour({required int value}) {
    return 'Votre série de visionnage : $value';
  }

  @override
  String streakOneMore({required int count, required String points}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore 1 live pour gagner $points points de chaîne en bonus',
      one: 'Encore 1 live pour gagner $points point de chaîne en bonus',
    );
    return '$_temp0';
  }

  @override
  String streakReached({
    required int count,
    required int next,
    required String points,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vous avez atteint une série de $next lives et gagné $points points de chaîne en bonus',
      one:
          'Vous avez atteint une série de $next lives et gagné $points point de chaîne en bonus',
    );
    return '$_temp0';
  }

  @override
  String streakReach({
    required int count,
    required int next,
    required String points,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Atteignez une série de $next lives pour gagner $points points de chaîne en bonus',
      one:
          'Atteignez une série de $next lives pour gagner $points point de chaîne en bonus',
    );
    return '$_temp0';
  }

  @override
  String emoteUnlockHint({required String how}) {
    String _temp0 = intl.Intl.selectLogic(how, {
      'global': 'Disponible pour tout le monde sur Twitch.',
      'owned': 'Vous pouvez l’utiliser.',
      'follow': 'Suivez cette chaîne pour l’utiliser.',
      'bits': 'Envoyez des Bits sur cette chaîne pour la débloquer.',
      'subscribe': 'Abonnez-vous à cette chaîne pour l’utiliser.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String emoteUnlockTier({required int tier}) {
    return 'Abonnez-vous à cette chaîne au niveau $tier pour l’utiliser.';
  }

  @override
  String emoteTypeName({required String type}) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'twitchBits': 'Emote de Bits Twitch',
      'twitchFollower': 'Emote de follower Twitch',
      'twitchSub': 'Emote d’abonné Twitch',
      'twitchGlobal': 'Emote globale Twitch',
      'twitchUnlocked': 'Emote Twitch débloquée',
      'twitchChannel': 'Emote de chaîne Twitch',
      'ffzGlobal': 'Emote globale FrankerFaceZ',
      'ffzChannel': 'Emote de chaîne FrankerFaceZ',
      'bttvGlobal': 'Emote globale BetterTTV',
      'bttvChannel': 'Emote de chaîne BetterTTV',
      'bttvShared': 'Emote partagée BetterTTV',
      'sevenTVGlobal': 'Emote globale 7TV',
      'sevenTVChannel': 'Emote de chaîne 7TV',
      'sevenTVPersonal': 'Emote personnelle 7TV',
      'bttvPersonal': 'Emote personnelle BetterTTV',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String badgeTypeName({required String type}) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'twitch': 'Badge Twitch',
      'bttv': 'Badge BetterTTV',
      'ffz': 'Badge FrankerFaceZ',
      'sevenTV': 'Badge 7TV',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String noticeSubscribed({
    required String plan,
    required String name,
    required int tier,
  }) {
    String _temp0 = intl.Intl.selectLogic(plan, {
      'prime': 'Abonnement : $name (Prime Gaming).',
      'tier': 'Abonnement : $name (niveau $tier).',
      'other': 'Abonnement : $name.',
    });
    return '$_temp0';
  }

  @override
  String noticeResubscribed({
    required String plan,
    required String name,
    required int tier,
  }) {
    String _temp0 = intl.Intl.selectLogic(plan, {
      'prime': 'Réabonnement : $name (Prime Gaming).',
      'tier': 'Réabonnement : $name (niveau $tier).',
      'other': 'Réabonnement : $name.',
    });
    return '$_temp0';
  }

  @override
  String noticeSubStreak({required int months, required int streak}) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months mois d’abonnement, série de $streak mois en cours !',
      one: '$months mois d’abonnement, série de $streak mois en cours !',
    );
    return '$_temp0';
  }

  @override
  String noticeSubMonths({required int months}) {
    return '$months mois d’abonnement !';
  }

  @override
  String noticeGiftedSub({
    required String tiered,
    required String gifter,
    required int tier,
    required String recipient,
  }) {
    String _temp0 = intl.Intl.selectLogic(tiered, {
      'yes': '$gifter a offert un abonnement de niveau $tier à $recipient !',
      'other': '$gifter a offert un abonnement à $recipient !',
    });
    return '$_temp0';
  }

  @override
  String noticeGiftedMonthsTier({
    required String gifter,
    required String months,
    required String tier,
    required String recipient,
  }) {
    return '$gifter a offert $months d’abonnement de $tier à $recipient !';
  }

  @override
  String noticeGiftedMonths({
    required String gifter,
    required String months,
    required String recipient,
  }) {
    return '$gifter a offert un abonnement de $months à $recipient !';
  }

  @override
  String noticeGiftMonths({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois',
      one: '$count mois',
    );
    return '$_temp0';
  }

  @override
  String noticeGiftMonthsShort({required int count}) {
    return '$count mois';
  }

  @override
  String noticeGiftTier({required int tier}) {
    return 'niveau $tier';
  }

  @override
  String get noticeGiftFirst =>
      'C’est son premier abonnement offert sur la chaîne !';

  @override
  String noticeGiftCount({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Son total sur la chaîne : $countString abonnements offerts !';
  }

  @override
  String noticeCommunityGift({
    required String tiered,
    required int count,
    required String gifter,
    required int tier,
    required String channel,
    required String end,
  }) {
    String _temp0 = intl.Intl.selectLogic(end, {'more': '.', 'other': ' !'});
    String _temp1 = intl.Intl.selectLogic(end, {'more': '.', 'other': ' !'});
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$gifter offre $count abonnements de niveau $tier à la communauté de la chaîne $channel$_temp0',
      one:
          '$gifter offre $count abonnement de niveau $tier à la communauté de la chaîne $channel$_temp1',
    );
    String _temp3 = intl.Intl.selectLogic(end, {'more': '.', 'other': ' !'});
    String _temp4 = intl.Intl.selectLogic(end, {'more': '.', 'other': ' !'});
    String _temp5 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$gifter offre $count abonnements à la communauté de la chaîne $channel$_temp3',
      one:
          '$gifter offre $count abonnement à la communauté de la chaîne $channel$_temp4',
    );
    String _temp6 = intl.Intl.selectLogic(tiered, {
      'yes': '$_temp2',
      'other': '$_temp5',
    });
    return '$_temp6';
  }

  @override
  String get noticeCommunityGiftFirst =>
      'C’est son premier abonnement offert sur la chaîne !';

  @override
  String noticeCommunityGiftTotal({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Son total sur la chaîne : $countString abonnements offerts !';
  }

  @override
  String noticeExtendedSub({
    required String tiered,
    required String name,
    required int tier,
    required String month,
  }) {
    String _temp0 = intl.Intl.selectLogic(tiered, {
      'yes':
          '$name a prolongé son abonnement de niveau $tier jusqu’en $month !',
      'other': '$name a prolongé son abonnement jusqu’en $month !',
    });
    return '$_temp0';
  }

  @override
  String noticeRaid({required String name, required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name lance un raid avec $countString spectateurs !',
      one: '$name lance un raid avec $countString spectateur !',
    );
    return '$_temp0';
  }

  @override
  String noticeSubMultiMonth({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois payés d’avance.',
      one: '$count mois payé d’avance.',
    );
    return '$_temp0';
  }

  @override
  String noticeGiftRedeemed({
    required int month,
    required int total,
    required String gifter,
  }) {
    return 'Mois $month sur $total d’un abonnement offert par $gifter.';
  }

  @override
  String noticeGiftRedeemedAnonymous({required int month, required int total}) {
    return 'Mois $month sur $total d’un abonnement offert anonymement.';
  }

  @override
  String noticeGiftPaidUpgrade({required String name, required String gifter}) {
    return '$name prolonge l’abonnement offert par $gifter !';
  }

  @override
  String noticeGiftPaidUpgradeAnonymous({required String name}) {
    return '$name prolonge un abonnement offert anonymement !';
  }

  @override
  String noticePayForward({
    required String name,
    required String gifter,
    required String recipient,
  }) {
    return '$name offre à son tour un abonnement à $recipient, après celui offert par $gifter !';
  }

  @override
  String noticePayForwardCommunity({
    required String name,
    required String gifter,
  }) {
    return '$name offre à son tour un abonnement à la communauté, après celui offert par $gifter !';
  }

  @override
  String noticeSponsorBonus({required String sponsor, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$sponsor ajoute $count abonnements offerts en bonus !',
      one: '$sponsor ajoute $count abonnement offert en bonus !',
    );
    return '$_temp0';
  }

  @override
  String noticeRewardGift({required String name, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Grâce à $name, $count autres spectateurs reçoivent une récompense !',
      one: 'Grâce à $name, $count autre spectateur reçoit une récompense !',
    );
    return '$_temp0';
  }

  @override
  String noticeWatchStreak({required String name, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Série de visionnage de $count lives pour $name !',
      one: 'Série de visionnage de $count live pour $name !',
    );
    return '$_temp0';
  }

  @override
  String noticeWatchStreakPoints({required int points}) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$pointsString points de chaîne gagnés.',
      one: '$pointsString point de chaîne gagné.',
    );
    return '$_temp0';
  }

  @override
  String noticeCharity({
    required String name,
    required String amount,
    required String charity,
  }) {
    return '$name a fait un don de $amount à $charity !';
  }

  @override
  String get vodCopyLinkAtTime => 'Copier le lien à ce moment';

  @override
  String get vodGoToTime => 'Aller à un moment';

  @override
  String vodGoToTimeInvalid({required String end}) {
    return 'Saisissez un moment entre 0:00 et $end.';
  }

  @override
  String get vodGoToTimeGo => 'Y aller';

  @override
  String get vodKindArchive => 'Ancienne diffusion';

  @override
  String get vodKindHighlight => 'Temps fort';

  @override
  String get vodKindUpload => 'Mise en ligne';

  @override
  String vodPlaybackRate({required String rate}) {
    return '$rate ×';
  }

  @override
  String get vodLinkCopied => 'Lien copié';

  @override
  String get vodShare => 'Partager';

  @override
  String get vodOpenChannel => 'Ouvrir la chaîne';

  @override
  String vodSpeedPill({required String rate}) {
    return 'Vitesse $rate';
  }

  @override
  String get vodSpeedPillNormal => 'Vitesse normale';

  @override
  String vodQualityPill({required String quality}) {
    return 'Qualité $quality';
  }

  @override
  String get vodQualityPillAuto => 'Qualité auto';

  @override
  String get vodQualityPillAudioOnly => 'Qualité audio uniquement';

  @override
  String vodCaptionsState({required String state}) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'on': 'Sous-titres, activés',
      'other': 'Sous-titres, désactivés',
    });
    return '$_temp0';
  }

  @override
  String get vodLegendMuted => 'Passages sans son (droits d’auteur)';

  @override
  String get vodLegendDoubleTap =>
      'Appuyez deux fois sur un côté pour reculer ou avancer de 10 s';

  @override
  String get vodLegendUpNext => 'Lecture automatique de la vidéo suivante';

  @override
  String vodLegendUpNextWhen({required String autoplay}) {
    return 'Lecture automatique de la vidéo suivante · $autoplay';
  }

  @override
  String get vodSeek => 'Position de lecture';

  @override
  String vodSeekValue({required String position, required String duration}) {
    return '$position sur $duration';
  }

  @override
  String get vodUpNext => 'À suivre';

  @override
  String vodUpNextSeconds({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count s',
      one: 'dans $count s',
    );
    return '$_temp0';
  }

  @override
  String vodUpNextSimilar({required String channel}) {
    return '$channel · Suggestion';
  }

  @override
  String get vodPlayNow => 'Lire maintenant';

  @override
  String get vodReplayTitle => 'Rediffusion du chat';

  @override
  String get vodReplaySynced => 'synchronisé';

  @override
  String get vodReplayEmotesNote =>
      'Les emotes 7TV, BTTV et FFZ sont celles que la chaîne utilise aujourd’hui : elles peuvent différer de celles de la diffusion.';

  @override
  String get vodReplayEmotesAbout =>
      'À propos des emotes dans les rediffusions';

  @override
  String get vodReplayNotForUploads =>
      'Les mises en ligne n’ont pas de rediffusion du chat';

  @override
  String get vodReplayUnavailable =>
      'La rediffusion du chat n’est pas disponible pour cette vidéo';

  @override
  String get vodReplayNoMessages => 'Aucun message à ce moment de la vidéo';

  @override
  String get vodReplayLoading => 'Chargement de la rediffusion du chat…';

  @override
  String get whisperOtherAccount =>
      'Cette conversation appartient à un autre compte.';

  @override
  String whisperTooLong({required int max}) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Les chuchotements sont limités à $maxString caractères.';
  }

  @override
  String get whisperLogInAgain =>
      'Reconnectez-vous pour chuchoter depuis cette application.';

  @override
  String get whisperFailedUnexpected =>
      'Impossible de chuchoter (erreur inattendue).';

  @override
  String notifGoLiveTitle({required String name}) {
    return '$name est en direct';
  }

  @override
  String notifStreamBody({required String title, required String category}) {
    return '$category · $title';
  }

  @override
  String notifGoLiveMore({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres chaînes sont en direct',
      one: '$count autre chaîne est en direct',
    );
    return '$_temp0';
  }

  @override
  String get notifGoLivePaused => 'Notifications de live en pause';

  @override
  String notifMentionTitle({required String sender, required String channel}) {
    return '$sender vous mentionne dans le chat de la chaîne $channel';
  }

  @override
  String notifReminderTitle({required String name}) {
    return 'Le live de la chaîne $name commence';
  }

  @override
  String get notifReminderUntitled => 'Live sans titre';

  @override
  String get notifChannelGoLive => 'Lives des chaînes suivies';

  @override
  String get notifChannelGoLiveDescription =>
      'Quand une chaîne que vous suivez lance un live';

  @override
  String get notifChannelMentions => 'Mentions dans le chat';

  @override
  String get notifChannelMentionsDescription =>
      'Quand quelqu’un vous mentionne dans un chat ouvert en arrière-plan';

  @override
  String get notifChannelReminders => 'Rappels de lives';

  @override
  String get notifChannelRemindersDescription =>
      'Quand commence un live prévu pour lequel vous avez activé un rappel';

  @override
  String get mediaChannel => 'Lecture en cours';

  @override
  String get mediaPlay => 'Lire';

  @override
  String get mediaPause => 'Mettre en pause';

  @override
  String get mediaStop => 'Arrêter';

  @override
  String get authMissingPermissionsTitle => 'Autorisations manquantes';

  @override
  String get authMissingPermissions =>
      'Votre session ne dispose pas de toutes les autorisations nécessaires. Reconnectez-vous pour continuer.';

  @override
  String get authSessionExpiredTitle => 'Session expirée';

  @override
  String get authSessionExpired =>
      'Votre session a expiré. Reconnectez-vous pour continuer.';

  @override
  String get authLogIn => 'Se connecter';

  @override
  String get whispersNew => 'Nouveau chuchotement';

  @override
  String get whispersNewSearch => 'Rechercher une personne';

  @override
  String whispersNewNoMatch({required String query}) {
    return 'Personne ne correspond à « $query ».';
  }

  @override
  String get whispersNewFailed =>
      'Impossible de lancer la recherche. Vérifiez votre connexion, puis réessayez.';

  @override
  String get whisperMore => 'Options de la conversation';

  @override
  String get whisperMute => 'Couper les notifications';

  @override
  String get whisperUnmute => 'Réactiver les notifications';

  @override
  String get whisperMuted => 'Notifications coupées';

  @override
  String get whisperArchive => 'Archiver';

  @override
  String get whisperUnarchive => 'Désarchiver';

  @override
  String whispersArchived({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Conversations archivées ($count)',
      one: 'Conversation archivée ($count)',
    );
    return '$_temp0';
  }

  @override
  String get whisperHide => 'Masquer la conversation';

  @override
  String get whisperHideConfirmTitle => 'Masquer cette conversation ?';

  @override
  String whisperHideConfirmMessage({required String name}) {
    return 'Vos chuchotements avec $name seront retirés de cette application. Un nouveau chuchotement ouvrira une nouvelle conversation.';
  }

  @override
  String get whisperHideConfirm => 'Masquer';

  @override
  String get blockReasonTitle => 'Motif (facultatif)';

  @override
  String get blockReasonHarassment => 'Harcèlement';

  @override
  String get blockReasonSpam => 'Spam';

  @override
  String get blockReasonOther => 'Autre';

  @override
  String goLiveBellLevelTitle({required String name}) {
    return 'Notifications de live pour $name';
  }

  @override
  String get goLiveBellAll => 'Tous les lives';

  @override
  String get goLiveBellNone => 'Aucune';

  @override
  String get settingsPageNotInterested => 'Chaînes masquées';

  @override
  String get editProfileTitle => 'Modifier le profil';

  @override
  String editProfileRefused({required String code}) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'DISPLAY_NAME_CHANGE_AGAIN':
          'Vous ne pouvez pas encore changer à nouveau votre nom affiché.',
      'DISPLAY_NAME_NOT_AVAILABLE': 'Ce nom affiché n’est pas disponible.',
      'DISPLAY_NAME_ONLY_CAP':
          'Votre nom affiché ne peut différer de votre nom d’utilisateur que par les majuscules et minuscules.',
      'DISPLAY_NAME_TOO_LONG': 'Ce nom affiché est trop long.',
      'DISPLAY_NAME_TOO_SHORT': 'Ce nom affiché est trop court.',
      'INVALID_CHARS_IN_DISPLAY_NAME':
          'Ce nom affiché contient des caractères refusés par Twitch.',
      'DESCRIPTION_FAILED_MODERATION': 'Cette bio n’a pas passé la modération.',
      'DESCRIPTION_TOO_LONG': 'Cette bio est trop longue.',
      'LOGIN_CHANGE_COOLDOWN':
          'Vous ne pouvez pas encore changer à nouveau votre nom d’utilisateur.',
      'LOGIN_CHANGE_EMAIL_VERIFIED':
          'Vérifiez votre adresse e-mail sur twitch.tv pour changer de nom d’utilisateur.',
      'LOGIN_CONTAINS_INVALID_CHARACTERS':
          'Ce nom d’utilisateur contient des caractères refusés par Twitch.',
      'LOGIN_TOO_LONG': 'Ce nom d’utilisateur est trop long.',
      'LOGIN_TOO_SHORT': 'Ce nom d’utilisateur est trop court.',
      'LOGIN_UNAVAILABLE': 'Ce nom d’utilisateur n’est pas disponible.',
      'FAILED_TITLE_MODERATION': 'Ce titre n’a pas passé la modération.',
      'INVALID_URL': 'Twitch n’accepte pas ce lien.',
      'TITLE_TOO_LONG': 'Ce titre est trop long.',
      'TOO_MANY':
          'Vous avez déjà le maximum de liens sociaux autorisé par Twitch.',
      'NOT_FOUND': 'Ce lien social n’existe plus.',
      'REAUTH_NEEDED':
          'Reconnectez-vous sur twitch.tv pour faire cette modification.',
      'REQUESTS_THROTTLED': 'Trop de modifications. Réessayez plus tard.',
      'TOO_MANY_REQUESTS': 'Trop de modifications. Réessayez plus tard.',
      'other': 'Twitch a refusé cette modification.',
    });
    return '$_temp0';
  }

  @override
  String get editProfileAbout => 'Profil';

  @override
  String get editProfileDisplayName => 'Nom affiché';

  @override
  String editProfileDisplayNameHelp({required String login}) {
    return 'Votre nom affiché peut différer de $login par les majuscules et minuscules. Certains noms en caractères non latins ne peuvent plus être changés pendant 60 jours.';
  }

  @override
  String get editProfileDisplayNameSaved => 'Nom affiché modifié';

  @override
  String get editProfileUsername => 'Nom d’utilisateur';

  @override
  String get editProfileUsernameHelp =>
      'Votre nom d’utilisateur est l’adresse de votre chaîne. Vous pouvez le changer une fois tous les 60 jours.';

  @override
  String get editProfileUsernameRules =>
      'Utilisez de 3 à 25 lettres, chiffres ou tirets bas, sans commencer par un tiret bas.';

  @override
  String get editProfileUsernameCheck => 'Vérifier la disponibilité';

  @override
  String get editProfileUsernameAvailable =>
      'Ce nom d’utilisateur est disponible.';

  @override
  String get editProfileUsernameTaken =>
      'Ce nom d’utilisateur n’est pas disponible.';

  @override
  String get editProfileUsernameUnknown =>
      'Impossible de vérifier ce nom d’utilisateur. Twitch le vérifiera lors du changement.';

  @override
  String get editProfileContinue => 'Continuer';

  @override
  String editProfileUsernameConfirmTitle({required String login}) {
    return 'Changer votre nom d’utilisateur en $login ?';
  }

  @override
  String get editProfileUsernameConfirmBody =>
      'L’adresse de votre chaîne change aussitôt, et vous ne pourrez plus changer votre nom d’utilisateur pendant 60 jours.';

  @override
  String get editProfileUsernameChange => 'Changer de nom d’utilisateur';

  @override
  String editProfileUsernameSaved({required String login}) {
    return 'Vous êtes maintenant $login.';
  }

  @override
  String get editProfileUsernameNotYet =>
      'Vous avez changé de nom d’utilisateur récemment. Vous ne pouvez pas encore le changer à nouveau.';

  @override
  String editProfileUsernameNotUntil({required String date}) {
    return 'Vous avez changé de nom d’utilisateur récemment. Vous pourrez le changer à nouveau le $date.';
  }

  @override
  String get editProfileBio => 'Bio';

  @override
  String get editProfileBioEmpty => 'Aucune bio pour l’instant';

  @override
  String get editProfileBioSaved => 'Bio modifiée';

  @override
  String get editProfileLinks => 'Liens vers les réseaux sociaux';

  @override
  String get editProfileLinkAdd => 'Ajouter un lien social';

  @override
  String get editProfileLinkEdit => 'Modifier le lien social';

  @override
  String get editProfileLinkTitle => 'Titre';

  @override
  String get editProfileLinkUrl => 'Lien';

  @override
  String get editProfileLinkSaved => 'Liens sociaux modifiés';

  @override
  String get editProfileLinkDelete => 'Supprimer';

  @override
  String editProfileLinkDeleteTitle({required String title}) {
    return 'Supprimer $title ?';
  }

  @override
  String get editProfileLinkDeleteBody =>
      'Il ne s’affichera plus sur votre chaîne.';

  @override
  String get editProfileLinkDeleted => 'Lien social supprimé';

  @override
  String get editProfileLinksFull =>
      'Vous avez 5 liens sociaux, le maximum autorisé par Twitch.';

  @override
  String get editProfileLinksUnavailable =>
      'Impossible de charger vos liens sociaux.';

  @override
  String get editProfileUnavailable =>
      'Impossible de charger votre profil depuis Twitch. Vous pouvez toujours le modifier sur twitch.tv.';

  @override
  String get editProfileOnTwitch => 'Modifier sur twitch.tv';

  @override
  String get editProfileSave => 'Enregistrer';

  @override
  String get editProfileFailed =>
      'Impossible d’enregistrer cette modification.';

  @override
  String get editProfileIntegrity =>
      'Twitch a refusé cette modification depuis l’application. Faites-la plutôt sur twitch.tv.';

  @override
  String get editProfileSignedOut =>
      'Reconnectez-vous pour modifier votre profil.';

  @override
  String notInterestedCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chaînes masquées',
      one: '$count chaîne masquée',
    );
    return '$_temp0';
  }

  @override
  String get notInterestedEmpty => 'Aucune chaîne masquée';

  @override
  String get notInterestedNote =>
      'Les chaînes marquées « Ça ne m’intéresse pas » dans l’onglet En direct n’y apparaissent plus tant que vous ne les réaffichez pas ici.';

  @override
  String get notInterestedRestore => 'Réafficher';

  @override
  String notInterestedRestoreName({required String name}) {
    return 'Réafficher $name';
  }

  @override
  String get searchSuggestions => 'Suggestions';

  @override
  String get profileTrailer => 'Bande-annonce';

  @override
  String profileTrailerOpen({required String title}) {
    return 'Lire la bande-annonce : $title';
  }

  @override
  String get profileTeams => 'Équipes';

  @override
  String teamMembersCount({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString membres',
      one: '$countString membre',
    );
    return '$_temp0';
  }

  @override
  String get teamLiveNow => 'En direct';

  @override
  String get teamMembers => 'Membres';

  @override
  String get teamFailed => 'Impossible de charger cette équipe.';

  @override
  String scheduleVacation({required String start, required String end}) {
    return 'En pause du $start au $end. Le planning reprendra ensuite.';
  }

  @override
  String get scheduleWeekly => 'Chaque semaine';

  @override
  String get scheduleRepeatsWeekly => 'Se répète chaque semaine';

  @override
  String get scheduleShareSlot => 'Partager ce live';

  @override
  String get settingsClipDiscovery => 'Clips des chaînes';

  @override
  String get clipDiscoveryAll => 'Tous les clips';

  @override
  String get clipDiscoveryFeatured => 'Mis en avant uniquement';

  @override
  String get settingsHideViewerCount => 'Masquer le nombre de spectateurs';

  @override
  String get settingsStreamPreviews => 'Aperçus des lives';

  @override
  String get settingsStreamPreviewsDetail =>
      'Lit la chaîne affichée dans l’onglet En direct avant que vous ne l’ouvriez.';

  @override
  String get settingsMutePreviews => 'Lancer les aperçus sans le son';

  @override
  String get settingsDataSaver => 'Économiseur de données';

  @override
  String get settingsDataSaverDetail =>
      'Sur les données mobiles, les lives démarrent en 480p au maximum et les aperçus ne sont pas lus. Vous pouvez toujours choisir une autre qualité.';

  @override
  String get settingsAlertsOverLandscapeVideo =>
      'Alertes sur la vidéo en paysage';

  @override
  String get settingsAlertsOverLandscapeVideoDetail =>
      'Désactivé, le mode paysage affiche une ligne dans le chat à la place, et rien ne couvre le live.';

  @override
  String get followedSortRecommended => 'Recommandées';

  @override
  String followedVideosNew({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouvelles vidéos',
      one: '$count nouvelle vidéo',
    );
    return '$_temp0';
  }

  @override
  String get followedBrowseChannels => 'Parcourir les chaînes';

  @override
  String get shareTitle => 'Partager';

  @override
  String get shareSendToChat => 'Envoyer dans le chat';

  @override
  String shareSendToChannelChat({required String name}) {
    return 'Envoyer dans le chat de $name';
  }

  @override
  String get shareSendAsWhisper => 'Envoyer en chuchotement';

  @override
  String get shareOther => 'Plus d’options…';

  @override
  String shareSentToChat({required String name}) {
    return 'Lien envoyé dans le chat de $name.';
  }

  @override
  String get shareChatLogInAgain =>
      'Reconnectez-vous pour envoyer des liens dans le chat depuis ici.';

  @override
  String get shareChatFailed => 'Impossible d’envoyer le lien dans le chat.';

  @override
  String shareWhisperSent({required String name}) {
    return 'Lien chuchoté à $name.';
  }

  @override
  String get newFeaturePill => 'Nouveau';

  @override
  String get pointsIntroTitle => 'Points de chaîne';

  @override
  String get pointsIntroBody =>
      'Chaque chaîne a ses propres points. Vous les gagnez en regardant, et vous les dépensez en récompenses et en prédictions sur cette chaîne.';

  @override
  String get pointsIntroGotIt => 'Compris';

  @override
  String get pointsHowToEarn => 'Comment gagner des points';

  @override
  String get pointsEarnWatch =>
      'Regardez le live : des points s’accumulent régulièrement tant qu’il est en cours.';

  @override
  String get pointsEarnBonus =>
      'Récupérez le bonus quand il apparaît dans le chat.';

  @override
  String get pointsEarnStreak =>
      'Entretenez une série de visionnage en revenant à chaque live.';

  @override
  String get pointsEarnFollow => 'Suivez la chaîne.';

  @override
  String get pointsEarnRaid => 'Participez à un raid lancé par la chaîne.';

  @override
  String get pointsEarnSubscriber =>
      'Les abonnés gagnent davantage pour tout ce qui précède.';

  @override
  String get pointsEarnNote => 'Chaque chaîne fixe ses propres montants.';

  @override
  String get settingsReplayPointsIntro =>
      'Revoir la présentation des points de chaîne';

  @override
  String get settingsReplayPointsIntroDetail =>
      'Elle s’affichera la prochaine fois que vous ouvrirez les points d’une chaîne.';

  @override
  String get settingsPointsIntroReset =>
      'La présentation s’affichera de nouveau.';

  @override
  String get settingsAutoClaimBonus => 'Récupérer le bonus automatiquement';

  @override
  String get settingsAutoClaimBonusDetail =>
      'Quand le bonus apparaît, ONSET le récupère pour vous sans toucher l’écran.';

  @override
  String get feedbackPromptTitle => 'ONSET vous plaît ?';

  @override
  String get feedbackPromptMessage =>
      'Dites-nous ce qui fonctionne et ce qui coince. Vos retours vont sur la page GitHub du projet, où vous pouvez signaler un bug ou proposer une idée.';

  @override
  String get feedbackPromptSend => 'Donner mon avis';

  @override
  String get feedbackPromptLater => 'Plus tard';

  @override
  String get feedbackPromptNever => 'Ne plus demander';

  @override
  String get settingsSendFeedback => 'Envoyer un avis';

  @override
  String get settingsTwitchHelp => 'Aide et assistance Twitch';

  @override
  String get settingsTwitchProfile => 'Modifier le profil';

  @override
  String get settingsTwitchProfileDetail =>
      'Nom affiché, bio, photo – sur twitch.tv';

  @override
  String get settingsTwitchNotifications => 'E-mails et notifications';

  @override
  String get settingsTwitchNotificationsDetail =>
      'Ce que Twitch vous envoie par e-mail ou en notification – sur twitch.tv';

  @override
  String get settingsTwitchFamilyCenter => 'Espace famille';

  @override
  String get settingsTwitchFamilyCenterDetail =>
      'Outils de supervision parentale – sur twitch.tv';

  @override
  String get settingsTwitchSubscriptions => 'Mes abonnements';

  @override
  String get settingsTwitchSubscriptionsDetail =>
      'Gérer vos abonnements – sur twitch.tv';

  @override
  String get settingsTwitchDrops => 'Inventaire des drops';

  @override
  String get settingsTwitchDropsDetail =>
      'Récompenses gagnées en regardant – sur twitch.tv';

  @override
  String get settingsTwitchTurbo => 'Twitch Turbo';

  @override
  String get settingsTwitchTurboDetail =>
      'Visionnage sans publicité – sur twitch.tv';

  @override
  String get settingsTwitchPrime => 'Prime Gaming';

  @override
  String get settingsTwitchPrimeDetail =>
      'Votre abonnement mensuel gratuit – sur twitch.tv';

  @override
  String get settingsTwitchRecap => 'Bilan de l’année';

  @override
  String get settingsTwitchRecapDetail =>
      'Votre année sur Twitch – sur twitch.tv';

  @override
  String get settingsTwitchSignup => 'Créer un autre compte';

  @override
  String get settingsTwitchSignupDetail =>
      'Un nouveau compte Twitch – sur twitch.tv';

  @override
  String get settingsTwitchDeleteAccount => 'Désactiver ou supprimer le compte';

  @override
  String get settingsTwitchDeleteAccountDetail =>
      'Fermer votre compte Twitch – sur twitch.tv';

  @override
  String get reportOnTwitch => 'Signaler';

  @override
  String get chatReportMessage => 'Signaler le message';

  @override
  String get chatReportEmote => 'Signaler l’emote';

  @override
  String get clipReport => 'Signaler';

  @override
  String get modToolsModView => 'Vue modérateur';

  @override
  String get clipFromPastBroadcast => 'Issu d’une diffusion passée';

  @override
  String streamCheckBackSoon({required String name}) {
    return '$name est hors ligne. Revenez bientôt !';
  }

  @override
  String get streamCheckBackSoonGeneric =>
      'Cette chaîne est hors ligne. Revenez bientôt !';

  @override
  String get streamOfflineLoadFailed => 'Impossible de charger cette chaîne.';

  @override
  String get goalKindSubs => 'Objectif d’abonnements';

  @override
  String get goalKindSubPoints => 'Objectif de points d’abonnement';

  @override
  String get goalKindNewSubs => 'Objectif de nouveaux abonnements';

  @override
  String get goalKindNewSubPoints => 'Objectif de nouveaux points d’abonnement';

  @override
  String get goalKindFollowers => 'Objectif de followers';

  @override
  String get goalKindBits => 'Objectif de Bits';

  @override
  String get goalKindOther => 'Objectif';

  @override
  String goalOrdinal({required int index, required int count}) {
    return '$index/$count';
  }

  @override
  String goalProgress({required int current, required int target}) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat targetNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return '$currentString sur $targetString';
  }

  @override
  String get goalReachedTitle => 'Objectif atteint';

  @override
  String get goalReachedBody =>
      'La chaîne a atteint cet objectif. Merci à toutes les personnes qui y ont contribué !';

  @override
  String get goalHide => 'Masquer l’objectif';

  @override
  String vodSeekValueChapter({required String value, required String chapter}) {
    return '$value, $chapter';
  }

  @override
  String searchLiveWithTag({required String tag}) {
    return 'Chaînes en direct avec le tag $tag';
  }

  @override
  String get chatGigantifiedEmote => 'Emote géante';

  @override
  String get profileTabCollections => 'Collections';

  @override
  String profileCollectionVideos({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vidéos',
      one: '$count vidéo',
    );
    return '$_temp0';
  }

  @override
  String get clipSortNewest => 'Les plus récents';

  @override
  String get clipSortOldest => 'Les plus anciens';

  @override
  String get clipPickDates => 'Choisir des dates';

  @override
  String clipDateRange({required String start, required String end}) {
    return 'Du $start au $end';
  }

  @override
  String get clipFiltersReset => 'Réinitialiser les filtres';

  @override
  String get clipsNoneLastDay => 'Aucun clip ces dernières 24 heures';

  @override
  String get clipsNoneLastWeek => 'Aucun clip ces 7 derniers jours';

  @override
  String get clipsNoneLastMonth => 'Aucun clip ces 30 derniers jours';

  @override
  String get clipsNoneAllTime => 'Aucun clip pour l’instant';

  @override
  String clipsNoneInRange({required String start, required String end}) {
    return 'Aucun clip entre le $start et le $end';
  }

  @override
  String get clipDownload => 'Télécharger';

  @override
  String get clipDownloadPreparing => 'Préparation du clip…';

  @override
  String get clipDownloadFailed => 'Impossible de télécharger ce clip.';

  @override
  String get clipAutoLabel => 'Clip auto';

  @override
  String get clipWatchPortrait => 'Version portrait';

  @override
  String get clipComments => 'Commentaires';

  @override
  String get clipCommentsFailed => 'Impossible de charger les commentaires.';

  @override
  String get clipCommentsEmpty => 'Aucun commentaire pour l’instant.';

  @override
  String get clipCommentsMore => 'Plus de commentaires';

  @override
  String clipCommentReplies({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString réponses',
      one: '$countString réponse',
    );
    return '$_temp0';
  }

  @override
  String get clipCommentHearted => 'Aimé par la chaîne';

  @override
  String get clipCommentCollapsed => 'Masqué par la communauté';

  @override
  String get clipCommentShow => 'Afficher';

  @override
  String clipCommentLikes({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString mentions « J’aime »',
      one: '$countString mention « J’aime »',
    );
    return '$_temp0';
  }

  @override
  String get clipCommentLikeFailed =>
      'Impossible de modifier votre mention « J’aime ».';

  @override
  String get clipCommentHint => 'Ajouter un commentaire…';

  @override
  String get clipCommentSend => 'Publier';

  @override
  String get clipCommentPostFailed =>
      'Impossible de publier votre commentaire.';

  @override
  String get clipCommentIntegrity =>
      'Twitch a refusé ce commentaire depuis l’application. Publiez-le plutôt sur twitch.tv.';

  @override
  String get clipCommentSignedOut =>
      'Reconnectez-vous pour publier des commentaires.';

  @override
  String clipCommentRefused({required String code}) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'BODY_TOO_LONG': 'Ce commentaire est trop long.',
      'CONTAINS_LINK': 'Les commentaires ne peuvent pas contenir de liens.',
      'FAILED_MODERATION': 'Ce commentaire n’a pas passé la modération.',
      'RATE_LIMITED': 'Vous commentez trop vite. Réessayez dans un instant.',
      'COMMENTS_DISABLED': 'Les commentaires sont désactivés pour ce clip.',
      'COMMENTS_RESTRICTED': 'Les commentaires de ce clip sont restreints.',
      'NOT_ELIGIBLE': 'Vous ne pouvez pas commenter ce clip.',
      'other': 'Twitch a refusé ce commentaire.',
    });
    return '$_temp0';
  }

  @override
  String get clipCommentSignInToPost =>
      'Connectez-vous pour publier des commentaires.';

  @override
  String get clipCommentEligibilityUnknown =>
      'Impossible de vérifier si vous pouvez commenter ce clip.';

  @override
  String get clipCommentsDisabled =>
      'Les commentaires sont désactivés pour ce clip.';

  @override
  String get clipCommentFollowFirst =>
      'Suivez cette chaîne pour commenter ses clips.';

  @override
  String clipCommentFollowLonger({required int minutes}) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other:
          'Vous devez suivre cette chaîne depuis au moins $minutesString minutes pour commenter ses clips.',
      one:
          'Vous devez suivre cette chaîne depuis au moins $minutesString minute pour commenter ses clips.',
    );
    return '$_temp0';
  }

  @override
  String get clipCommentSubscribersOnly =>
      'Seuls les abonnés peuvent commenter ce clip.';

  @override
  String get clipCommentVerifyAccount =>
      'Vérifiez votre adresse e-mail ou votre numéro de téléphone sur twitch.tv pour commenter.';

  @override
  String get clipCommentNotAllowed => 'Vous ne pouvez pas commenter ce clip.';

  @override
  String get clipStoryPrevious => 'Clip précédent';

  @override
  String get clipStoryNext => 'Clip suivant';

  @override
  String get myClipsTitle => 'Mes clips';

  @override
  String get myClipsOfMyChannel => 'Ma chaîne';

  @override
  String get myClipsMadeByMe => 'Créés par moi';

  @override
  String get myClipsSubtitle =>
      'Les clips de votre chaîne et ceux que vous avez créés';

  @override
  String get streamFilterLanguage => 'Langue';

  @override
  String streamFilterFollowSetting({required String language}) {
    return 'Comme dans les Paramètres ($language)';
  }

  @override
  String get streamFilterClear => 'Effacer les filtres';

  @override
  String get streamFilterLabel => 'Filtres';

  @override
  String get streamFilterNoMatch =>
      'Aucune chaîne en direct ne correspond à ces filtres';

  @override
  String get searchRelatedLives => 'Chaînes en direct associées';

  @override
  String get chatBubblesTitle => 'Bulles d’événements';

  @override
  String get chatBubblesDetail =>
      'Affiche les événements du chat que vous choisissez dans des bulles arrondies.';

  @override
  String get chatBubblesOff => 'Désactivées';

  @override
  String chatBubblesCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count types',
      one: '$count type',
    );
    return '$_temp0';
  }

  @override
  String get chatBubblesSubs => 'Abonnements';

  @override
  String get chatBubblesGifts => 'Abonnements offerts';

  @override
  String get chatBubblesRaids => 'Raids';

  @override
  String get chatBubblesAnnouncements => 'Annonces';

  @override
  String get chatBubblesOther => 'Autres événements';

  @override
  String get channelPrefsTitle => 'Préférences de la chaîne';

  @override
  String channelPrefsIntro({required String name}) {
    return 'Ces choix ne s’appliquent qu’à la chaîne $name.';
  }

  @override
  String get channelPrefsNotifications => 'Notifications';

  @override
  String get channelPrefsBell => 'Notifications de live';

  @override
  String channelPrefsBellDetail({required String name}) {
    return 'Recevez une notification quand la chaîne $name lance un live.';
  }

  @override
  String get channelPrefsBellOff =>
      'Activez les notifications de live dans les Paramètres pour utiliser la cloche.';

  @override
  String get channelPrefsBellLoggedOut =>
      'Connectez-vous pour recevoir les notifications de live.';

  @override
  String get channelPrefsChat => 'Chat';

  @override
  String get channelPrefsNotices => 'Afficher les événements';

  @override
  String get channelPrefsNoticesDetail =>
      'Abonnements, cadeaux, raids et annonces dans ce chat.';

  @override
  String get channelPrefsNoticesOff =>
      'Les événements sont masqués dans tous les chats (Paramètres › Chat).';

  @override
  String get channelPrefsLists => 'Listes';

  @override
  String get channelPrefsPin => 'Épingler en haut';

  @override
  String get channelPrefsPinDetail =>
      'Affiche cette chaîne en premier dans Suivis quand elle est en direct.';

  @override
  String get channelPrefsHide => 'Masquer dans Parcourir';

  @override
  String get channelPrefsHideDetail =>
      'Retire cette chaîne de Parcourir et des listes de catégories et de tags. Suivis l’affiche toujours.';

  @override
  String get userActionsChannelPrefs => 'Préférences de la chaîne';

  @override
  String pointsBitsBalance({required String bits}) {
    return 'Solde de Bits : $bits';
  }

  @override
  String pointsGiftedHere({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abonnements offerts ici depuis votre arrivée',
      one: '$count abonnement offert ici depuis votre arrivée',
    );
    return '$_temp0';
  }

  @override
  String get goalReachedDetails => 'Détails';

  @override
  String get pollVoteSend => 'Voter';

  @override
  String pollVotedFor({required String choice}) {
    return 'Vous avez voté pour $choice';
  }

  @override
  String viewerActionResult({required String status}) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'done': 'C’est fait.',
      'refused': 'Twitch a refusé.',
      'integrityRefused':
          'Le contrôle anti-robot de Twitch a refusé cette action. Connectez une session Twitch dans Paramètres › Compte, puis réessayez.',
      'signedOut': 'Reconnectez-vous pour le faire depuis ONSET.',
      'other': 'Impossible de joindre Twitch. Réessayez.',
    });
    return '$_temp0';
  }

  @override
  String get streakShareInChat => 'Partager dans le chat';

  @override
  String get streakShareDialogTitle =>
      'Partager votre série de visionnage dans le chat ?';

  @override
  String get streakSharedInChat =>
      'Votre série de visionnage a été partagée dans le chat.';

  @override
  String get chatWarningTitle => 'Confirmer la lecture de l’avertissement ?';

  @override
  String get chatWarningBody =>
      'Un modérateur vous a adressé un avertissement dans ce chat. Lisez-le dans le chat, puis confirmez sa lecture pour écrire à nouveau.';

  @override
  String get chatWarningAcknowledge => 'Confirmer la lecture';

  @override
  String resubShareTitle({required int months}) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Partagez votre abonnement de $months mois',
      one: 'Partagez votre abonnement de $months mois',
    );
    return '$_temp0';
  }

  @override
  String get resubShareBody =>
      'Twitch vous permet de l’annoncer dans ce chat, avec un message si vous le souhaitez.';

  @override
  String get resubShareDialogTitle =>
      'Partager votre abonnement dans le chat ?';

  @override
  String get resubShareMessageHint => 'Message (facultatif)';

  @override
  String get resubShareSend => 'Partager';

  @override
  String get resubSharedInChat =>
      'Votre abonnement a été partagé dans le chat.';

  @override
  String streakRecovered({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Votre série de visionnage est sauvée : $count lives d’affilée.',
      one: 'Votre série de visionnage est sauvée : $count live d’affilée.',
    );
    return '$_temp0';
  }

  @override
  String get streakExpired =>
      'Votre série de visionnage sur cette chaîne a pris fin.';

  @override
  String get leaderboardsTitle => 'Classements';

  @override
  String leaderboardsTab({required String kind}) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'cheers': 'Bits',
      'gifts': 'Abonnements offerts',
      'other': 'Autre',
    });
    return '$_temp0';
  }

  @override
  String leaderboardsPeriod({required String period}) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'day': 'Aujourd’hui',
      'week': 'Cette semaine',
      'month': 'Ce mois-ci',
      'allTime': 'Depuis toujours',
      'other': 'Récemment',
    });
    return '$_temp0';
  }

  @override
  String leaderboardsBits({required int count, required String amount}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount Bits envoyés',
      one: '$amount Bit envoyé',
    );
    return '$_temp0';
  }

  @override
  String leaderboardsGifts({required int count, required String amount}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount abonnements offerts',
      one: '$amount abonnement offert',
    );
    return '$_temp0';
  }

  @override
  String leaderboardsYourRank({required int rank}) {
    return 'Votre rang : $rank';
  }

  @override
  String get leaderboardsEmpty =>
      'Personne ne figure encore dans ce classement.';

  @override
  String get leaderboardsFailed => 'Impossible de charger les classements.';

  @override
  String get shoutoutCardEyebrow => 'Dédicace';

  @override
  String get shoutoutCardRecent => 'Catégories récentes';

  @override
  String shoutoutCardNext({required String time}) {
    return 'Prochain live : $time';
  }

  @override
  String get shoutoutCardFailed =>
      'Impossible de charger les détails de cette chaîne.';

  @override
  String get dropsCardTitle => 'Drops disponibles';

  @override
  String dropsEndsOn({required String date}) {
    return 'Se termine le $date';
  }

  @override
  String dropsMinutesLeft({required int minutes}) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes restantes',
      one: '$minutes minute restante',
    );
    return '$_temp0';
  }

  @override
  String dropsSubsProgress({required int current, required int total}) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$current sur $total abonnements',
      one: '$current sur $total abonnement',
    );
    return '$_temp0';
  }

  @override
  String get dropsClaim => 'Récupérer';

  @override
  String get dropsClaimed => 'Récupéré';

  @override
  String get dropsLocked => 'Se débloque après le Drop précédent';

  @override
  String get dropsSignInForProgress =>
      'Connectez-vous pour voir votre progression et récupérer les récompenses.';

  @override
  String get dropsProgressNote =>
      'Vous ne progressez que sur une chaîne à la fois.';

  @override
  String get dropsLinkAccount => 'Associer votre compte de jeu';

  @override
  String dropClaimResult({required String status}) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'claimed': 'Récompense récupérée.',
      'alreadyClaimed': 'Vous avez déjà récupéré cette récompense.',
      'needsAccountLink':
          'Associez d’abord votre compte de jeu, puis réessayez.',
      'expired': 'Ce Drop a expiré.',
      'limitReached': 'Vous avez atteint la limite de cette récompense.',
      'integrityRefused':
          'Le contrôle anti-robot de Twitch a refusé cette action. Connectez une session Twitch dans Paramètres › Compte, puis réessayez.',
      'signedOut': 'Reconnectez-vous pour la récupérer depuis ONSET.',
      'refused': 'Twitch a refusé cette récupération.',
      'other': 'Impossible de joindre Twitch. Réessayez.',
    });
    return '$_temp0';
  }

  @override
  String communityDropsWatch({required String channel, required int minutes}) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other:
          '$channel a activé les Drops pour la communauté ! Regardez pendant $minutes minutes pour récupérer la récompense.',
      one:
          '$channel a activé les Drops pour la communauté ! Regardez pendant $minutes minute pour récupérer la récompense.',
    );
    return '$_temp0';
  }

  @override
  String communityDropsSubs({required String channel, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$channel a activé les Drops pour la communauté ! Achetez ou offrez $count abonnements pendant le live pour obtenir la récompense.',
      one:
          '$channel a activé les Drops pour la communauté ! Achetez ou offrez $count abonnement pendant le live pour obtenir la récompense.',
    );
    return '$_temp0';
  }

  @override
  String communityDropsTurbo({required String channel}) {
    return '$channel a activé les Drops pour la communauté ! Prenez Turbo pour gagner les récompenses.';
  }

  @override
  String communityDropsSeveral({required String channel}) {
    return '$channel a activé les Drops pour la communauté ! Regardez le live et achetez des abonnements pour récupérer les récompenses.';
  }

  @override
  String get communityGoalsTitle => 'Objectifs de la communauté';

  @override
  String get communityGoalsEmpty => 'Aucun objectif de la communauté en cours.';

  @override
  String get communityGoalsFailed =>
      'Impossible de charger les objectifs de la communauté.';

  @override
  String communityGoalRaised({required int percent}) {
    return '$percent % atteint';
  }

  @override
  String communityGoalAmount({required String raised, required String needed}) {
    return '$raised points sur $needed';
  }

  @override
  String get communityGoalEnded => 'Terminé';

  @override
  String get communityGoalMaxReached =>
      'Contribution maximale atteinte pour ce live';

  @override
  String get communityGoalContribute => 'Contribuer';

  @override
  String get communityGoalContributeTitle => 'Contribuer à cet objectif';

  @override
  String communityGoalAmountHint({required String max}) {
    return 'Points (jusqu’à $max)';
  }

  @override
  String communityGoalMax({required String amount}) {
    return 'Max $amount';
  }

  @override
  String get communityGoalLogIn => 'Connectez-vous pour contribuer.';

  @override
  String goalContributionResult({required String status}) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'contributed': 'Merci ! Vos points ont été ajoutés à l’objectif.',
      'notEnoughPoints': 'Vous n’avez pas assez de points pour cela.',
      'maxPerStream':
          'Vous avez donné le maximum autorisé pour ce live. Réessayez au prochain live.',
      'notOpen': 'Cet objectif n’accepte pas de points pour le moment.',
      'refused': 'Twitch a refusé cette contribution.',
      'integrityRefused':
          'Le contrôle anti-robot de Twitch a refusé cette action. Connectez une session Twitch dans Paramètres › Compte, puis réessayez.',
      'signedOut': 'Reconnectez-vous pour contribuer depuis ONSET.',
      'other':
          'Impossible de joindre Twitch. Vérifiez votre solde avant de réessayer : l’action a peut-être abouti.',
    });
    return '$_temp0';
  }

  @override
  String get communityTabTitle => 'Communauté';

  @override
  String get communityChallenges => 'Défis';

  @override
  String get communityCreatorGoals => 'Objectifs';

  @override
  String get communityTopSupporters => 'Meilleurs soutiens';

  @override
  String get communitySeeAll => 'Tout voir';

  @override
  String get communityNothing => 'Rien pour le moment.';

  @override
  String get communitySectionFailed => 'Impossible de charger cette section.';

  @override
  String predictionTermsTitle({
    required String outcome,
    required String points,
    required String pointsName,
  }) {
    return 'Prédire « $outcome » avec $points $pointsName ?';
  }

  @override
  String get predictionTermsBody =>
      'Vous recevrez un badge de chat temporaire et ne pourrez plus changer votre choix. En continuant, vous acceptez les conditions des prédictions de Twitch.';

  @override
  String predictionSpectatorTitle({
    required String outcome,
    required String pointsName,
  }) {
    return 'Prédire « $outcome » avec 0 $pointsName ?';
  }

  @override
  String predictionSpectatorBody({required String pointsName}) {
    return 'Vous recevrez un badge de chat temporaire, mais vous ne pourrez ni changer votre choix ni gagner quoi que ce soit en $pointsName avec cette prédiction.';
  }

  @override
  String predictionRegionNotice({
    required String kind,
    required String pointsName,
  }) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'category':
          'Dans votre région, les spectateurs ne peuvent prédire sur ce contenu qu’à 0 $pointsName.',
      'other':
          'Dans votre région, les spectateurs ne peuvent prédire qu’à 0 $pointsName.',
    });
    return '$_temp0';
  }

  @override
  String get predictionTermsLink => 'Conditions des prédictions';

  @override
  String get predictionTermsAccept => 'Prédire';

  @override
  String get predictionTermsDecline => 'Retour';

  @override
  String get predictionModeratorTitle =>
      'Vous participez en tant que membre de la modération';

  @override
  String predictionModeratorBody({
    required String creator,
    required String name,
  }) {
    String _temp0 = intl.Intl.selectLogic(creator, {
      'streamer':
          'Le streamer a créé cette prédiction. Si vous participez, vous ne pourrez pas aider à choisir le résultat.',
      'self':
          'Vous avez créé cette prédiction. Si vous participez, vous ne pourrez pas aider à choisir le résultat.',
      'unknown':
          'Cette prédiction a été créée par l’équipe de la chaîne. Si vous participez, vous ne pourrez pas aider à choisir le résultat.',
      'other':
          '$name a créé cette prédiction. Si vous participez, vous ne pourrez pas aider à choisir le résultat.',
    });
    return '$_temp0';
  }

  @override
  String get predictionModeratorAccept => 'Participer quand même';

  @override
  String predictionSpectatorDone({
    required String outcome,
    required String pointsName,
  }) {
    return 'Vous avez prédit « $outcome » avec 0 $pointsName.';
  }

  @override
  String predictionRefused({required String kind, required String reason}) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'mustAcceptTerms': 'Acceptez d’abord les conditions des prédictions.',
      'regionLocked':
          'Dans votre région, impossible de miser des points sur les prédictions.',
      'categoryLocked':
          'Dans votre région, impossible de miser des points sur les prédictions pour ce contenu.',
      'manager': 'Un streamer ne peut pas prédire sur sa propre chaîne.',
      'spectatorDuplicate': 'Vous avez déjà fait une prédiction.',
      'spectatorIneligible': 'Impossible de prédire à 0 point ici.',
      'notEnoughPoints': 'Vous n’avez pas assez de points.',
      'notActive': 'Cette prédiction est fermée.',
      'maxPoints': 'C’est plus que ce que cette prédiction autorise.',
      'multipleOutcomes': 'Vous avez déjà choisi un autre résultat.',
      'other': 'Twitch a refusé : $reason',
    });
    return '$_temp0';
  }

  @override
  String get predictionPointsFallback => 'points de chaîne';

  @override
  String get weeklyRewardsTitle => 'Récompenses hebdomadaires';

  @override
  String weeklyRewardsLevel({required int level}) {
    return 'Niveau $level';
  }

  @override
  String weeklyRewardsDays({required int required, required int visited}) {
    String _temp0 = intl.Intl.pluralLogic(
      visited,
      locale: localeName,
      other: '$visited jours sur $required cette semaine',
      one: '$visited jour sur $required cette semaine',
    );
    return '$_temp0';
  }

  @override
  String weeklyRewardsStatus({required String status, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Regardez encore $count jours cette semaine pour obtenir la prochaine récompense.',
      one:
          'Regardez encore $count jour cette semaine pour obtenir la prochaine récompense.',
    );
    String _temp1 = intl.Intl.selectLogic(status, {
      'earned':
          'Vous avez obtenu la récompense de la semaine. Revenez la semaine prochaine pour en gagner d’autres.',
      'complete':
          'Votre badge est au niveau maximal et vous avez obtenu toutes les récompenses.',
      'other': '$_temp0',
    });
    return '$_temp1';
  }

  @override
  String weeklyRewardsTier({
    required int count,
    required int level,
    required String points,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Niveau $level · $points points',
      one: 'Niveau $level · $points point',
    );
    return '$_temp0';
  }

  @override
  String weeklyRewardsEnds({required String date}) {
    return 'Les récompenses montent de niveau chaque semaine. L’événement se termine le $date.';
  }

  @override
  String get momentCardTitle => 'Un moment communautaire vient d’avoir lieu';

  @override
  String get momentCardBody =>
      'Récupérez-le pour l’ajouter à votre badge des moments.';

  @override
  String get momentClaim => 'Récupérer';

  @override
  String momentClaimResult({required String status}) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'claimed':
          'Moment récupéré. Il peut falloir quelques minutes pour qu’il apparaisse sur votre badge des moments.',
      'alreadyClaimed': 'Vous avez déjà récupéré ce moment.',
      'expired': 'Ce moment ne peut plus être récupéré.',
      'invalid': 'Twitch ne connaît pas ce moment.',
      'integrityRefused':
          'Le contrôle anti-robot de Twitch a refusé cette action. Connectez une session Twitch dans Paramètres › Compte, puis réessayez.',
      'signedOut': 'Reconnectez-vous pour le récupérer depuis ONSET.',
      'other': 'Impossible de récupérer ce moment. Réessayez.',
    });
    return '$_temp0';
  }

  @override
  String momentChatLine({required String channel}) {
    return 'Un moment communautaire vient d’avoir lieu sur la chaîne $channel. Récupérez-le depuis le panneau des points de chaîne.';
  }

  @override
  String emoteUnlockTitle({required String kind}) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'modified': 'Modifier une emote',
      'other': 'Choisir une emote à débloquer',
    });
    return '$_temp0';
  }

  @override
  String get emoteUnlockModifier => 'Choisissez un effet';

  @override
  String emoteUnlockConfirm({required int count, required String points}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Débloquer pour $points points',
      one: 'Débloquer pour $points point',
    );
    return '$_temp0';
  }

  @override
  String get emoteUnlockEmpty => 'Cette chaîne n’a aucune emote à débloquer.';

  @override
  String get emoteUnlockFailed =>
      'Impossible de charger les emotes de cette chaîne.';

  @override
  String get emoteUnlockDone =>
      'Emote débloquée. Elle se trouve dans votre menu d’emotes.';

  @override
  String get hypeChestsTitle => 'Coffres d’emotes';

  @override
  String hypeChestsCollected({required int owned, required int total}) {
    String _temp0 = intl.Intl.pluralLogic(
      owned,
      locale: localeName,
      other: '$owned emotes obtenues sur $total',
      one: '$owned emote obtenue sur $total',
    );
    return '$_temp0';
  }

  @override
  String hypeChestsUnopened({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous avez $count coffres non ouverts.',
      one: 'Vous avez $count coffre non ouvert.',
    );
    return '$_temp0';
  }

  @override
  String get hypeChestsSeeCollection => 'Voir la collection';

  @override
  String hypeChestsTier({required String tier}) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'LEGENDARY': 'Légendaire',
      'EPIC': 'Épique',
      'RARE': 'Rare',
      'UNCOMMON': 'Peu commune',
      'COMMON': 'Commune',
      'other': 'Autre',
    });
    return '$_temp0';
  }

  @override
  String hypeChestsOwned({required String name}) {
    return '$name, obtenue';
  }

  @override
  String hypeChestsMissing({required String name}) {
    return '$name, pas encore obtenue';
  }

  @override
  String get pinataTitle => 'Train piñata';

  @override
  String get pinataBody =>
      'Chaque contribution fissure un peu plus la piñata. Quand elle se brise, elle fait pleuvoir des récompenses sur les participants.';

  @override
  String pinataStage({required int stage}) {
    return 'Niveau de dégâts $stage';
  }

  @override
  String pinataEligible({required String eligible}) {
    String _temp0 = intl.Intl.selectLogic(eligible, {
      'yes': 'Vous recevrez une part des récompenses quand elle se brisera.',
      'other':
          'Contribuez pour recevoir une part des récompenses quand elle se brisera.',
    });
    return '$_temp0';
  }

  @override
  String liveTogetherTitle({required String kind}) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'guestStar': 'Invités en direct',
      'other': 'Live commun',
    });
    return '$_temp0';
  }

  @override
  String liveTogetherLine({required String kind, required String names}) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'guestStar': 'En direct avec $names',
      'other': 'Live commun avec $names',
    });
    return '$_temp0';
  }

  @override
  String liveTogetherNamesMore({required String names, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres chaînes',
      one: '$count autre chaîne',
    );
    return '$names et $_temp0';
  }

  @override
  String liveTogetherTotal({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString spectateurs au total',
      one: '$countString spectateur au total',
    );
    return '$_temp0';
  }

  @override
  String get liveTogetherHost => 'Hôte';

  @override
  String get liveTogetherNotLive => 'Pas en direct sur sa chaîne';

  @override
  String htMythicChosen({required String name}) {
    return 'Emote choisie : $name';
  }

  @override
  String emoteModifierLine({required String code}) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'BW': 'Effet : noir et blanc',
      'HF': 'Effet : miroir',
      'SG': 'Effet : lunettes de soleil',
      'SQ': 'Effet : écrasé',
      'TK': 'Effet : pensif',
      'other': 'Effet : modifié',
    });
    return '$_temp0';
  }

  @override
  String emoteBitsThreshold({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se débloque après $countString Bits envoyés sur cette chaîne',
      one: 'Se débloque après $countString Bit envoyé sur cette chaîne',
    );
    return '$_temp0';
  }

  @override
  String get chatBadgeTitle => 'Votre badge du chat';

  @override
  String get chatBadgeChannel => 'Sur cette chaîne';

  @override
  String get chatBadgeGlobal => 'Sur toutes les chaînes';

  @override
  String get chatBadgeNone => 'Aucun badge';

  @override
  String chatBadgeConfirm({required String none, required String badge}) {
    String _temp0 = intl.Intl.selectLogic(none, {
      'yes': 'N’afficher aucun badge à côté de votre nom ?',
      'other': 'Afficher « $badge » à côté de votre nom ?',
    });
    return '$_temp0';
  }

  @override
  String chatBadgeConfirmBody({required String scope}) {
    String _temp0 = intl.Intl.selectLogic(scope, {
      'channel':
          'Tout le monde le verra sur cette chaîne. Vous pourrez revenir en arrière à tout moment.',
      'other':
          'Tout le monde le verra sur les chaînes où vous n’avez choisi aucun badge. Vous pourrez revenir en arrière à tout moment.',
    });
    return '$_temp0';
  }

  @override
  String get chatBadgeChange => 'Modifier';

  @override
  String get chatBadgeChanged => 'Badge modifié.';

  @override
  String get chatBadgeFailed =>
      'Impossible de modifier votre badge. Réessayez.';

  @override
  String get chatBadgeLoadFailed => 'Impossible de charger vos badges.';

  @override
  String get chatBadgeLogIn =>
      'Reconnectez-vous pour choisir votre badge depuis ONSET.';

  @override
  String get chatBadgeHideFlair => 'Masquer l’ornement du badge d’abonné';

  @override
  String get chatBadgeHideFlairDetail =>
      'Le badge perd l’apparence des niveaux 2 et 3.';

  @override
  String chatBadgeFlairConfirm({required String hide}) {
    String _temp0 = intl.Intl.selectLogic(hide, {
      'yes': 'Masquer l’ornement de votre badge d’abonné ?',
      'other': 'Afficher l’ornement de votre badge d’abonné ?',
    });
    return '$_temp0';
  }

  @override
  String get chatBadgeFlairBody =>
      'Cela s’applique sur toutes les chaînes. Vous pourrez revenir en arrière à tout moment.';

  @override
  String get unbanRequestTitle => 'Demander un débannissement';

  @override
  String get unbanRequestHint => 'Pourquoi revenir dans le chat ?';

  @override
  String get unbanRequestOnce =>
      'Vous ne pouvez faire appel d’un bannissement qu’une seule fois : choisissez bien vos mots.';

  @override
  String get unbanRequestSend => 'Envoyer la demande';

  @override
  String get unbanRequestSent =>
      'Votre demande de débannissement sera examinée.';

  @override
  String unbanRequestStatus({required String status, required String date}) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'PENDING':
          'Vous avez demandé un débannissement le $date. Les modérateurs n’ont pas encore répondu.',
      'DENIED': 'La demande de débannissement faite le $date a été refusée.',
      'APPROVED': 'La demande de débannissement faite le $date a été acceptée.',
      'other': 'Vous avez demandé un débannissement le $date.',
    });
    return '$_temp0';
  }

  @override
  String get unbanRequestNote => 'Note des modérateurs de la chaîne :';

  @override
  String unbanRequestUnavailable({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'disabled': 'Cette chaîne n’accepte pas les demandes de débannissement.',
      'wait':
          'Vous ne pouvez pas envoyer de demande de débannissement pour le moment.',
      'other': 'Impossible de charger votre demande de débannissement.',
    });
    return '$_temp0';
  }

  @override
  String unbanRequestFailed({required String code}) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'ALREADY_CREATED': 'Vous avez déjà envoyé une demande de débannissement.',
      'TOO_SOON_SINCE_BAN':
          'Votre bannissement est trop récent. Réessayez plus tard.',
      'UNBAN_REQUESTS_DISABLED':
          'Cette chaîne n’accepte pas les demandes de débannissement.',
      'NOT_BANNED': 'Aucun bannissement en cours sur cette chaîne.',
      'FAILED_MODERATION':
          'Twitch a refusé ce message. Reformulez-le et réessayez.',
      'signedOut': 'Reconnectez-vous pour l’envoyer depuis ONSET.',
      'other':
          'Impossible d’envoyer votre demande de débannissement. Réessayez.',
    });
    return '$_temp0';
  }

  @override
  String privateCalloutLine({required String body}) {
    return '$body · Visible uniquement par vous';
  }

  @override
  String get privateCalloutOpen => 'Ouvrir';

  @override
  String predictionWon({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bien vu ! Vous avez gagné $countString points.',
      one: 'Bien vu ! Vous avez gagné $countString point.',
    );
    return '$_temp0';
  }

  @override
  String get unbanConfirmTitle => 'Envoyer votre demande de débannissement ?';

  @override
  String get unbanConfirmBody =>
      'Vous ne pouvez faire appel qu’une seule fois. Les modérateurs de la chaîne liront votre message.';

  @override
  String get whisperPrivacyTitle => 'Confidentialité des chuchotements';

  @override
  String get whisperBlockStrangers => 'Bloquer les chuchotements d’inconnus';

  @override
  String get whisperBlockStrangersDetail =>
      'Les inconnus ne peuvent pas commencer de conversation avec vous. Une personne à qui vous chuchotez peut vous répondre pendant 48 heures.';

  @override
  String get whisperPrivacyUnavailable =>
      'Impossible de charger vos réglages de chuchotements. Reconnectez-vous ou réessayez plus tard.';

  @override
  String get whisperPrivacyBanned =>
      'Twitch a restreint les chuchotements sur votre compte.';

  @override
  String get whisperPrivacyParent =>
      'Un parent a désactivé les chuchotements avec les outils de contrôle parental de Twitch.';

  @override
  String whisperStopReplies({required String name}) {
    return 'Empêcher $name de répondre';
  }

  @override
  String whisperStopRepliesTitle({required String name}) {
    return 'Empêcher $name de répondre ?';
  }

  @override
  String whisperStopRepliesBody({required String name}) {
    return 'Tant que vous bloquez les chuchotements d’inconnus, $name ne pourra plus vous répondre, sauf si vous lui chuchotez à nouveau.';
  }

  @override
  String get whisperStopRepliesConfirm => 'Empêcher les réponses';

  @override
  String get notificationCenterTitle => 'Notifications Twitch';

  @override
  String get notificationCenterEntryDetail => 'Depuis votre compte Twitch';

  @override
  String notificationCenterUnseen({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString nouvelles',
      one: '$countString nouvelle',
    );
    return '$_temp0';
  }

  @override
  String get notificationCenterEmpty => 'Aucune notification de Twitch';

  @override
  String get notificationCenterFailed =>
      'Impossible de charger vos notifications Twitch.';

  @override
  String get twitchNotificationSettingsTitle => 'Push et e-mail sur Twitch';

  @override
  String get twitchNotificationSettingsUnavailable =>
      'Impossible de charger vos réglages de notifications Twitch. Reconnectez-vous ou réessayez plus tard.';

  @override
  String get twitchNotificationSettingsEdit => 'Les modifier sur twitch.tv';

  @override
  String twitchNotificationPlatforms({
    required String push,
    required String email,
  }) {
    String _temp0 = intl.Intl.selectLogic(push, {
      'on': 'Notifications push activées',
      'off': 'Notifications push désactivées',
      'other': 'Pas de notifications push',
    });
    String _temp1 = intl.Intl.selectLogic(email, {
      'on': 'e-mail activé',
      'off': 'e-mail désactivé',
      'other': 'pas d’e-mail',
    });
    return '$_temp0 · $_temp1';
  }

  @override
  String get notificationCategoryLive => 'Chaînes en direct';

  @override
  String get recommendationsTitle => 'Chaînes pour vous';

  @override
  String recommendationsSimilarTitle({required String name}) {
    return 'Chaînes similaires à $name';
  }

  @override
  String get recommendationsSimilarTooltip => 'Chaînes similaires';

  @override
  String get recommendationsEmpty => 'Aucune suggestion pour le moment.';

  @override
  String notInterestedTitle({required String name}) {
    return '$name ne vous intéresse pas ?';
  }

  @override
  String get notInterestedReasonNotInterested => 'Ça ne m’intéresse pas';

  @override
  String get notInterestedReasonOffensive => 'Contenu offensant';

  @override
  String get notInterestedReasonOther => 'Autre raison';

  @override
  String notInterestedDone({required String name}) {
    return 'Vous ne verrez plus $name dans les suggestions. Annuler ne rétablit cette chaîne que dans ONSET.';
  }

  @override
  String notInterestedOnlyHere({required String name}) {
    return 'La chaîne $name est masquée dans ONSET uniquement. Twitch n’a pas enregistré votre raison.';
  }

  @override
  String get notificationCategoryDevelopers =>
      'Actualités pour les développeurs';

  @override
  String get notificationCategoryChat => 'Mentions dans le chat';

  @override
  String get notificationCategoryClips => 'Clips';

  @override
  String get notificationCategoryCreator => 'Pour les créateurs';

  @override
  String get notificationCategoryEvents => 'Événements';

  @override
  String get notificationCategoryGifts => 'Cadeaux et récompenses';

  @override
  String get notificationCategoryMarketing => 'Actualités et offres';

  @override
  String get notificationCategoryModeration => 'Modération';

  @override
  String get notificationCategoryRecommendedLive =>
      'Chaînes en direct recommandées';

  @override
  String get notificationCategorySocial => 'Activité sociale';

  @override
  String get notificationCategorySubscriptions => 'Abonnements';

  @override
  String get notificationCategoryFollowers => 'Nouveaux followers';

  @override
  String get notificationCategoryVideos => 'Anciennes diffusions';

  @override
  String get notInterestedSentToTwitch => 'Votre raison est envoyée à Twitch.';

  @override
  String notInterestedHiddenHere({required String name}) {
    return 'Vous ne verrez plus $name dans les suggestions d’ONSET.';
  }

  @override
  String notificationCenterMarkedRead({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString notifications marquées comme lues.',
      one: '$countString notification marquée comme lue.',
    );
    return '$_temp0';
  }

  @override
  String get castButton => 'Caster sur un appareil';

  @override
  String castConnectedTo({required String device}) {
    return 'Diffusion sur $device';
  }

  @override
  String get castSheetTitle => 'Caster';

  @override
  String get castSearching => 'Recherche d’appareils Cast sur ce réseau…';

  @override
  String get castNoDevices =>
      'Aucun appareil Cast trouvé. Vérifiez que votre téléviseur ou votre enceinte est sur le même réseau Wi-Fi.';

  @override
  String get castUnavailable =>
      'La diffusion Cast n’est pas disponible sur cet appareil.';

  @override
  String get castFailed => 'Impossible de lancer la diffusion. Réessayez.';

  @override
  String get castNotReady =>
      'Impossible de caster : la vidéo n’est pas encore prête.';

  @override
  String get castStop => 'Arrêter la diffusion';

  @override
  String get castThisVideo => 'Caster cette vidéo';

  @override
  String get castConnecting => 'Connexion…';

  @override
  String get popOutButton => 'Afficher par-dessus les autres applications';

  @override
  String get popOutPermissionTitle =>
      'Afficher le live par-dessus les autres applications ?';

  @override
  String get popOutPermissionMessage =>
      'Le lecteur flottant garde le live dans une petite fenêtre que vous pouvez déplacer pendant que vous utilisez d’autres applications. Android a besoin pour cela de l’autorisation « Afficher par-dessus d’autres applications » : sur l’écran suivant, activez-la pour ONSET, puis revenez.';

  @override
  String get popOutPermissionNotNow => 'Plus tard';

  @override
  String get popOutPermissionContinue => 'Continuer';

  @override
  String get popOutRefused =>
      'Sans l’autorisation, le live continue en Picture-in-picture.';

  @override
  String get popOutNotReady =>
      'Impossible d’afficher le lecteur flottant : le live n’est pas encore prêt.';

  @override
  String get popOutNotificationChannel => 'Lecteur flottant';

  @override
  String get popOutClose => 'Fermer le lecteur flottant';

  @override
  String get coachMarkGotIt => 'J’ai compris';

  @override
  String get coachMarkCast =>
      'Regardez sur votre téléviseur : diffusez sur un appareil Google Cast.';

  @override
  String get coachMarkPopOut =>
      'Continuez à regarder dans une fenêtre flottante pendant que vous utilisez d’autres applications.';

  @override
  String reportTitle({required String kind, required String name}) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channel': 'Signaler la chaîne $name',
      'emote': 'Signaler l’emote $name',
      'message': 'Signaler le message de $name',
      'clip': 'Signaler ce clip',
      'other': 'Signaler $name',
    });
    return '$_temp0';
  }

  @override
  String get reportWhy => 'Pourquoi signalez-vous ce contenu ?';

  @override
  String reportReason({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'harassment': 'Harcèlement ou intimidation',
      'hatefulConduct': 'Conduite haineuse',
      'spam': 'Spam, arnaque ou robot',
      'sexualContent': 'Nudité ou contenu sexuel',
      'gore': 'Violence ou contenu choquant',
      'harm': 'Actes dangereux ou nuisibles',
      'selfHarm': 'Automutilation',
      'terrorism': 'Terrorisme ou violence de masse',
      'impersonation': 'Usurpation d’identité',
      'misinformation': 'Désinformation',
      'ipViolation': 'Droit d’auteur ou marque',
      'underaged': 'Personne mineure',
      'banEvasion': 'Contournement de bannissement',
      'chatBanEvasion': 'Contournement de bannissement du chat',
      'cheating': 'Triche dans un jeu',
      'bitsViolation': 'Utilisation abusive des Bits',
      'other': 'Autre chose',
    });
    return '$_temp0';
  }

  @override
  String get reportConfirmTitle => 'Confirmer le signalement';

  @override
  String get reportConfirmBody =>
      'Twitch examine chaque signalement et ne dit jamais à la personne signalée qui l’a envoyé.';

  @override
  String get reportDetailsLabel => 'Précisions (facultatif)';

  @override
  String get reportDetailsHint => 'Que s’est-il passé ?';

  @override
  String get reportSend => 'Envoyer le signalement';

  @override
  String get reportSent => 'Signalement envoyé. Merci.';

  @override
  String get reportWebFallbackTitle => 'Signaler sur twitch.tv ?';

  @override
  String get reportWebFallbackBody =>
      'ONSET envoie les signalements par votre session Twitch, qui n’est pas connectée. Reconnectez-vous à ONSET pour l’activer, ou signalez sur twitch.tv dès maintenant.';

  @override
  String get clipManage => 'Modifier le clip';

  @override
  String get clipRename => 'Renommer';

  @override
  String get clipRenameTitle => 'Renommer le clip';

  @override
  String get clipRenameField => 'Titre';

  @override
  String get clipRenameSave => 'Enregistrer';

  @override
  String get clipRenamed => 'Clip renommé.';

  @override
  String get clipDelete => 'Supprimer';

  @override
  String get clipDeleteTitle => 'Supprimer ce clip ?';

  @override
  String get clipDeleteBody =>
      'Le clip disparaît de Twitch pour tout le monde. Cette action est définitive.';

  @override
  String get clipDeleted => 'Clip supprimé.';

  @override
  String clipActionFailed({required String status}) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'refused': 'Twitch a refusé cette modification.',
      'integrityRefused':
          'Le contrôle anti-robot de Twitch a refusé cette action. Connectez une session Twitch dans Paramètres › Compte, puis réessayez.',
      'signedOut': 'Reconnectez-vous pour modifier vos clips depuis ONSET.',
      'other': 'Impossible de joindre Twitch. Réessayez.',
    });
    return '$_temp0';
  }

  @override
  String get clipCreateRenameDetail => 'Nommez votre clip dans ONSET';

  @override
  String get clipCreateTrim => 'Couper';

  @override
  String get clipTrimTitle => 'Découper le clip';

  @override
  String clipTrimLength({required double seconds}) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String secondsString = secondsNumberFormat.format(seconds);

    return '$secondsString s';
  }

  @override
  String get clipTrimTitleLabel => 'Titre';

  @override
  String get clipTrimPublish => 'Publier';

  @override
  String get clipTrimPublished => 'Votre clip a été publié.';

  @override
  String get clipTrimFailed =>
      'Twitch n’a pas pu enregistrer le découpage. Réessayez.';

  @override
  String get clipTrimUnavailable =>
      'Impossible d’ouvrir ce clip. Twitch le prépare peut-être encore : réessayez dans un instant.';

  @override
  String get clipTrimStart => 'Début du clip';

  @override
  String get clipTrimEnd => 'Fin du clip';

  @override
  String get clipTrimSelection =>
      'Moment du clip, faites-le glisser pour le déplacer';

  @override
  String get clipCreateTrimDetail => 'Choisissez le moment exact à garder';

  @override
  String get editProfileAvatarChange => 'Changer la photo de profil';

  @override
  String get editProfileBannerChange => 'Changer la bannière';

  @override
  String get editProfileImageHelp => 'PNG, JPG ou GIF, 10 Mo au plus';

  @override
  String get editProfileImageUploading => 'Envoi…';

  @override
  String get editProfileImageSaved =>
      'Enregistré. Twitch peut mettre une minute à l’afficher.';

  @override
  String get editProfileImageInvalid =>
      'Choisissez une image PNG, JPG ou GIF de 10 Mo au plus.';

  @override
  String hypeChestsOpen({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ouvrir les $count coffres',
      one: 'Ouvrir le coffre',
    );
    return '$_temp0';
  }

  @override
  String get hypeChestsOpening => 'Ouverture…';

  @override
  String hypeChestRevealTitle({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouvelles emotes',
      one: 'Une nouvelle emote',
      zero: 'Aucune nouvelle emote cette fois',
    );
    return '$_temp0';
  }

  @override
  String get hypeChestRevealEmpty =>
      'Vos coffres contenaient des emotes que vous possédez déjà.';

  @override
  String get hypeChestRevealDone => 'Terminé';

  @override
  String hypeChestsOpenFailed({required String status}) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'refused': 'Twitch n’a pas ouvert les coffres.',
      'integrityRefused':
          'Le contrôle anti-robot de Twitch a refusé cette action. Connectez une session Twitch dans Paramètres › Compte, puis réessayez.',
      'signedOut': 'Reconnectez-vous pour ouvrir les coffres depuis ONSET.',
      'other': 'Impossible de joindre Twitch. Réessayez.',
    });
    return '$_temp0';
  }

  @override
  String pointsBonusCollected({required String points}) {
    return 'Bonus récupéré : +$points';
  }

  @override
  String get chatSwipeDelete => 'Supprimer';

  @override
  String chatSwipeMinutes({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min',
      one: '$count min',
    );
    return '$_temp0';
  }

  @override
  String chatSwipeHours({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h',
      one: '$count h',
    );
    return '$_temp0';
  }

  @override
  String chatSwipeDays({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count j',
      one: '$count j',
    );
    return '$_temp0';
  }

  @override
  String chatSwipeTimeoutAction({required String duration}) {
    return 'Exclure temporairement ($duration)';
  }

  @override
  String chatSwipeUndoBanned({required String name}) {
    return 'Bannissement : $name. Rien à annuler.';
  }

  @override
  String get chatSwipeTip =>
      'Astuce : glissez un message vers la gauche pour le supprimer, ou vers la droite pour TO son auteur.';

  @override
  String chatBanUser({required String name}) {
    return 'Bannir $name';
  }

  @override
  String get modToolsSwipeToModerate => 'Glisser pour modérer';

  @override
  String get modToolsSwipeToModerateDetail =>
      'À gauche pour supprimer, à droite pour TO l’auteur.';

  @override
  String get modToolsSwipeTimeoutLength => 'Durée du TO en glissant à droite';

  @override
  String get settingsPageDrops => 'Drops et récompenses';

  @override
  String get dropsTabsLabel => 'Affichage des Drops';

  @override
  String get dropsTabInventory => 'Inventaire';

  @override
  String get dropsTabCampaigns => 'Toutes les campagnes';

  @override
  String get dropsInProgress => 'En cours';

  @override
  String get dropsObtained => 'Obtenus';

  @override
  String get dropsNoneInProgress => 'Aucun Drop en cours.';

  @override
  String get dropsNoneObtained => 'Aucune récompense obtenue pour l’instant.';

  @override
  String get dropsNoCampaigns => 'Aucune campagne ouverte en ce moment.';

  @override
  String get dropsLoadFailed =>
      'Impossible de charger vos Drops. Tirez vers le bas pour actualiser.';

  @override
  String dropsWatchHours({required int percent, required int hours}) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$percent % sur $hours heures',
      one: '$percent % sur $hours heure',
    );
    return '$_temp0';
  }

  @override
  String dropsWatchMinutes({required int percent, required int minutes}) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$percent % sur $minutes minutes',
      one: '$percent % sur $minutes minute',
    );
    return '$_temp0';
  }

  @override
  String dropsProgressValue({required int percent}) {
    return '$percent %';
  }

  @override
  String dropsClaimName({required String name}) {
    return 'Récupérer $name';
  }

  @override
  String get dropsConnectionRequired => 'Connexion requise';

  @override
  String dropsCampaignDates({required String start, required String end}) {
    return 'Du $start au $end';
  }

  @override
  String get dropsOpenOnTwitch => 'Ouvrir sur twitch.tv';

  @override
  String dropsSessionHere({required int current, required int required}) {
    return 'Twitch compte vos Drops ici · $current/$required min';
  }

  @override
  String dropsSessionElsewhere({required String channel}) {
    return 'Twitch compte vos Drops sur $channel';
  }

  @override
  String get dropsSessionNone =>
      'Twitch ne compte vos Drops sur aucune chaîne en ce moment';

  @override
  String dropsRequirementWatch({required int minutes}) {
    return 'Regarder $minutes min';
  }

  @override
  String dropsRequirementSubs({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abonnements',
      one: '$count abonnement',
    );
    return '$_temp0';
  }

  @override
  String get multistreamTitle => 'Multi-live';

  @override
  String get multistreamOpenDetail => 'Regarder jusqu’à 4 lives à la fois';

  @override
  String get multistreamAdd => 'Ajouter un live';

  @override
  String get multistreamListenHint => 'Appuyez sur un live pour l’entendre';

  @override
  String get multistreamEnlarge => 'Agrandir le live que vous écoutez';

  @override
  String get multistreamSameSize => 'Même taille pour tous';

  @override
  String multistreamRemove({required String name}) {
    return 'Retirer $name';
  }

  @override
  String multistreamListen({required String name}) {
    return 'Écouter $name';
  }

  @override
  String multistreamHeard({required String name}) {
    return '$name, avec le son';
  }

  @override
  String get multistreamNoneLive =>
      'Aucune des chaînes que vous suivez n’est en direct pour le moment.';

  @override
  String get multistreamLoadFailed =>
      'Impossible de charger les chaînes que vous suivez.';

  @override
  String get notifChannelUpdates => 'Mises à jour';

  @override
  String get notifChannelUpdatesDescription =>
      'Quand une nouvelle version d’ONSET est prête';

  @override
  String get updatePushTitle => 'Mise à jour d’ONSET disponible';

  @override
  String get updatePushBody => 'Ouvrez ONSET pour l’installer.';

  @override
  String clipTrimRefused({required String reason}) {
    return 'Twitch a refusé : $reason';
  }

  @override
  String get settingsFestiveEffects => 'Effets de fêtes';

  @override
  String get settingsFestiveEffectsDetail =>
      'Décor de fêtes sur l’accueil, miniatures décorées et lancement de fêtes, jusqu’au 3 janvier';

  @override
  String get festiveGreeting => 'Joyeuses fêtes';

  @override
  String get newYearGreeting => 'Bonne année';

  @override
  String newYearCountdown({required int seconds}) {
    return '2027 dans $seconds';
  }

  @override
  String get newYearSkip => 'Appuyez pour passer';

  @override
  String get clipTrimSignedOut => 'Reconnectez-vous pour publier votre clip.';

  @override
  String get clipTrimTooOld =>
      'Ce clip est trop ancien pour être découpé : Twitch ne le permet que peu de temps après sa création.';

  @override
  String get coachMarkMultistream => 'Regardez jusqu’à 4 lives en même temps.';

  @override
  String get userActionsMultistream => 'Regarder en multi-live';

  @override
  String get downloadsTitle => 'Téléchargements';

  @override
  String get downloadsSubtitle => 'Vidéos à regarder sans Internet';

  @override
  String get vodDownload => 'Télécharger';

  @override
  String vodDownloadStatus({required String status}) {
    return 'Téléchargement : $status';
  }

  @override
  String get vodDownloaded => 'Vidéo téléchargée, disponible sans Internet';

  @override
  String get downloadQualityTitle => 'Qualité du téléchargement';

  @override
  String downloadApproximateSize({required String size}) {
    return 'Environ $size';
  }

  @override
  String downloadMegabytes({required double value}) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String valueString = valueNumberFormat.format(value);

    return '$valueString Mo';
  }

  @override
  String downloadGigabytes({required double value}) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String valueString = valueNumberFormat.format(value);

    return '$valueString Go';
  }

  @override
  String get downloadMobileData => 'Télécharger avec les données mobiles';

  @override
  String get downloadMobileDataDetail =>
      'Sinon, les téléchargements attendent le Wi-Fi.';

  @override
  String downloadStatusProgress({required int percent, required String size}) {
    return '$percent % · $size';
  }

  @override
  String downloadStatusPaused({required int percent}) {
    return 'En pause · $percent %';
  }

  @override
  String get downloadStatusQueued => 'En file d’attente';

  @override
  String get downloadStatusWaitingWifi => 'En attente du Wi-Fi';

  @override
  String get downloadStatusRetrying => 'En attente de la connexion Internet…';

  @override
  String get downloadProblemNetwork => 'Impossible de joindre Twitch.';

  @override
  String get downloadProblemStorageFull =>
      'Espace de stockage insuffisant. Libérez de la place, puis réessayez.';

  @override
  String get downloadProblemStorage =>
      'Impossible d’enregistrer la vidéo sur cet appareil.';

  @override
  String get downloadProblemRecording =>
      'Cette diffusion est encore en cours d’enregistrement. Téléchargez-la une fois terminée.';

  @override
  String get downloadProblemSubscribers =>
      'Seuls les abonnés peuvent télécharger cette vidéo.';

  @override
  String get downloadProblemUnavailable =>
      'Cette vidéo ne peut pas être téléchargée.';

  @override
  String get downloadPause => 'Mettre le téléchargement en pause';

  @override
  String get downloadResume => 'Reprendre le téléchargement';

  @override
  String get downloadDelete => 'Supprimer le téléchargement';

  @override
  String get downloadCancel => 'Annuler le téléchargement';

  @override
  String get downloadDeleteTitle => 'Supprimer cette vidéo ?';

  @override
  String get downloadCancelTitle => 'Annuler ce téléchargement ?';

  @override
  String get downloadDeleteBody => 'Le fichier sera supprimé de cet appareil.';

  @override
  String downloadsUsed({required String size}) {
    return '$size sur cet appareil';
  }

  @override
  String get downloadsEmpty => 'Aucun téléchargement';

  @override
  String get downloadsEmptyDetail =>
      'Ouvrez une ancienne diffusion, puis appuyez sur « Télécharger » dans ses paramètres.';

  @override
  String get downloadAdded => 'Vidéo ajoutée à vos téléchargements';

  @override
  String get downloadOpenList => 'Voir';
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'FluentFlow';

  @override
  String get appSubTitle => 'Une fluidité qui suit ton rythme';

  @override
  String get socialCallbackAuthenticating => 'Authentification en cours...';

  @override
  String get socialCallbackError => 'Erreur d\'authentification';

  @override
  String get socialCallbackRedirecting => 'Redirection vers la connexion...';

  @override
  String get socialCallbackTokensNotReceived => 'Tokens non reçus.';

  @override
  String socialCallbackError2(String error) {
    return 'Erreur de callback : $error';
  }

  @override
  String get authOr => 'ou';

  @override
  String get authContinueWithMicrosoft => 'Continuer avec Microsoft';

  @override
  String authSocialLoginError(String error) {
    return 'Erreur de connexion sociale : $error';
  }

  @override
  String get navHome => 'Accueil';

  @override
  String get navDecks => 'Mes Decks';

  @override
  String get navDecksShort => 'Decks';

  @override
  String get navSessions => 'Sessions';

  @override
  String get authLogin => 'Se connecter';

  @override
  String get authLogout => 'Se déconnecter';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Mot de passe';

  @override
  String get authName => 'Nom complet';

  @override
  String get authWelcomeBack => 'Bon retour';

  @override
  String get authLoginSubtitle => 'Connectez-vous pour continuer';

  @override
  String get authContinueGoogle => 'Continuer avec Google';

  @override
  String get authContinueMicrosoft => 'Continuer avec Microsoft';

  @override
  String get authContinueGitHub => 'Continuer avec GitHub';

  @override
  String get authInvalidCredentials => 'Email ou mot de passe incorrect.';

  @override
  String get authSignIn => 'Se connecter';

  @override
  String authSocialError(String error) {
    return 'Erreur de connexion sociale : $error';
  }

  @override
  String get decksTitle => 'Mes Decks';

  @override
  String get decksNew => 'Nouveau Deck';

  @override
  String get decksNoDecks => 'Vous n\'avez pas encore de decks.';

  @override
  String decksTotalCards(int count) {
    return '$count cartes';
  }

  @override
  String decksReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count révisions',
      one: '$count révision',
    );
    return '$_temp0';
  }

  @override
  String decksNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouvelles',
      one: '$count nouvelle',
    );
    return '$_temp0';
  }

  @override
  String get decksDueToday => 'À réviser aujourd\'hui';

  @override
  String get decksNewToday => 'Nouvelles aujourd\'hui';

  @override
  String get decksStudiedToday => 'Étudiées aujourd\'hui';

  @override
  String get decksDetailTitle => 'Détail du Deck';

  @override
  String get decksNotFound => 'Deck introuvable.';

  @override
  String get decksNoCards => 'Aucune carte dans ce deck.';

  @override
  String get studyPlan => 'Plan d\'étude';

  @override
  String get studyMode => 'Mode d\'étude';

  @override
  String get studyListening => 'Écoute';

  @override
  String get studySpeaking => 'Expression orale';

  @override
  String get studyStarting => 'Démarrage...';

  @override
  String get studyStartError => 'Erreur lors du démarrage de la session.';

  @override
  String get studyStart => 'Démarrer la session';

  @override
  String get studyEnd => 'Terminer la session';

  @override
  String get studyEndConfirm =>
      'Êtes-vous sûr de vouloir terminer cette session ?';

  @override
  String get studyHowDidItGo => 'Comment ça s\'est passé ?';

  @override
  String get studyTapToReveal => 'Cliquez pour révéler la réponse';

  @override
  String get studyScore0 => 'Échec total (0)';

  @override
  String get studyScore1 => 'Incorrect (1)';

  @override
  String get studyScore2 => 'Difficile (2)';

  @override
  String get studyScore3 => 'Ok (3)';

  @override
  String get studyScore4 => 'Bien (4)';

  @override
  String get studyScore5 => 'Facile (5)';

  @override
  String get studyComplete => 'Session terminée !';

  @override
  String get studyGoHome => 'Aller à l\'accueil';

  @override
  String get studyGoDecks => 'Voir mes decks';

  @override
  String get studyReviewedCards => 'Cartes révisées';

  @override
  String get studyAverageScore => 'Score moyen';

  @override
  String studyEndSummary(int reviewed, int total) {
    return '$reviewed sur $total cartes révisées seront enregistrées.';
  }

  @override
  String get studyRecord => 'Enregistrer';

  @override
  String get studyStop => 'Arrêter';

  @override
  String get studyRecording => 'Enregistrement...';

  @override
  String get studyTranscribing => 'Transcription...';

  @override
  String get studyListeningState => 'Écoute...';

  @override
  String get studyNativeTranscription => 'Transcription native (hors ligne)';

  @override
  String get studyApiTranscription => 'Transcription via API';

  @override
  String get studyYouSaid => 'Vous avez dit :';

  @override
  String get studyTryAgain => 'Réessayer';

  @override
  String get studyNoCards =>
      'Aucune carte à réviser aujourd\'hui dans ce mode.';

  @override
  String get studyOfflineNative => 'Hors ligne — transcription native active';

  @override
  String get studyOfflineReviews =>
      'Mode hors ligne — les révisions seront synchronisées';

  @override
  String get studyListeningEmoji => '🎧 Écoute';

  @override
  String get studySpeakingEmoji => '🗣️ Expression orale';

  @override
  String get sessionsTitle => 'Sessions d\'étude';

  @override
  String get sessionsAll => 'Toutes';

  @override
  String get sessionsDuration => 'Durée';

  @override
  String get sessionsNoSessions => 'Aucune session trouvée.';

  @override
  String get sessionsDetailTitle => 'Détail de la Session';

  @override
  String get sessionsNotFound => 'Session introuvable.';

  @override
  String get sessionsScoreDistribution => 'Distribution des scores';

  @override
  String sessionsReviewedCount(int count) {
    return 'Cartes révisées ($count)';
  }

  @override
  String sessionsIntervalChange(int prev, int next) {
    return 'Intervalle : ${prev}j → ${next}j';
  }

  @override
  String sessionsReviewedCards(int reviewed, int total) {
    return 'Cartes révisées $reviewed sur $total';
  }

  @override
  String get profileTitle => 'Mon profil';

  @override
  String get profileName => 'Nom complet';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileChangePassword => 'Changer le mot de passe';

  @override
  String get profileCurrentPassword => 'Mot de passe actuel';

  @override
  String get profileNewPassword => 'Nouveau mot de passe';

  @override
  String get profileSave => 'Enregistrer les modifications';

  @override
  String get profileRemovePhoto => 'Supprimer la photo';

  @override
  String get profileAvatarTooBig => 'Image trop grande. Maximum 200 KB.';

  @override
  String get commonHello => 'Bonjour';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonLoading => 'Chargement...';

  @override
  String get commonOk => 'Ok';

  @override
  String get commonError => 'Une erreur s\'est produite. Veuillez réessayer.';

  @override
  String get commonStudy => 'Étudier';

  @override
  String get commonDetails => 'Voir les détails';

  @override
  String get commonLanguage => 'Langue';

  @override
  String get commonUpToDate => 'À jour';

  @override
  String get commonToday => 'Aujourd\'hui';

  @override
  String get commonNew => 'Nouvelles';

  @override
  String get commonStudied => 'Étudiées';

  @override
  String get commonOr => 'ou';

  @override
  String get commonTotal => 'Total';

  @override
  String get commonPlay => 'Lire';

  @override
  String commonAudioError(String error) {
    return 'Erreur lors de la lecture de l\'audio : $error';
  }

  @override
  String get commonCards => 'cartes';

  @override
  String get commonScore => 'score';

  @override
  String get cefrA1 => 'Débutant';

  @override
  String get cefrA2 => 'Élémentaire';

  @override
  String get cefrB1 => 'Intermédiaire';

  @override
  String get cefrB2 => 'Intermédiaire supérieur';

  @override
  String get cefrC1 => 'Avancé';

  @override
  String get cefrC2 => 'Compétent';

  @override
  String get offlineBanner =>
      'Mode hors ligne — les modifications seront synchronisées';

  @override
  String get aboutTitle => 'À propos';

  @override
  String get aboutDescription =>
      'FluentFlow est une plateforme d\'apprentissage des langues, axée sur l\'écoute et l\'expression orale.';

  @override
  String get aboutCourses =>
      'Leçons en vidéo avec phrases, audios, PDF et notes. Les phrases peuvent être ajoutées à un deck.';

  @override
  String get aboutDecks =>
      'Répétition espacée : chaque carte revient au bon moment, pour écouter ou parler.';

  @override
  String get aboutPodcasts =>
      'Dialogues du quotidien avec le texte synchronisé.';

  @override
  String get aboutOfflineTitle => 'Hors connexion';

  @override
  String get aboutOffline =>
      'Étudiez vos decks et les unités téléchargées. La progression est envoyée au retour de la connexion.';

  @override
  String get aboutWebOnly =>
      'Sur la version Web, vous pouvez aussi créer et modifier des cartes et des decks, et faire les quiz et l\'entraînement rapide des cours.';

  @override
  String get aboutWebNote =>
      'Pour ajouter, modifier ou supprimer des cartes et des decks, utilisez la version Web de FluentFlow.';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get homeSubtitle =>
      'Écoute, expression orale et répétition espacée (SM‑2) dans un flux d’apprentissage continu, avec des tableaux de bord intelligents et un retour réel sur vos progrès.';

  @override
  String get homeStartNow => 'Commencer maintenant';

  @override
  String get homeAlreadyHaveAccount => 'J\'ai déjà un compte';

  @override
  String get homeSmartDashboard => 'Tableau de bord intelligent';

  @override
  String get homeTrackDailyProgress => 'Suivez vos progrès quotidiens';

  @override
  String get homeAverageEf => 'EF moyen';

  @override
  String get homeProgress30Days => 'Progrès (30 derniers jours)';

  @override
  String get homeSpeakingSession => 'Session d\'expression orale';

  @override
  String get homeWhyDifferent => 'Pourquoi FluentFlow est différent ?';

  @override
  String get homeFeatureMultimodal => 'Étude multimodale';

  @override
  String get homeFeatureMultimodalDesc =>
      'Écoute et expression orale dans le même deck, avec des métriques séparées et un historique unifié.';

  @override
  String get homeFeatureSm2 => 'SM‑2 réel';

  @override
  String get homeFeatureSm2Desc =>
      'Intervalles, EF et répétitions calculés avec l’algorithme original de répétition espacée.';

  @override
  String get homeFeatureDashboards => 'Tableaux de bord exploitables';

  @override
  String get homeFeatureDashboardsDesc =>
      'Activité quotidienne, distribution des scores, nouvelles/due/overdue et planification du jour.';

  @override
  String get homeFeaturePronunciation => 'Retour sur la prononciation';

  @override
  String get homeFeaturePronunciationDesc =>
      'Similarité de Levenshtein en temps réel — vous savez exactement où progresser.';

  @override
  String get homeHowItWorks => 'Comment ça fonctionne ?';

  @override
  String get homeStepCreateAccount => 'Créez votre compte.';

  @override
  String get homeStepCreateAccountDesc =>
      'Accès sécurisé avec JWT ou connexion sociale.';

  @override
  String get homeStepCreateDeck => 'Créez un deck et importez un audio.';

  @override
  String get homeStepCreateDeckDesc => 'Whisper transcrit automatiquement.';

  @override
  String get homeStepShortSessions => 'Étudiez en sessions courtes.';

  @override
  String get homeStepShortSessionsDesc =>
      'Le système sélectionne les nouvelles cartes, les dues et les en retard.';

  @override
  String get homeStepTrackDashboard => 'Suivez le tableau de bord.';

  @override
  String get homeStepTrackDashboardDesc =>
      'Ajustez votre rythme selon les 30 derniers jours.';

  @override
  String get homeCtaTitle => 'Prêt à mettre votre anglais en mouvement ?';

  @override
  String get homeCtaSubtitle =>
      'Créez votre compte et commencez à progresser dès aujourd’hui.';

  @override
  String get homeCtaButton => 'Créer un compte gratuit';

  @override
  String get navPodcasts => 'Podcasts';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String studyRepeatCount(int current, int total) {
    return 'Répétition $current/$total';
  }

  @override
  String get studySpeed => 'Vitesse';

  @override
  String get podcastsAudioError => 'Impossible de lire l\'audio.';

  @override
  String get podcastsAutoNext => 'Passer automatiquement à l\'épisode suivant';

  @override
  String get podcastsContinue => 'Reprendre';

  @override
  String get podcastsContinueListening =>
      'Reprendre là où vous vous êtes arrêté';

  @override
  String get podcastsEmpty =>
      'Vous n\'avez encore aucun épisode. Importez les fichiers du PodcastGenerator sur le site (Podcasts → Importer des épisodes).';

  @override
  String get podcastsEpisodeFinished => 'Épisode terminé !';

  @override
  String get podcastsFavorite => 'Favori';

  @override
  String get podcastsFilterAll => 'Tous';

  @override
  String get podcastsFilterCompleted => 'Écoutés';

  @override
  String get podcastsFilterFavorites => 'Favoris';

  @override
  String get podcastsFilterInProgress => 'En cours';

  @override
  String get podcastsFilterNotStarted => 'Non écoutés';

  @override
  String get podcastsFollowText => 'Suivre le texte';

  @override
  String get podcastsGeneral => 'Général';

  @override
  String podcastsGroupProgress(int completed, int total) {
    return '$completed sur $total écoutés';
  }

  @override
  String get podcastsHomeSubtitle =>
      'Dialogues du quotidien avec texte synchronisé';

  @override
  String get podcastsListen => 'Écouter';

  @override
  String get podcastsListenAgain => 'Réécouter';

  @override
  String get podcastsMarkListened => 'Marquer comme écouté';

  @override
  String get podcastsMarkUnlistened => 'Marquer comme non écouté';

  @override
  String get podcastsMarkedListened => 'Épisode marqué comme écouté.';

  @override
  String get podcastsMarkedUnlistened => 'Épisode marqué comme non écouté.';

  @override
  String get podcastsNextEpisode => 'Épisode suivant';

  @override
  String podcastsNextIn(String title, int seconds) {
    return 'Suivant : $title dans $seconds s';
  }

  @override
  String get podcastsNextLine => 'Phrase suivante';

  @override
  String get podcastsNoMatches => 'Aucun épisode ne correspond aux filtres.';

  @override
  String get podcastsPlayNow => 'Écouter maintenant';

  @override
  String get podcastsPreviousEpisode => 'Épisode précédent';

  @override
  String get podcastsPreviousLine => 'Phrase précédente';

  @override
  String get podcastsRepeatLine => 'Répéter la phrase actuelle';

  @override
  String get podcastsRestart => 'Recommencer';

  @override
  String podcastsResumePrompt(String position) {
    return 'Vous vous êtes arrêté à $position. Reprendre ou recommencer ?';
  }

  @override
  String podcastsSeason(int season) {
    return 'Saison $season';
  }

  @override
  String get podcastsSectionDialogue => 'Dialogue';

  @override
  String get podcastsSectionIntro => 'Introduction';

  @override
  String get podcastsSectionOutro => 'Conclusion';

  @override
  String get podcastsSectionReview => 'Révision';

  @override
  String get podcastsSettings => 'Réglages du lecteur';

  @override
  String get podcastsShowTranslation => 'Afficher la traduction';

  @override
  String podcastsSlowVersion(String tempo) {
    return 'Version lente ($tempo)';
  }

  @override
  String get podcastsSpeed => 'Vitesse';

  @override
  String get podcastsStatsCompleted => 'Épisodes écoutés';

  @override
  String get podcastsStatsInProgress => 'En cours';

  @override
  String get podcastsStatsMinutes => 'Minutes écoutées';

  @override
  String podcastsStoppedAt(String position, String duration) {
    return 'Arrêté à $position sur $duration';
  }

  @override
  String get podcastsSubtitle =>
      'Écoutez des dialogues du quotidien et suivez le texte phrase par phrase.';

  @override
  String podcastsTimesListened(int count) {
    return 'Écouté $count×';
  }

  @override
  String get podcastsTitle => 'Podcasts';

  @override
  String get podcastsUpNext => 'À suivre';

  @override
  String get podcastsDelete => 'Supprimer l\'épisode';

  @override
  String podcastsDeleteConfirm(String title) {
    return 'Supprimer l\'épisode « $title » ? Les fichiers audio et la progression seront effacés.';
  }

  @override
  String get podcastsDeleted => 'Épisode supprimé.';

  @override
  String get navCourses => 'Cours';

  @override
  String get courseHomeSubtitle => 'Leçons en vidéo, avec phrases et audios';

  @override
  String get courseEmpty => 'Vous n\'avez pas encore de cours';

  @override
  String get courseEmptyHint =>
      'Les cours sont ajoutés avec le CourseImporter, une unité à la fois.';

  @override
  String get courseOffline =>
      'Hors connexion, et cette page n\'a pas encore été ouverte sur ce téléphone. Connectez-vous à internet et réessayez.';

  @override
  String courseProgress(int done, int total) {
    return '$done leçons sur $total';
  }

  @override
  String courseContinueAt(String position) {
    return 'Reprendre à $position';
  }

  @override
  String get courseStart => 'Commencer';

  @override
  String get courseAllDone => 'Vous avez terminé toutes les leçons disponibles';

  @override
  String courseWave(int number) {
    return 'Étape $number';
  }

  @override
  String courseUnit(int number) {
    return 'Unité $number';
  }

  @override
  String get courseUnitNotFound => 'Unité introuvable.';

  @override
  String courseDay(int number) {
    return 'Jour $number';
  }

  @override
  String courseUnitDay(int unit, int day) {
    return 'Unité $unit, jour $day';
  }

  @override
  String coursePhraseCount(int count) {
    return '$count phrases';
  }

  @override
  String get courseTypeDialogue => 'Dialogue';

  @override
  String get courseTypeGrammar => 'Grammaire';

  @override
  String get courseTypePronunciation => 'Prononciation';

  @override
  String get courseTypeNativeTalk => 'Langue native';

  @override
  String get courseTypeDrill => 'Entraînement rapide';

  @override
  String get courseTypeWrapUp => 'Révision';

  @override
  String get courseAudioDialogueOnce => 'Dialogue, une fois';

  @override
  String get courseAudioDialogueThreeTimes => 'Dialogue, trois fois';

  @override
  String get courseAudioLesson => 'Audio de la leçon';

  @override
  String get courseLessonMarkDone => 'Terminer la leçon';

  @override
  String get courseLessonDone => 'Leçon terminée';

  @override
  String get courseLessonUndo => 'Marquer comme non terminée';

  @override
  String get courseLessonFinished =>
      'Vous avez terminé la leçon. Pratiquez maintenant les phrases.';

  @override
  String courseNextIs(String title) {
    return 'Ensuite : $title';
  }

  @override
  String get courseTabPhrases => 'Phrases';

  @override
  String get courseTabAudio => 'Audios';

  @override
  String get courseTabMaterial => 'Documents';

  @override
  String get courseTabNotes => 'Notes';

  @override
  String get courseReveal => 'Voir la traduction';

  @override
  String get coursePlayAll => 'Tout écouter';

  @override
  String get courseStop => 'Arrêter';

  @override
  String get coursePause => 'Mettre en pause';

  @override
  String get courseFullscreen => 'Plein écran';

  @override
  String get courseOpenPdf => 'Ouvrir le PDF';

  @override
  String get coursePdfError => 'Impossible d\'ouvrir le PDF.';

  @override
  String get courseNotesLabel => 'Vos notes pour cette leçon';

  @override
  String get courseNotesHint => 'Enregistrées automatiquement.';

  @override
  String get courseVideoError =>
      'Impossible de charger la vidéo. Vérifiez votre connexion.';

  @override
  String get courseSaveError =>
      'Impossible d\'enregistrer. Vérifiez votre connexion.';

  @override
  String get courseDeckAdd => 'Ajouter au deck';

  @override
  String courseDeckAddMany(int count) {
    return 'Ajouter au deck ($count)';
  }

  @override
  String get courseDeckInDeck => 'Déjà dans le deck';

  @override
  String get courseDeckReviewFirst =>
      'Vérifiez la phrase sur le web avant de l\'ajouter';

  @override
  String courseDeckAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phrases ajoutées au deck.',
      one: '1 phrase ajoutée au deck.',
    );
    return '$_temp0';
  }

  @override
  String get courseDeckAlreadyThere =>
      'Rien à ajouter : les phrases sont déjà dans le deck.';

  @override
  String get courseOpenDeck => 'Ouvrir le deck du cours';

  @override
  String get courseOpenDeckShort => 'Ouvrir le deck';

  @override
  String get courseDownload => 'Télécharger';

  @override
  String get courseDownloadUnit => 'Télécharger l\'unité';

  @override
  String get courseDownloadHint => 'Pour suivre les leçons hors connexion';

  @override
  String get courseDownloadContinue => 'Reprendre le téléchargement';

  @override
  String courseDownloadPartial(String size) {
    return 'Incomplet : $size sur le téléphone';
  }

  @override
  String courseDownloadTitle(String size) {
    return 'Télécharger $size ?';
  }

  @override
  String get courseDownloadKeepOpen =>
      'Gardez l\'application ouverte jusqu\'à la fin. En cas d\'arrêt, le téléchargement reprend où il en était.';

  @override
  String get courseDownloadMobileData =>
      'Vous utilisez les données mobiles. Si possible, attendez d\'être en Wi-Fi.';

  @override
  String get courseDownloadWaiting => 'En attente';

  @override
  String courseDownloadProgress(String received, String total) {
    return '$received sur $total';
  }

  @override
  String get courseDownloadStop => 'Arrêter le téléchargement';

  @override
  String get courseDownloaded => 'Disponible hors connexion';

  @override
  String get courseDownloadDelete => 'Supprimer le téléchargement';

  @override
  String get courseDownloadDeleteText =>
      'Les fichiers sont supprimés de ce téléphone. La progression et les notes sont conservées.';

  @override
  String get courseDownloadError =>
      'Le téléchargement a échoué. Vérifiez la connexion et l\'espace libre, puis réessayez.';

  @override
  String get navDownloads => 'Téléchargements';

  @override
  String get downloadsEmpty => 'Aucun téléchargement';

  @override
  String get downloadsEmptyHint =>
      'Ouvrez une unité d\'un cours et choisissez « Télécharger l\'unité » pour suivre les leçons hors connexion.';

  @override
  String downloadsTotal(String size) {
    return '$size sur ce téléphone';
  }

  @override
  String get downloadsVideo => 'Vidéo';

  @override
  String downloadsPhrases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Audio de $count phrases',
      one: 'Audio de 1 phrase',
    );
    return '$_temp0';
  }

  @override
  String downloadsOther(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anciens fichiers',
      one: '1 ancien fichier',
    );
    return '$_temp0';
  }

  @override
  String get downloadsOldUnit => 'Unité supprimée';

  @override
  String get downloadsUnfinished => 'Téléchargements inachevés';

  @override
  String get downloadsSelectAll => 'Tout sélectionner';

  @override
  String downloadsDeleteSelected(String size) {
    return 'Supprimer la sélection ($size)';
  }

  @override
  String downloadsDeleteTitle(String size) {
    return 'Supprimer $size ?';
  }

  @override
  String get downloadsDeleteText =>
      'Les fichiers sont supprimés de ce téléphone. Vous pouvez les télécharger à nouveau depuis la page de l\'unité. La progression et les notes sont conservées.';
}

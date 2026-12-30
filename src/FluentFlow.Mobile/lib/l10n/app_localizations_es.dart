// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'FluentFlow';

  @override
  String get appSubTitle => 'Fluidez que fluye con tu ritmo';

  @override
  String get socialCallbackAuthenticating => 'Autenticando...';

  @override
  String get socialCallbackError => 'Error de autenticación';

  @override
  String get socialCallbackRedirecting => 'Redirigiendo al inicio de sesión...';

  @override
  String get socialCallbackTokensNotReceived => 'Tokens no recibidos.';

  @override
  String socialCallbackError2(String error) {
    return 'Error en el callback: $error';
  }

  @override
  String get authOr => 'o';

  @override
  String get authContinueWithMicrosoft => 'Continuar con Microsoft';

  @override
  String authSocialLoginError(String error) {
    return 'Error en inicio de sesión social: $error';
  }

  @override
  String get navHome => 'Inicio';

  @override
  String get navDecks => 'Mis Mazos';

  @override
  String get navDecksShort => 'Mazos';

  @override
  String get navSessions => 'Sesiones';

  @override
  String get authLogin => 'Iniciar sesión';

  @override
  String get authLogout => 'Cerrar sesión';

  @override
  String get authEmail => 'Correo electrónico';

  @override
  String get authPassword => 'Contraseña';

  @override
  String get authName => 'Nombre completo';

  @override
  String get authWelcomeBack => 'Bienvenido de nuevo';

  @override
  String get authLoginSubtitle => 'Inicia sesión para continuar';

  @override
  String get authContinueGoogle => 'Continuar con Google';

  @override
  String get authContinueMicrosoft => 'Continuar con Microsoft';

  @override
  String get authContinueGitHub => 'Continuar con GitHub';

  @override
  String get authInvalidCredentials => 'Correo o contraseña incorrectos.';

  @override
  String get authSignIn => 'Iniciar sesión';

  @override
  String authSocialError(String error) {
    return 'Error en el inicio de sesión social: $error';
  }

  @override
  String get decksTitle => 'Mis Mazos';

  @override
  String get decksNew => 'Nuevo Mazo';

  @override
  String get decksNoDecks => 'Aún no tienes mazos.';

  @override
  String decksTotalCards(int count) {
    return '$count tarjetas';
  }

  @override
  String decksReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count revisiones',
      one: '$count revisión',
    );
    return '$_temp0';
  }

  @override
  String decksNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuevas',
      one: '$count nueva',
    );
    return '$_temp0';
  }

  @override
  String get decksDueToday => 'Para revisar hoy';

  @override
  String get decksNewToday => 'Nuevas hoy';

  @override
  String get decksStudiedToday => 'Estudiadas hoy';

  @override
  String get decksDetailTitle => 'Detalle del Mazo';

  @override
  String get decksNotFound => 'Mazo no encontrado.';

  @override
  String get decksNoCards => 'Sin tarjetas en este mazo.';

  @override
  String get studyPlan => 'Plan de Estudio';

  @override
  String get studyMode => 'Modo de estudio';

  @override
  String get studyListening => 'Escucha';

  @override
  String get studySpeaking => 'Habla';

  @override
  String get studyStarting => 'Iniciando...';

  @override
  String get studyStartError => 'Error al iniciar la sesión.';

  @override
  String get studyStart => 'Iniciar sesión';

  @override
  String get studyEnd => 'Terminar sesión';

  @override
  String get studyEndConfirm =>
      '¿Estás seguro de que quieres terminar la sesión?';

  @override
  String get studyHowDidItGo => '¿Cómo te fue?';

  @override
  String get studyTapToReveal => 'Toca para ver la respuesta';

  @override
  String get studyScore0 => 'Nada (0)';

  @override
  String get studyScore1 => 'Fallé (1)';

  @override
  String get studyScore2 => 'Difícil (2)';

  @override
  String get studyScore3 => 'Ok (3)';

  @override
  String get studyScore4 => 'Bien (4)';

  @override
  String get studyScore5 => 'Fácil (5)';

  @override
  String get studyComplete => '¡Sesión completada!';

  @override
  String get studyGoHome => 'Ir al inicio';

  @override
  String get studyGoDecks => 'Ver mis mazos';

  @override
  String get studyReviewedCards => 'Tarjetas revisadas';

  @override
  String get studyAverageScore => 'Puntuación media';

  @override
  String studyEndSummary(int reviewed, int total) {
    return '$reviewed de $total tarjetas revisadas serán guardadas.';
  }

  @override
  String get studyRecord => 'Grabar';

  @override
  String get studyStop => 'Parar';

  @override
  String get studyRecording => 'Grabando...';

  @override
  String get studyTranscribing => 'Transcribiendo...';

  @override
  String get studyListeningState => 'Escuchando...';

  @override
  String get studyNativeTranscription => 'Transcripción nativa (offline)';

  @override
  String get studyApiTranscription => 'Transcripción vía API';

  @override
  String get studyYouSaid => 'Dijiste:';

  @override
  String get studyTryAgain => 'Intentar de nuevo';

  @override
  String get studyNoCards => 'No hay tarjetas para revisar hoy en este modo.';

  @override
  String get studyOfflineNative => 'Sin conexión — transcripción nativa activa';

  @override
  String get studyOfflineReviews =>
      'Modo sin conexión — las revisiones se sincronizarán';

  @override
  String get studyListeningEmoji => '🎧 Escucha';

  @override
  String get studySpeakingEmoji => '🗣️ Habla';

  @override
  String get sessionsTitle => 'Sesiones de Estudio';

  @override
  String get sessionsAll => 'Todas';

  @override
  String get sessionsDuration => 'Duración';

  @override
  String get sessionsNoSessions => 'No se encontraron sesiones.';

  @override
  String get sessionsDetailTitle => 'Detalle de Sesión';

  @override
  String get sessionsNotFound => 'Sesión no encontrada.';

  @override
  String get sessionsScoreDistribution => 'Distribución de puntuaciones';

  @override
  String sessionsReviewedCount(int count) {
    return 'Tarjetas revisadas ($count)';
  }

  @override
  String sessionsIntervalChange(int prev, int next) {
    return 'Intervalo: ${prev}d → ${next}d';
  }

  @override
  String sessionsReviewedCards(int reviewed, int total) {
    return 'Tarjetas revisadas $reviewed de $total';
  }

  @override
  String get profileTitle => 'Mi perfil';

  @override
  String get profileName => 'Nombre completo';

  @override
  String get profileEmail => 'Correo electrónico';

  @override
  String get profileChangePassword => 'Cambiar contraseña';

  @override
  String get profileCurrentPassword => 'Contraseña actual';

  @override
  String get profileNewPassword => 'Nueva contraseña';

  @override
  String get profileSave => 'Guardar cambios';

  @override
  String get profileRemovePhoto => 'Eliminar foto';

  @override
  String get profileAvatarTooBig => 'Imagen demasiado grande. Máximo 200 KB.';

  @override
  String get commonHello => 'Hola';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonEdit => 'Editar';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get commonBack => 'Volver';

  @override
  String get commonLoading => 'Cargando...';

  @override
  String get commonOk => 'Ok';

  @override
  String get commonError => 'Ocurrió un error. Inténtalo de nuevo.';

  @override
  String get commonStudy => 'Estudiar';

  @override
  String get commonDetails => 'Ver detalles';

  @override
  String get commonLanguage => 'Idioma';

  @override
  String get commonUpToDate => 'Al día';

  @override
  String get commonToday => 'Hoy';

  @override
  String get commonNew => 'Nuevas';

  @override
  String get commonStudied => 'Estudiadas';

  @override
  String get commonOr => 'o';

  @override
  String get commonTotal => 'Total';

  @override
  String get commonPlay => 'Reproducir';

  @override
  String commonAudioError(String error) {
    return 'Error al reproducir audio: $error';
  }

  @override
  String get commonCards => 'tarjetas';

  @override
  String get commonScore => 'puntuación';

  @override
  String get cefrA1 => 'Principiante';

  @override
  String get cefrA2 => 'Elemental';

  @override
  String get cefrB1 => 'Intermedio';

  @override
  String get cefrB2 => 'Intermedio Alto';

  @override
  String get cefrC1 => 'Avanzado';

  @override
  String get cefrC2 => 'Competente';

  @override
  String get offlineBanner =>
      'Modo sin conexión — los cambios se sincronizarán';

  @override
  String get aboutTitle => 'Acerca de';

  @override
  String get aboutDescription =>
      'FluentFlow es una plataforma para aprender idiomas, centrada en escuchar y hablar.';

  @override
  String get aboutCourses =>
      'Clases en vídeo con frases, audios, PDF y notas. Puedes añadir las frases a un mazo.';

  @override
  String get aboutDecks =>
      'Repetición espaciada: cada tarjeta vuelve en el momento adecuado, para escuchar o hablar.';

  @override
  String get aboutPodcasts => 'Diálogos cotidianos con el texto sincronizado.';

  @override
  String get aboutOfflineTitle => 'Sin internet';

  @override
  String get aboutOffline =>
      'Estudia los mazos y las unidades descargadas. El progreso se envía cuando vuelva la conexión.';

  @override
  String get aboutWebOnly =>
      'En la versión Web también puedes crear y editar tarjetas y mazos, y hacer los quizzes y la práctica rápida de los cursos.';

  @override
  String get aboutWebNote =>
      'Para añadir, editar o eliminar tarjetas y mazos, utiliza la versión Web de FluentFlow.';

  @override
  String aboutVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get homeSubtitle =>
      'Listening, speaking y repetición espaciada (SM‑2) en un flujo continuo de aprendizaje, con paneles inteligentes y retroalimentación real sobre tu progreso.';

  @override
  String get homeStartNow => 'Comenzar ahora';

  @override
  String get homeAlreadyHaveAccount => 'Ya tengo cuenta';

  @override
  String get homeSmartDashboard => 'Panel Inteligente';

  @override
  String get homeTrackDailyProgress => 'Sigue tu progreso diario';

  @override
  String get homeAverageEf => 'EF medio';

  @override
  String get homeProgress30Days => 'Progreso (últimos 30 días)';

  @override
  String get homeSpeakingSession => 'Sesión de Speaking';

  @override
  String get homeWhyDifferent => '¿Por qué FluentFlow es diferente?';

  @override
  String get homeFeatureMultimodal => 'Estudio multimodal';

  @override
  String get homeFeatureMultimodalDesc =>
      'Listening y speaking en el mismo mazo, con métricas separadas e historial unificado.';

  @override
  String get homeFeatureSm2 => 'SM‑2 real';

  @override
  String get homeFeatureSm2Desc =>
      'Intervalos, EF y repeticiones calculados con el algoritmo original de repetición espaciada.';

  @override
  String get homeFeatureDashboards => 'Paneles accionables';

  @override
  String get homeFeatureDashboardsDesc =>
      'Actividad diaria, distribución de puntuaciones, nuevas/due/overdue y planificación del día.';

  @override
  String get homeFeaturePronunciation => 'Feedback de pronunciación';

  @override
  String get homeFeaturePronunciationDesc =>
      'Similaridad de Levenshtein en tiempo real — sabes exactamente dónde mejorar.';

  @override
  String get homeHowItWorks => '¿Cómo funciona?';

  @override
  String get homeStepCreateAccount => 'Crea tu cuenta.';

  @override
  String get homeStepCreateAccountDesc =>
      'Acceso seguro con JWT o inicio de sesión social.';

  @override
  String get homeStepCreateDeck => 'Crea un mazo y sube audio.';

  @override
  String get homeStepCreateDeckDesc => 'Whisper transcribe automáticamente.';

  @override
  String get homeStepShortSessions => 'Estudia en sesiones cortas.';

  @override
  String get homeStepShortSessionsDesc =>
      'El sistema selecciona nuevas, due y overdue.';

  @override
  String get homeStepTrackDashboard => 'Sigue el panel.';

  @override
  String get homeStepTrackDashboardDesc =>
      'Ajusta tu ritmo según los últimos 30 días.';

  @override
  String get homeCtaTitle => '¿Listo para poner tu inglés en flujo?';

  @override
  String get homeCtaSubtitle => 'Crea tu cuenta y empieza a mejorar hoy mismo.';

  @override
  String get homeCtaButton => 'Crear cuenta gratuita';

  @override
  String get navPodcasts => 'Podcasts';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String studyRepeatCount(int current, int total) {
    return 'Repetición $current/$total';
  }

  @override
  String get studySpeed => 'Velocidad';

  @override
  String get podcastsAudioError => 'No se pudo reproducir el audio.';

  @override
  String get podcastsAutoNext => 'Pasar al siguiente episodio automáticamente';

  @override
  String get podcastsContinue => 'Continuar';

  @override
  String get podcastsContinueListening => 'Continuar donde lo dejaste';

  @override
  String get podcastsEmpty =>
      'Todavía no tienes episodios. Sube los archivos del PodcastGenerator en el sitio web (Podcasts → Subir episodios).';

  @override
  String get podcastsEpisodeFinished => '¡Episodio terminado!';

  @override
  String get podcastsFavorite => 'Favorito';

  @override
  String get podcastsFilterAll => 'Todos';

  @override
  String get podcastsFilterCompleted => 'Escuchados';

  @override
  String get podcastsFilterFavorites => 'Favoritos';

  @override
  String get podcastsFilterInProgress => 'En curso';

  @override
  String get podcastsFilterNotStarted => 'Sin escuchar';

  @override
  String get podcastsFollowText => 'Seguir el texto';

  @override
  String get podcastsGeneral => 'General';

  @override
  String podcastsGroupProgress(int completed, int total) {
    return '$completed de $total escuchados';
  }

  @override
  String get podcastsHomeSubtitle =>
      'Diálogos cotidianos con texto sincronizado';

  @override
  String get podcastsListen => 'Escuchar';

  @override
  String get podcastsListenAgain => 'Escuchar de nuevo';

  @override
  String get podcastsMarkListened => 'Marcar como escuchado';

  @override
  String get podcastsMarkUnlistened => 'Marcar como no escuchado';

  @override
  String get podcastsMarkedListened => 'Episodio marcado como escuchado.';

  @override
  String get podcastsMarkedUnlistened => 'Episodio marcado como no escuchado.';

  @override
  String get podcastsNextEpisode => 'Siguiente episodio';

  @override
  String podcastsNextIn(String title, int seconds) {
    return 'Siguiente: $title en $seconds s';
  }

  @override
  String get podcastsNextLine => 'Siguiente frase';

  @override
  String get podcastsNoMatches => 'Ningún episodio coincide con los filtros.';

  @override
  String get podcastsPlayNow => 'Escuchar ya';

  @override
  String get podcastsPreviousEpisode => 'Episodio anterior';

  @override
  String get podcastsPreviousLine => 'Frase anterior';

  @override
  String get podcastsRepeatLine => 'Repetir la frase actual';

  @override
  String get podcastsRestart => 'Empezar de nuevo';

  @override
  String podcastsResumePrompt(String position) {
    return 'Te detuviste en $position. ¿Continuar o empezar de nuevo?';
  }

  @override
  String podcastsSeason(int season) {
    return 'Temporada $season';
  }

  @override
  String get podcastsSectionDialogue => 'Diálogo';

  @override
  String get podcastsSectionIntro => 'Introducción';

  @override
  String get podcastsSectionOutro => 'Cierre';

  @override
  String get podcastsSectionReview => 'Repaso';

  @override
  String get podcastsSettings => 'Ajustes del reproductor';

  @override
  String get podcastsShowTranslation => 'Mostrar traducción';

  @override
  String podcastsSlowVersion(String tempo) {
    return 'Versión lenta ($tempo)';
  }

  @override
  String get podcastsSpeed => 'Velocidad';

  @override
  String get podcastsStatsCompleted => 'Episodios escuchados';

  @override
  String get podcastsStatsInProgress => 'En curso';

  @override
  String get podcastsStatsMinutes => 'Minutos escuchados';

  @override
  String podcastsStoppedAt(String position, String duration) {
    return 'Te detuviste en $position de $duration';
  }

  @override
  String get podcastsSubtitle =>
      'Escucha diálogos del día a día y sigue el texto frase a frase.';

  @override
  String podcastsTimesListened(int count) {
    return 'Escuchado $count×';
  }

  @override
  String get podcastsTitle => 'Podcasts';

  @override
  String get podcastsUpNext => 'A continuación';

  @override
  String get podcastsDelete => 'Eliminar episodio';

  @override
  String podcastsDeleteConfirm(String title) {
    return '¿Eliminar el episodio \"$title\"? Se borrarán los audios y el progreso.';
  }

  @override
  String get podcastsDeleted => 'Episodio eliminado.';

  @override
  String get navCourses => 'Cursos';

  @override
  String get courseHomeSubtitle => 'Clases en vídeo, con frases y audios';

  @override
  String get courseEmpty => 'Todavía no tienes cursos';

  @override
  String get courseEmptyHint =>
      'Los cursos se añaden con el CourseImporter, una unidad cada vez.';

  @override
  String get courseOffline =>
      'Sin conexión, y esta página todavía no se ha abierto en este teléfono. Conéctate a internet e inténtalo de nuevo.';

  @override
  String courseProgress(int done, int total) {
    return '$done de $total clases';
  }

  @override
  String courseContinueAt(String position) {
    return 'Continuar en $position';
  }

  @override
  String get courseStart => 'Empezar';

  @override
  String get courseAllDone => 'Has completado todas las clases disponibles';

  @override
  String courseWave(int number) {
    return 'Etapa $number';
  }

  @override
  String courseUnit(int number) {
    return 'Unidad $number';
  }

  @override
  String get courseUnitNotFound => 'Unidad no encontrada.';

  @override
  String courseDay(int number) {
    return 'Día $number';
  }

  @override
  String courseUnitDay(int unit, int day) {
    return 'Unidad $unit, día $day';
  }

  @override
  String coursePhraseCount(int count) {
    return '$count frases';
  }

  @override
  String get courseTypeDialogue => 'Diálogo';

  @override
  String get courseTypeGrammar => 'Gramática';

  @override
  String get courseTypePronunciation => 'Pronunciación';

  @override
  String get courseTypeNativeTalk => 'Habla nativa';

  @override
  String get courseTypeDrill => 'Práctica rápida';

  @override
  String get courseTypeWrapUp => 'Repaso';

  @override
  String get courseAudioDialogueOnce => 'Diálogo, una vez';

  @override
  String get courseAudioDialogueThreeTimes => 'Diálogo, tres veces';

  @override
  String get courseAudioLesson => 'Audio de la clase';

  @override
  String get courseLessonMarkDone => 'Completar clase';

  @override
  String get courseLessonDone => 'Clase completada';

  @override
  String get courseLessonUndo => 'Marcar como no completada';

  @override
  String get courseLessonFinished =>
      'Has llegado al final de la clase. Practica ahora las frases.';

  @override
  String courseNextIs(String title) {
    return 'A continuación: $title';
  }

  @override
  String get courseTabPhrases => 'Frases';

  @override
  String get courseTabAudio => 'Audios';

  @override
  String get courseTabMaterial => 'Material';

  @override
  String get courseTabNotes => 'Notas';

  @override
  String get courseReveal => 'Ver traducción';

  @override
  String get coursePlayAll => 'Escuchar todas';

  @override
  String get courseStop => 'Parar';

  @override
  String get coursePause => 'Pausar';

  @override
  String get courseFullscreen => 'Pantalla completa';

  @override
  String get courseOpenPdf => 'Abrir PDF';

  @override
  String get coursePdfError => 'No se pudo abrir el PDF.';

  @override
  String get courseNotesLabel => 'Tus notas de esta clase';

  @override
  String get courseNotesHint => 'Se guardan automáticamente.';

  @override
  String get courseVideoError =>
      'No se pudo cargar el vídeo. Comprueba la conexión.';

  @override
  String get courseSaveError => 'No se pudo guardar. Comprueba la conexión.';

  @override
  String get courseDeckAdd => 'Añadir al mazo';

  @override
  String courseDeckAddMany(int count) {
    return 'Añadir al mazo ($count)';
  }

  @override
  String get courseDeckInDeck => 'Ya está en el mazo';

  @override
  String get courseDeckReviewFirst =>
      'Revisa la frase en la web antes de añadirla';

  @override
  String courseDeckAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frases añadidas al mazo.',
      one: '1 frase añadida al mazo.',
    );
    return '$_temp0';
  }

  @override
  String get courseDeckAlreadyThere =>
      'Nada que añadir: las frases ya están en el mazo.';

  @override
  String get courseOpenDeck => 'Abrir mazo del curso';

  @override
  String get courseOpenDeckShort => 'Abrir mazo';

  @override
  String get courseDownload => 'Descargar';

  @override
  String get courseDownloadUnit => 'Descargar unidad';

  @override
  String get courseDownloadHint => 'Para ver las clases sin internet';

  @override
  String get courseDownloadContinue => 'Continuar la descarga';

  @override
  String courseDownloadPartial(String size) {
    return 'Incompleto: $size en el teléfono';
  }

  @override
  String courseDownloadTitle(String size) {
    return '¿Descargar $size?';
  }

  @override
  String get courseDownloadKeepOpen =>
      'Mantén la app abierta hasta que termine. Si se detiene, continúa donde se quedó.';

  @override
  String get courseDownloadMobileData =>
      'Estás usando datos móviles. Si puedes, espera a tener wifi.';

  @override
  String get courseDownloadWaiting => 'En espera';

  @override
  String courseDownloadProgress(String received, String total) {
    return '$received de $total';
  }

  @override
  String get courseDownloadStop => 'Detener la descarga';

  @override
  String get courseDownloaded => 'Disponible sin internet';

  @override
  String get courseDownloadDelete => 'Eliminar la descarga';

  @override
  String get courseDownloadDeleteText =>
      'Los archivos se borran de este teléfono. El progreso y las notas se conservan.';

  @override
  String get courseDownloadError =>
      'La descarga falló. Comprueba la conexión y el espacio libre e inténtalo de nuevo.';

  @override
  String get navDownloads => 'Descargas';

  @override
  String get downloadsEmpty => 'Nada descargado';

  @override
  String get downloadsEmptyHint =>
      'Abre una unidad de un curso y elige \"Descargar unidad\" para ver las clases sin internet.';

  @override
  String downloadsTotal(String size) {
    return '$size en este teléfono';
  }

  @override
  String get downloadsVideo => 'Vídeo';

  @override
  String downloadsPhrases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Audio de $count frases',
      one: 'Audio de 1 frase',
    );
    return '$_temp0';
  }

  @override
  String downloadsOther(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos antiguos',
      one: '1 archivo antiguo',
    );
    return '$_temp0';
  }

  @override
  String get downloadsOldUnit => 'Unidad que ya no existe';

  @override
  String get downloadsUnfinished => 'Descargas a medias';

  @override
  String get downloadsSelectAll => 'Seleccionar todo';

  @override
  String downloadsDeleteSelected(String size) {
    return 'Eliminar seleccionados ($size)';
  }

  @override
  String downloadsDeleteTitle(String size) {
    return '¿Eliminar $size?';
  }

  @override
  String get downloadsDeleteText =>
      'Los archivos se borran de este teléfono y puedes volver a descargarlos en la página de la unidad. El progreso y las notas se conservan.';
}

// DTOs dos cursos — espelham FluentFlow.Core/DTOs/CourseDto.cs (JSON camelCase).

int _int(dynamic v, [int fallback = 0]) => (v as num?)?.toInt() ?? fallback;

List<T> _list<T>(dynamic v, T Function(Map<String, dynamic>) parse) =>
    (v as List? ?? const []).map((e) => parse(e as Map<String, dynamic>)).toList();

class CourseListItemDto {
  final String id;
  final String title;
  final String language;
  final String nativeLanguage;
  final int totalUnits;
  final int totalLessons;
  final int completedLessons;

  CourseListItemDto.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      title = j['title'] as String? ?? '',
      language = j['language'] as String? ?? 'en',
      nativeLanguage = j['nativeLanguage'] as String? ?? 'pt',
      totalUnits = _int(j['totalUnits']),
      totalLessons = _int(j['totalLessons']),
      completedLessons = _int(j['completedLessons']);
}

class LessonSummaryDto {
  final String id;
  final String type;
  final String title;
  final int day;
  final int durationMs;
  final int phraseCount;
  final int phrasesToReview;
  final int positionMs;
  final bool isCompleted;

  const LessonSummaryDto({
    required this.id,
    required this.type,
    required this.title,
    required this.day,
    required this.durationMs,
    required this.phraseCount,
    required this.phrasesToReview,
    required this.positionMs,
    required this.isCompleted,
  });

  LessonSummaryDto.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      type = j['type'] as String? ?? '',
      title = j['title'] as String? ?? '',
      day = _int(j['day']),
      durationMs = _int(j['durationMs']),
      phraseCount = _int(j['phraseCount']),
      phrasesToReview = _int(j['phrasesToReview']),
      positionMs = _int(j['positionMs']),
      isCompleted = j['isCompleted'] as bool? ?? false;

  LessonSummaryDto withProgress({int? positionMs, bool? isCompleted}) => LessonSummaryDto(
    id: id,
    type: type,
    title: title,
    day: day,
    durationMs: durationMs,
    phraseCount: phraseCount,
    phrasesToReview: phrasesToReview,
    positionMs: positionMs ?? this.positionMs,
    isCompleted: isCompleted ?? this.isCompleted,
  );
}

class CourseUnitDto {
  final String id;
  final int wave;
  final int number;
  final String title;
  final int? bestQuizScore;
  final List<LessonSummaryDto> lessons;

  const CourseUnitDto({
    required this.id,
    required this.wave,
    required this.number,
    required this.title,
    required this.bestQuizScore,
    required this.lessons,
  });

  CourseUnitDto.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      wave = _int(j['wave']),
      number = _int(j['number']),
      title = j['title'] as String? ?? '',
      bestQuizScore = (j['bestQuizScore'] as num?)?.toInt(),
      lessons = _list(j['lessons'], LessonSummaryDto.fromJson);

  // Contados aqui, para incluírem o progresso ainda por enviar
  int get totalLessons => lessons.length;
  int get completedLessons => lessons.where((l) => l.isCompleted).length;
  bool get isCompleted => lessons.isNotEmpty && completedLessons == totalLessons;

  CourseUnitDto withLessons(List<LessonSummaryDto> lessons) => CourseUnitDto(
    id: id,
    wave: wave,
    number: number,
    title: title,
    bestQuizScore: bestQuizScore,
    lessons: lessons,
  );
}

class CourseMapDto {
  final String id;
  final String title;
  final String language;
  final String nativeLanguage;
  final String? continueLessonId;
  final String? deckId;
  final List<CourseUnitDto> units;

  const CourseMapDto({
    required this.id,
    required this.title,
    required this.language,
    required this.nativeLanguage,
    required this.continueLessonId,
    required this.deckId,
    required this.units,
  });

  CourseMapDto.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      title = j['title'] as String? ?? '',
      language = j['language'] as String? ?? 'en',
      nativeLanguage = j['nativeLanguage'] as String? ?? 'pt',
      continueLessonId = j['continueLessonId'] as String?,
      deckId = j['deckId'] as String?,
      units = _list(j['units'], CourseUnitDto.fromJson);

  int get totalLessons => units.fold(0, (sum, u) => sum + u.totalLessons);
  int get completedLessons => units.fold(0, (sum, u) => sum + u.completedLessons);

  CourseMapDto withUnits(List<CourseUnitDto> units, String? continueLessonId) => CourseMapDto(
    id: id,
    title: title,
    language: language,
    nativeLanguage: nativeLanguage,
    continueLessonId: continueLessonId,
    deckId: deckId,
    units: units,
  );
}

class LessonAssetDto {
  /// Video, LessonAudio, DialogueOnce, DialogueThreeTimes, WalkAndTalk ou Pdf
  final String kind;

  /// Link temporário, relativo à API. Pedir a aula de novo renova-o.
  final String url;
  final int sizeBytes;
  final int durationMs;

  LessonAssetDto.fromJson(Map<String, dynamic> j)
    : kind = j['kind'] as String? ?? '',
      url = j['url'] as String? ?? '',
      sizeBytes = _int(j['sizeBytes']),
      durationMs = _int(j['durationMs']);
}

class LessonPhraseDto {
  final String id;
  final String text;
  final String? translation;
  final String? audioUrl;
  final String? groupKey;
  final bool needsReview;
  final bool inDeck;

  LessonPhraseDto.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      text = j['text'] as String? ?? '',
      translation = j['translation'] as String?,
      audioUrl = j['audioUrl'] as String?,
      groupKey = j['groupKey'] as String?,
      needsReview = j['needsReview'] as bool? ?? false,
      inDeck = j['inDeck'] as bool? ?? false;
}

class LessonProgressDto {
  final int positionMs;
  final bool isCompleted;
  final String? notes;

  const LessonProgressDto({this.positionMs = 0, this.isCompleted = false, this.notes});

  LessonProgressDto.fromJson(Map<String, dynamic> j)
    : positionMs = _int(j['positionMs']),
      isCompleted = j['isCompleted'] as bool? ?? false,
      notes = j['notes'] as String?;
}

class LessonDetailDto {
  final String id;
  final String courseId;
  final String courseTitle;
  final int unitNumber;
  final String unitTitle;
  final String type;
  final String title;
  final int day;
  final int durationMs;
  final List<LessonAssetDto> assets;
  final List<LessonPhraseDto> phrases;
  final LessonProgressDto progress;
  final String? previousLessonId;
  final String? nextLessonId;
  final String? nextLessonTitle;

  const LessonDetailDto({
    required this.id,
    required this.courseId,
    required this.courseTitle,
    required this.unitNumber,
    required this.unitTitle,
    required this.type,
    required this.title,
    required this.day,
    required this.durationMs,
    required this.assets,
    required this.phrases,
    required this.progress,
    required this.previousLessonId,
    required this.nextLessonId,
    required this.nextLessonTitle,
  });

  LessonDetailDto.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      courseId = j['courseId'] as String,
      courseTitle = j['courseTitle'] as String? ?? '',
      unitNumber = _int(j['unitNumber']),
      unitTitle = j['unitTitle'] as String? ?? '',
      type = j['type'] as String? ?? '',
      title = j['title'] as String? ?? '',
      day = _int(j['day']),
      durationMs = _int(j['durationMs']),
      assets = _list(j['assets'], LessonAssetDto.fromJson),
      phrases = _list(j['phrases'], LessonPhraseDto.fromJson),
      progress = LessonProgressDto.fromJson(j['progress'] as Map<String, dynamic>? ?? const {}),
      previousLessonId = j['previousLessonId'] as String?,
      nextLessonId = j['nextLessonId'] as String?,
      nextLessonTitle = j['nextLessonTitle'] as String?;

  LessonDetailDto withProgress(LessonProgressDto progress) => LessonDetailDto(
    id: id,
    courseId: courseId,
    courseTitle: courseTitle,
    unitNumber: unitNumber,
    unitTitle: unitTitle,
    type: type,
    title: title,
    day: day,
    durationMs: durationMs,
    assets: assets,
    phrases: phrases,
    progress: progress,
    previousLessonId: previousLessonId,
    nextLessonId: nextLessonId,
    nextLessonTitle: nextLessonTitle,
  );
}

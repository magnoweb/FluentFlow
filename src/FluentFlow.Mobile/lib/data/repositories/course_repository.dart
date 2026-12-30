import 'dart:convert';
import 'package:dio/dio.dart';

import '../../core/errors/app_exception.dart';
import '../dto/course_dto.dart';
import '../local/daos/course_dao.dart';
import '../local/database.dart';
import '../remote/api_client.dart';

/// Cursos: primeiro a API; sem ligação, a última resposta guardada.
/// O progresso grava-se sempre no telemóvel e segue para a API quando houver ligação.
class CourseRepository {
  final ApiClient _api;
  final CourseDao _dao;

  CourseRepository(this._api, this._dao);

  Future<List<CourseListItemDto>> getCourses() async {
    final (data, _) = await _load('courses', () async => {'items': await _api.getCourses()});
    return (data['items'] as List)
        .map((e) => CourseListItemDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<CourseMapDto> getMap(String courseId) async {
    final (data, savedAtUs) = await _load('course:$courseId', () => _api.getCourseMap(courseId));
    return mergeMap(CourseMapDto.fromJson(data), await _newerThan(savedAtUs));
  }

  Future<LessonDetailDto> getLesson(String lessonId) async {
    final (data, savedAtUs) = await _load('lesson:$lessonId', () => _api.getLesson(lessonId));
    final lesson = LessonDetailDto.fromJson(data);
    final local = (await _newerThan(savedAtUs))[lessonId];
    if (local == null) return lesson;
    return lesson.withProgress(
      LessonProgressDto(
        positionMs: local.positionMs ?? lesson.progress.positionMs,
        isCompleted: local.isCompleted ?? lesson.progress.isCompleted,
        notes: local.notes ?? lesson.progress.notes,
      ),
    );
  }

  /// Os mapas de cursos guardados, sem ir à API.
  Future<List<CourseMapDto>> getSavedMaps() async => [
    for (final cached in await _dao.getMapCaches())
      CourseMapDto.fromJson(jsonDecode(cached.body) as Map<String, dynamic>),
  ];

  /// A última resposta guardada desta aula, sem ir à API.
  Future<LessonDetailDto?> getSavedLesson(String lessonId) async {
    final cached = await _dao.getCache('lesson:$lessonId');
    return cached == null ? null : LessonDetailDto.fromJson(jsonDecode(cached.body) as Map<String, dynamic>);
  }

  /// Nunca falha por falta de rede: fica guardado para enviar depois.
  Future<void> saveProgress(String lessonId, {int? positionMs, bool? isCompleted, String? notes}) async =>
      _send(await _dao.saveProgress(lessonId, positionMs: positionMs, isCompleted: isCompleted, notes: notes));

  /// Precisa de rede: os cards são criados na API.
  Future<({String? deckId, int added})> addToDeck(String courseId, List<String> phraseIds) async {
    final data = await _api.addPhrasesToDeck(courseId, phraseIds);
    return (deckId: data['deckId'] as String?, added: (data['added'] as num?)?.toInt() ?? 0);
  }

  String mediaUrl(String path) => _api.mediaUrl(path);

  /// Envia o progresso feito sem internet.
  Future<void> pushPending() async {
    for (final progress in await _dao.getPendingProgress()) {
      if (!await _send(progress)) return; // continua sem rede: fica para a próxima
    }
  }

  /// false se não houve ligação (ou a API falhou) e vale a pena tentar mais tarde.
  Future<bool> _send(LocalLessonProgress p) async {
    try {
      await _api.updateLessonProgress(
        p.lessonId,
        positionMs: p.positionMs,
        isCompleted: p.isCompleted,
        notes: p.notes,
      );
      await _dao.markSent(p);
      await _updateCaches(p);
      return true;
    } on NotFoundException {
      await _dao.removeProgress(p.lessonId); // a aula foi eliminada
      return true;
    } on DioException catch (e) {
      if (e.response?.statusCode != 400) return false;
      await _dao.removeProgress(p.lessonId); // a API recusou: repetir daria o mesmo
      return true;
    }
  }

  /// O que a API já aceitou passa também para as respostas guardadas, que só voltam a ser lidas com rede.
  Future<void> _updateCaches(LocalLessonProgress p) async {
    void apply(Map<String, dynamic> target) {
      if (p.positionMs != null) target['positionMs'] = p.positionMs;
      if (p.isCompleted != null) target['isCompleted'] = p.isCompleted;
    }

    final cached = await _dao.getCache('lesson:${p.lessonId}');
    if (cached != null) {
      final lesson = jsonDecode(cached.body) as Map<String, dynamic>;
      final progress = (lesson['progress'] ??= <String, dynamic>{}) as Map<String, dynamic>;
      apply(progress);
      if (p.notes != null) progress['notes'] = p.notes;
      await _dao.putCache(cached.cacheKey, jsonEncode(lesson), cached.savedAtUs);
    }

    for (final cached in await _dao.getMapCaches()) {
      final map = jsonDecode(cached.body) as Map<String, dynamic>;
      final lessons = <Map<String, dynamic>>[
        for (final unit in map['units'] as List? ?? const [])
          for (final lesson in (unit as Map<String, dynamic>)['lessons'] as List? ?? const [])
            if ((lesson as Map<String, dynamic>)['id'] == p.lessonId) lesson,
      ];
      if (lessons.isEmpty) continue;
      lessons.forEach(apply);
      await _dao.putCache(cached.cacheKey, jsonEncode(map), cached.savedAtUs);
    }
  }

  /// A resposta e o momento em que foi obtida.
  Future<(Map<String, dynamic>, int)> _load(
    String key,
    Future<Map<String, dynamic>> Function() fetch,
  ) async {
    // Antes do pedido: o que se fizer enquanto ele vai a caminho é mais recente do que a resposta
    final startedUs = DateTime.now().microsecondsSinceEpoch;
    try {
      final data = await fetch();
      await _dao.putCache(key, jsonEncode(data), startedUs);
      return (data, startedUs);
    } on NotFoundException {
      await _dao.removeCache(key);
      rethrow;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status != null && status < 500) rethrow; // sessão expirada, etc.: não é falta de rede
      final cached = await _dao.getCache(key);
      if (cached == null) throw const NetworkException();
      return (jsonDecode(cached.body) as Map<String, dynamic>, cached.savedAtUs);
    }
  }

  /// Progresso deste telemóvel que os dados obtidos em [savedAtUs] ainda não incluem.
  Future<Map<String, LocalLessonProgress>> _newerThan(int savedAtUs) async => {
    for (final p in await _dao.getAllProgress())
      if (p.isDirty || p.updatedAtUs > savedAtUs) p.lessonId: p,
  };

  /// Junta ao mapa o progresso local e volta a escolher a aula a continuar.
  static CourseMapDto mergeMap(CourseMapDto map, Map<String, LocalLessonProgress> local) {
    if (local.isEmpty) return map;

    final units = [
      for (final unit in map.units)
        unit.withLessons([
          for (final lesson in unit.lessons)
            lesson.withProgress(
              positionMs: local[lesson.id]?.positionMs,
              isCompleted: local[lesson.id]?.isCompleted,
            ),
        ]),
    ];
    final open = [
      for (final unit in units)
        for (final lesson in unit.lessons)
          if (!lesson.isCompleted) lesson.id,
    ];

    // Mesma regra da API: a aula aberta mais recentemente por concluir; senão, a primeira por concluir
    final recent = open.where(local.containsKey).toList()
      ..sort((a, b) => local[b]!.updatedAtUs.compareTo(local[a]!.updatedAtUs));
    final next =
        recent.firstOrNull ??
        (open.contains(map.continueLessonId) ? map.continueLessonId : open.firstOrNull);
    return map.withUnits(units, next);
  }
}

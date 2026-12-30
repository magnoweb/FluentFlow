import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/course_tables.dart';

part 'course_dao.g.dart';

@DriftAccessor(tables: [CourseCacheTable, LessonProgressTable])
class CourseDao extends DatabaseAccessor<AppDatabase> with _$CourseDaoMixin {
  CourseDao(super.db);

  // ── Cache ──────────────────────────────────────────────────────────────────
  Future<CourseCacheData?> getCache(String key) =>
      (select(courseCacheTable)..where((c) => c.cacheKey.equals(key))).getSingleOrNull();

  /// [savedAtUs]: quando começou o pedido que deu esta resposta.
  Future<void> putCache(String key, String body, int savedAtUs) => into(courseCacheTable).insertOnConflictUpdate(
    CourseCacheTableCompanion.insert(cacheKey: key, body: body, savedAtUs: savedAtUs),
  );

  /// Mapas de cursos guardados.
  Future<List<CourseCacheData>> getMapCaches() =>
      (select(courseCacheTable)..where((c) => c.cacheKey.like('course:%'))).get();

  Future<void> removeCache(String key) =>
      (delete(courseCacheTable)..where((c) => c.cacheKey.equals(key))).go();

  // ── Ficheiros descarregados ────────────────────────────────────────────────
  $CourseFileTableTable get _files => attachedDatabase.courseFileTable;

  Future<CourseFileData?> getFile(String path) =>
      (select(_files)..where((f) => f.path.equals(path))).getSingleOrNull();

  Future<List<CourseFileData>> getUnitFiles(String unitId) =>
      (select(_files)..where((f) => f.unitId.equals(unitId))).get();

  Future<List<CourseFileData>> getAllFiles() => select(_files).get();

  Future<void> putFile(String path, String unitId, int sizeBytes) => into(_files).insertOnConflictUpdate(
    CourseFileTableCompanion.insert(
      path: path,
      unitId: unitId,
      sizeBytes: sizeBytes,
      downloadedAtUs: DateTime.now().microsecondsSinceEpoch,
    ),
  );

  Future<void> removeFile(String path) => (delete(_files)..where((f) => f.path.equals(path))).go();

  // ── Progresso ──────────────────────────────────────────────────────────────
  Future<List<LocalLessonProgress>> getAllProgress() => select(lessonProgressTable).get();

  Future<LocalLessonProgress?> getProgress(String lessonId) =>
      (select(lessonProgressTable)..where((p) => p.lessonId.equals(lessonId))).getSingleOrNull();

  Future<List<LocalLessonProgress>> getPendingProgress() =>
      (select(lessonProgressTable)..where((p) => p.isDirty.equals(true))).get();

  /// Junta a alteração ao que já estava por enviar. Os campos a null ficam como estão.
  Future<LocalLessonProgress> saveProgress(
    String lessonId, {
    int? positionMs,
    bool? isCompleted,
    String? notes,
  }) => transaction(() async {
    final old = await getProgress(lessonId);
    // O que já foi enviado não se repete: podia ter mudado entretanto na Web
    final pending = old != null && old.isDirty ? old : null;
    final now = DateTime.now().microsecondsSinceEpoch;

    final row = LocalLessonProgress(
      lessonId: lessonId,
      positionMs: positionMs ?? pending?.positionMs,
      isCompleted: isCompleted ?? pending?.isCompleted,
      notes: notes ?? pending?.notes,
      isDirty: true,
      // Tem de mudar sempre: é por aqui que markSent sabe se houve outra alteração
      updatedAtUs: old != null && old.updatedAtUs >= now ? old.updatedAtUs + 1 : now,
    );
    // toCompanion(false): por omissão o Drift ignora os null, e ficavam os valores antigos
    await into(lessonProgressTable).insertOnConflictUpdate(row.toCompanion(false));
    return row;
  });

  /// Só marca como enviado se nada mudou enquanto o pedido ia a caminho.
  Future<void> markSent(LocalLessonProgress sent) =>
      (update(lessonProgressTable)
            ..where((p) => p.lessonId.equals(sent.lessonId) & p.updatedAtUs.equals(sent.updatedAtUs)))
          .write(const LessonProgressTableCompanion(isDirty: Value(false)));

  Future<void> removeProgress(String lessonId) =>
      (delete(lessonProgressTable)..where((p) => p.lessonId.equals(lessonId))).go();
}

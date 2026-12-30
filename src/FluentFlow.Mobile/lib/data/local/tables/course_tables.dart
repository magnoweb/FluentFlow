import 'package:drift/drift.dart';

/// Últimas respostas da API sobre cursos (lista, mapa e aulas), para abrir sem internet.
@DataClassName('CourseCacheData')
class CourseCacheTable extends Table {
  /// 'courses', 'course:{id}' ou 'lesson:{id}'
  TextColumn get cacheKey => text()();
  TextColumn get body => text()();
  IntColumn get savedAtUs => integer()();

  @override
  Set<Column> get primaryKey => {cacheKey};

  @override
  String get tableName => 'course_cache';
}

/// Progresso das aulas feito neste telemóvel. Uma linha por aula: só interessa o estado mais recente.
@DataClassName('LocalLessonProgress')
class LessonProgressTable extends Table {
  TextColumn get lessonId => text()();

  // A null: não foi alterado aqui
  IntColumn get positionMs => integer().nullable()();
  BoolColumn get isCompleted => boolean().nullable()();
  TextColumn get notes => text().nullable()();

  /// Ainda por enviar à API.
  BoolColumn get isDirty => boolean().withDefault(const Constant(true))();
  IntColumn get updatedAtUs => integer()();

  @override
  Set<Column> get primaryKey => {lessonId};

  @override
  String get tableName => 'lesson_progress';
}

/// Ficheiros de cursos já descarregados.
@DataClassName('CourseFileData')
class CourseFileTable extends Table {
  /// Caminho na API sem a assinatura, que muda de hora a hora (ex.: "media/{user}/{curso}/u13/…/video.mp4").
  TextColumn get path => text()();
  TextColumn get unitId => text()();
  IntColumn get sizeBytes => integer()();
  IntColumn get downloadedAtUs => integer()();

  @override
  Set<Column> get primaryKey => {path};

  @override
  String get tableName => 'course_file';
}

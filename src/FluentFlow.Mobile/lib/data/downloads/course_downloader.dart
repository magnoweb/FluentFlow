import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;

import '../../core/constants/api_constants.dart';
import '../dto/course_dto.dart';
import '../local/daos/course_dao.dart';
import '../repositories/course_repository.dart';

/// Um ficheiro de uma aula na API.
class CourseFile {
  final String lessonId;
  final String url;

  /// 0 se a API não disser (áudios das frases).
  final int sizeBytes;

  const CourseFile({required this.lessonId, required this.url, required this.sizeBytes});

  String get path => pathOf(url);

  /// A assinatura muda de hora a hora; o caminho não.
  static String pathOf(String url) => url.split('?').first;
}

/// O que falta descarregar de uma unidade.
class UnitPlan {
  final String unitId;
  final List<CourseFile> missing;
  final int savedBytes;
  final int totalBytes;

  const UnitPlan({
    required this.unitId,
    required this.missing,
    required this.savedBytes,
    required this.totalBytes,
  });

  int get missingBytes => totalBytes - savedBytes;
}

/// O que há de uma unidade neste telemóvel.
class UnitStorage {
  final int bytes;
  final bool isComplete;

  const UnitStorage({this.bytes = 0, this.isComplete = false});

  bool get isEmpty => bytes == 0;
}

/// Uma linha da página de downloads: um ficheiro, ou todas as frases de uma aula.
class DownloadedItem {
  /// Tipo do ficheiro na API, [phrases] ou [other].
  final String kind;
  final String lessonTitle;
  final List<String> paths;
  final int bytes;

  static const phrases = 'Phrases';

  /// Já não pertence a nenhuma aula (o conteúdo mudou na API).
  static const other = 'Other';

  const DownloadedItem({required this.kind, required this.lessonTitle, required this.paths, required this.bytes});
}

class DownloadedUnit {
  final String courseId;
  final CourseUnitDto unit;
  final List<DownloadedItem> items;

  const DownloadedUnit({required this.courseId, required this.unit, required this.items});

  int get bytes => items.fold(0, (sum, i) => sum + i.bytes);
}

/// Guarda no telemóvel os vídeos, áudios e PDFs das aulas.
class CourseDownloader {
  final CourseRepository _courses;
  final CourseDao _dao;
  final Future<Directory> Function() _root;
  final String _baseUrl;
  final Dio _http;

  CourseDownloader(this._courses, this._dao, this._root, {String baseUrl = ApiConstants.baseUrl})
    : _baseUrl = baseUrl,
      // Cliente próprio: os links já vão assinados, não precisam da sessão
      _http = Dio(
        BaseOptions(connectTimeout: ApiConstants.connectTimeout, receiveTimeout: ApiConstants.receiveTimeout),
      );

  /// O ficheiro guardado para este link, ou null se ainda só está na API.
  Future<File?> find(String url) async {
    final path = CourseFile.pathOf(url);
    if (await _dao.getFile(path) == null) return null;
    final file = await _target(path);
    if (await file.exists()) return file;
    await _dao.removeFile(path); // desapareceu do telemóvel
    return null;
  }

  Future<UnitStorage> storage(CourseUnitDto unit) async {
    final saved = await _saved(unit.id);
    if (saved.isEmpty) return const UnitStorage();

    var complete = true;
    for (final lesson in unit.lessons) {
      final detail = await _courses.getSavedLesson(lesson.id);
      if (detail == null || _filesOf(detail).any((f) => !_isSaved(f, saved))) {
        complete = false;
        break;
      }
    }
    return UnitStorage(bytes: saved.values.fold(0, (sum, size) => sum + size), isComplete: complete);
  }

  /// Lê as aulas da unidade (ficam também guardadas para abrir sem internet) e vê o que falta.
  Future<UnitPlan> plan(CourseUnitDto unit) async {
    final saved = await _saved(unit.id);
    final seen = <String>{};
    final missing = <CourseFile>[];
    var savedBytes = 0;
    var totalBytes = 0;
    for (final lesson in unit.lessons) {
      for (final file in _filesOf(await _courses.getLesson(lesson.id))) {
        if (!seen.add(file.path)) continue;
        totalBytes += file.sizeBytes;
        if (_isSaved(file, saved)) {
          savedBytes += file.sizeBytes;
        } else {
          missing.add(file);
        }
      }
    }
    return UnitPlan(unitId: unit.id, missing: missing, savedBytes: savedBytes, totalBytes: totalBytes);
  }

  /// Descarrega o que falta. O que ficar pronto não se perde, mesmo que falhe ou seja cancelado.
  Future<void> download(UnitPlan plan, {required void Function(int received) onProgress, CancelToken? cancel}) async {
    var received = plan.savedBytes;
    DioException? notFound;
    for (final file in plan.missing) {
      void progress(int bytes) => onProgress(received + (bytes > file.sizeBytes ? file.sizeBytes : bytes));
      try {
        await _fetch(plan.unitId, file, file.url, progress, cancel);
      } on DioException catch (e) {
        switch (e.response?.statusCode) {
          case 403: // o link expirou a meio de um download longo
            await _fetch(plan.unitId, file, await _renew(file), progress, cancel);
          case 404: // falta no servidor: não impede os outros
            notFound = e;
          default:
            rethrow;
        }
      }
      received += file.sizeBytes;
      onProgress(received);
    }
    if (notFound != null) throw notFound;
  }

  /// Unidades com ficheiros neste telemóvel, e também as de [include] (downloads em curso).
  Future<List<DownloadedUnit>> downloaded({Set<String> include = const {}}) async {
    final saved = <String, Map<String, int>>{};
    for (final row in await _dao.getAllFiles()) {
      (saved[row.unitId] ??= {})[row.path] = row.sizeBytes;
    }

    final result = <DownloadedUnit>[];
    for (final map in await _courses.getSavedMaps()) {
      for (final unit in map.units) {
        final files = saved.remove(unit.id);
        if (files == null && !include.contains(unit.id)) continue;
        result.add(DownloadedUnit(courseId: map.id, unit: unit, items: await _itemsOf(unit, files ?? {})));
      }
    }
    // Unidades eliminadas na API: continuam a ocupar espaço, por isso têm de aparecer
    for (final MapEntry(key: unitId, value: files) in saved.entries) {
      final unit = CourseUnitDto(id: unitId, wave: 0, number: 0, title: '', bestQuizScore: null, lessons: const []);
      result.add(DownloadedUnit(courseId: '', unit: unit, items: await _itemsOf(unit, files)));
    }
    return result;
  }

  Future<List<DownloadedItem>> _itemsOf(CourseUnitDto unit, Map<String, int> files) async {
    final left = {...files};
    final items = <DownloadedItem>[];
    void add(String kind, String title, Iterable<String> paths) {
      final found = {
        for (final path in paths)
          if (left.remove(path) case final size?) path: size,
      };
      if (found.isEmpty) return;
      final bytes = found.values.fold(0, (sum, size) => sum + size);
      items.add(DownloadedItem(kind: kind, lessonTitle: title, paths: found.keys.toList(), bytes: bytes));
    }

    for (final summary in unit.lessons) {
      final lesson = await _courses.getSavedLesson(summary.id);
      if (lesson == null) continue;
      for (final asset in lesson.assets) {
        add(asset.kind, lesson.title, [CourseFile.pathOf(asset.url)]);
      }
      add(DownloadedItem.phrases, lesson.title, [
        for (final phrase in lesson.phrases)
          if (phrase.audioUrl case final url?) CourseFile.pathOf(url),
      ]);
    }
    add(DownloadedItem.other, '', left.keys.toList());
    return items;
  }

  /// Espaço ocupado por downloads que ficaram a meio.
  Future<int> unfinishedBytes() async {
    var bytes = 0;
    for (final file in await _unfinished()) {
      bytes += await file.length();
    }
    return bytes;
  }

  Future<void> removeUnfinished() async {
    for (final file in await _unfinished()) {
      await _delete(file);
    }
  }

  Future<List<File>> _unfinished() async {
    final root = await _root();
    if (!await root.exists()) return const [];
    return [
      await for (final entry in root.list(recursive: true))
        if (entry is File && entry.path.endsWith('.part')) entry,
    ];
  }

  Future<void> removeFiles(Iterable<String> paths) async {
    for (final path in paths) {
      await _delete(await _target(path));
      await _dao.removeFile(path);
    }
  }

  Future<void> remove(CourseUnitDto unit) async {
    await removeFiles((await _saved(unit.id)).keys);
    // Downloads que ficaram a meio
    for (final lesson in unit.lessons) {
      final detail = await _courses.getSavedLesson(lesson.id);
      if (detail == null) continue;
      for (final file in _filesOf(detail)) {
        await _delete(_part(await _target(file.path), file));
      }
    }
  }

  // ── Interno ────────────────────────────────────────────────────────────────
  Future<void> _fetch(
    String unitId,
    CourseFile file,
    String url,
    void Function(int received) onProgress,
    CancelToken? cancel,
  ) async {
    final target = await _target(file.path);
    final part = _part(target, file);
    await part.parent.create(recursive: true);

    // Só se retoma quando se sabe o tamanho: é o que garante que é o mesmo ficheiro
    var received = file.sizeBytes > 0 && await part.exists() ? await part.length() : 0;
    if (received >= file.sizeBytes) received = 0;

    final response = await _http.get<ResponseBody>(
      '$_baseUrl/$url',
      cancelToken: cancel,
      options: Options(
        responseType: ResponseType.stream,
        headers: received > 0 ? {'range': 'bytes=$received-'} : null,
      ),
    );
    if (response.statusCode != 206) received = 0;

    final output = await part.open(mode: received > 0 ? FileMode.append : FileMode.write);
    try {
      await for (final chunk in response.data!.stream) {
        await output.writeFrom(chunk);
        received += chunk.length;
        onProgress(received);
      }
    } finally {
      await output.close();
    }

    if (cancel?.isCancelled ?? false) throw cancel!.cancelError!;
    if (file.sizeBytes > 0 && received != file.sizeBytes) {
      if (received > file.sizeBytes) await _delete(part);
      throw FileSystemException('Tamanho inesperado: $received em vez de ${file.sizeBytes}', file.path);
    }

    await part.rename(target.path);
    await _dao.putFile(file.path, unitId, received);
  }

  Future<String> _renew(CourseFile file) async {
    final lesson = await _courses.getLesson(file.lessonId);
    return _filesOf(lesson).where((f) => f.path == file.path).firstOrNull?.url ?? file.url;
  }

  static List<CourseFile> _filesOf(LessonDetailDto lesson) => [
    for (final asset in lesson.assets)
      if (asset.url.isNotEmpty) CourseFile(lessonId: lesson.id, url: asset.url, sizeBytes: asset.sizeBytes),
    for (final phrase in lesson.phrases)
      if (phrase.audioUrl case final url?) CourseFile(lessonId: lesson.id, url: url, sizeBytes: 0),
  ];

  Future<Map<String, int>> _saved(String unitId) async => {
    for (final row in await _dao.getUnitFiles(unitId)) row.path: row.sizeBytes,
  };

  /// Com outro tamanho, o ficheiro foi substituído na API.
  static bool _isSaved(CourseFile file, Map<String, int> saved) {
    final size = saved[file.path];
    return size != null && (file.sizeBytes == 0 || size == file.sizeBytes);
  }

  Future<File> _target(String path) async {
    final parts = [
      for (final part in path.split('/'))
        if (part.isNotEmpty && part != '.' && part != '..') part.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_'),
    ];
    return File(p.joinAll([(await _root()).path, ...parts]));
  }

  /// O tamanho no nome evita juntar pedaços de duas versões do mesmo ficheiro.
  static File _part(File target, CourseFile file) => File('${target.path}.${file.sizeBytes}.part');

  static Future<void> _delete(File file) async {
    if (await file.exists()) await file.delete();
  }
}

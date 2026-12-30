import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fluentflow/data/downloads/course_downloader.dart';
import 'package:fluentflow/data/dto/course_dto.dart';
import 'package:fluentflow/data/local/database.dart';
import 'package:fluentflow/data/remote/api_client.dart';
import 'package:fluentflow/data/repositories/course_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_database.dart';

const _video = 'media/u/c/video.mp4';
const _phrase = 'media/u/c/frase%201.mp3';

/// Dá links assinados com [sig]; o servidor só aceita a assinatura actual.
class _FakeApi implements ApiClient {
  String sig = 'a';
  int videoSize = 5000;

  @override
  Future<Map<String, dynamic>> getCourseMap(String id) async => {
    'id': id,
    'title': 'Curso',
    'units': [
      {
        'id': 'u1',
        'number': 1,
        'title': 'Unidade',
        'lessons': [
          {'id': 'l1', 'title': 'Aula'},
        ],
      },
    ],
  };

  @override
  Future<Map<String, dynamic>> getLesson(String id) async => {
    'id': id,
    'courseId': 'c1',
    'title': 'Aula',
    'assets': [
      {'kind': 'Video', 'url': '$_video?sig=$sig', 'sizeBytes': videoSize, 'durationMs': 1000},
    ],
    'phrases': [
      {'id': 'p1', 'text': 'A phrase', 'audioUrl': '$_phrase?sig=$sig'},
    ],
    'progress': {'positionMs': 0, 'isCompleted': false},
  };

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late AppDatabase db;
  late _FakeApi api;
  late Directory dir;
  late HttpServer server;
  late CourseDownloader downloader;
  late String validSig;
  late Uint8List video;
  late List<(String, String?)> requests; // caminho e Range

  final unit = CourseUnitDto.fromJson({
    'id': 'u1',
    'number': 1,
    'title': 'Unidade',
    'lessons': [
      {'id': 'l1', 'title': 'Aula'},
    ],
  });

  Uint8List bytes(int length, [int seed = 0]) => Uint8List.fromList([for (var i = 0; i < length; i++) (i + seed) % 251]);

  Future<void> answer(HttpRequest request) async {
    final range = request.headers.value('range');
    requests.add((request.uri.path, range));
    final response = request.response;
    if (request.uri.queryParameters['sig'] != validSig) {
      response.statusCode = 403;
    } else if (request.uri.path.endsWith('video.mp4')) {
      final start = range == null ? 0 : int.parse(range.substring('bytes='.length, range.length - 1));
      if (range != null) response.statusCode = 206;
      response.add(video.sublist(start));
    } else {
      response.add(bytes(300));
    }
    await response.close();
  }

  setUp(() async {
    db = openTestDatabase();
    api = _FakeApi();
    validSig = 'a';
    video = bytes(5000);
    requests = [];
    dir = await Directory.systemTemp.createTemp('ff_downloads');
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen(answer);
    downloader = CourseDownloader(
      CourseRepository(api, db.courseDao),
      db.courseDao,
      () async => dir,
      baseUrl: 'http://127.0.0.1:${server.port}',
    );
  });

  tearDown(() async {
    await server.close(force: true);
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<void> downloadAll() async => downloader.download(await downloader.plan(unit), onProgress: (_) {});

  test('descarrega a unidade e encontra os ficheiros, mesmo com outra assinatura no link', () async {
    final plan = await downloader.plan(unit);
    expect(plan.missingBytes, 5000);

    final progress = <int>[];
    await downloader.download(plan, onProgress: progress.add);

    expect(progress.last, 5000);
    expect(await (await downloader.find('$_video?sig=outra'))!.readAsBytes(), video);
    expect(await (await downloader.find('$_phrase?sig=outra'))!.length(), 300);
    expect((await downloader.storage(unit)).isComplete, isTrue);
    expect((await downloader.plan(unit)).missing, isEmpty);
  });

  test('um download interrompido continua de onde ficou', () async {
    final part = File('${dir.path}/media/u/c/video.mp4.5000.part');
    await part.create(recursive: true);
    await part.writeAsBytes(video.sublist(0, 2000));

    await downloadAll();

    expect(requests.first, ('/$_video', 'bytes=2000-'));
    expect(await (await downloader.find(_video))!.readAsBytes(), video);
    expect(await part.exists(), isFalse);
  });

  test('se o link expirar a meio, pede outro', () async {
    final plan = await downloader.plan(unit);
    validSig = api.sig = 'b';

    await downloader.download(plan, onProgress: (_) {});

    expect((await downloader.storage(unit)).isComplete, isTrue);
  });

  test('um ficheiro substituído na API volta a ser descarregado', () async {
    await downloadAll();
    api.videoSize = 6000;
    video = bytes(6000, 7);

    final plan = await downloader.plan(unit);
    expect(plan.missing.map((f) => f.path), [_video]);
    expect((await downloader.storage(unit)).isComplete, isFalse);

    await downloader.download(plan, onProgress: (_) {});
    expect(await (await downloader.find(_video))!.readAsBytes(), video);
  });

  test('cancelar pára o download e não deixa a unidade como completa', () async {
    final cancel = CancelToken();
    final plan = await downloader.plan(unit);
    cancel.cancel();

    await expectLater(downloader.download(plan, onProgress: (_) {}, cancel: cancel), throwsA(isA<DioException>()));
    expect((await downloader.storage(unit)).isEmpty, isTrue);
  });

  test('apagar liberta o espaço todo', () async {
    await downloadAll();
    await downloader.remove(unit);

    expect(await downloader.find(_video), isNull);
    expect((await downloader.storage(unit)).isEmpty, isTrue);
    expect(dir.listSync(recursive: true).whereType<File>(), isEmpty);
  });

  group('página de downloads', () {
    setUp(() => CourseRepository(api, db.courseDao).getMap('c1')); // fica guardado, como ao abrir o curso

    test('lista o que há por unidade, com as frases de cada aula numa só linha', () async {
      expect(await downloader.downloaded(), isEmpty);
      await downloadAll();

      final result = (await downloader.downloaded()).single;

      expect((result.courseId, result.unit.title, result.bytes), ('c1', 'Unidade', 5300));
      expect([for (final i in result.items) (i.kind, i.lessonTitle, i.bytes)], [
        ('Video', 'Aula', 5000),
        (DownloadedItem.phrases, 'Aula', 300),
      ]);
    });

    test('apagar um ficheiro mantém os outros e a unidade passa a incompleta', () async {
      await downloadAll();
      await downloader.removeFiles([_video]);

      expect((await downloader.downloaded()).single.items.single.kind, DownloadedItem.phrases);
      expect((await downloader.storage(unit)).isComplete, isFalse);
      expect((await downloader.plan(unit)).missing.map((f) => f.path), [_video]);
    });

    test('ficheiros que já não pertencem a nenhuma aula ou unidade continuam a aparecer', () async {
      await db.courseDao.putFile('media/u/c/antigo.mp4', 'u1', 10);
      await db.courseDao.putFile('media/u/c/outro.mp4', 'eliminada', 20);

      final result = await downloader.downloaded();

      expect([for (final u in result) (u.unit.id, u.items.single.kind, u.bytes)], [
        ('u1', DownloadedItem.other, 10),
        ('eliminada', DownloadedItem.other, 20),
      ]);
    });

    test('os downloads a meio contam-se e apagam-se à parte', () async {
      await downloadAll();
      await File('${dir.path}/media/u/c/outro.mp4.900.part').writeAsBytes(bytes(400));
      expect(await downloader.unfinishedBytes(), 400);

      await downloader.removeUnfinished();

      expect(await downloader.unfinishedBytes(), 0);
      expect((await downloader.storage(unit)).isComplete, isTrue);
    });
  });
}

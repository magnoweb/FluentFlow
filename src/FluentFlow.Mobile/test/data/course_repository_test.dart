import 'package:dio/dio.dart';
import 'package:fluentflow/core/errors/app_exception.dart';
import 'package:fluentflow/data/local/database.dart';
import 'package:fluentflow/data/remote/api_client.dart';
import 'package:fluentflow/data/repositories/course_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_database.dart';

/// API de mentira: guarda o que recebe e pode ficar "sem rede".
class _FakeApi implements ApiClient {
  int? failWith; // null: funciona; 0: sem rede; outro: código HTTP
  bool missing = false;
  final List<(String, int?, bool?, String?)> sent = [];
  Future<void> Function()? duringSend;

  void _check() {
    if (missing) throw const NotFoundException();
    final status = failWith;
    if (status == null) return;
    final request = RequestOptions(path: '/');
    throw DioException(
      requestOptions: request,
      type: status == 0 ? DioExceptionType.connectionError : DioExceptionType.badResponse,
      response: status == 0 ? null : Response(requestOptions: request, statusCode: status),
    );
  }

  Map<String, dynamic> _lesson(String id) => {
    'id': id, 'type': 'Grammar', 'title': 'Aula $id', 'day': 1, 'durationMs': 60000,
    'phraseCount': 0, 'phrasesToReview': 0, 'positionMs': 0, 'isCompleted': false,
  };

  @override
  Future<List<dynamic>> getCourses() async {
    _check();
    return [
      {'id': 'c1', 'title': 'Curso de teste', 'totalUnits': 1, 'totalLessons': 3, 'completedLessons': 0},
    ];
  }

  @override
  Future<Map<String, dynamic>> getCourseMap(String id) async {
    _check();
    return {
      'id': id, 'title': 'Curso de teste', 'continueLessonId': 'l1',
      'units': [
        {'id': 'u1', 'wave': 1, 'number': 1, 'title': 'Na loja', 'lessons': [_lesson('l1'), _lesson('l2'), _lesson('l3')]},
      ],
    };
  }

  @override
  Future<Map<String, dynamic>> getLesson(String id) async {
    _check();
    return {..._lesson(id), 'courseId': 'c1', 'progress': {'positionMs': 0, 'isCompleted': false, 'notes': 'da web'}};
  }

  @override
  Future<void> updateLessonProgress(String id, {int? positionMs, bool? isCompleted, String? notes}) async {
    _check();
    await duringSend?.call();
    sent.add((id, positionMs, isCompleted, notes));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late AppDatabase db;
  late _FakeApi api;
  late CourseRepository repo;

  setUp(() {
    db = openTestDatabase();
    api = _FakeApi();
    repo = CourseRepository(api, db.courseDao);
  });
  tearDown(() => db.close());

  test('sem rede abre o que já foi visto; o resto dá erro de ligação', () async {
    await repo.getCourses();
    await repo.getMap('c1');
    await repo.getLesson('l1');
    api.failWith = 0;

    expect((await repo.getCourses()).single.title, 'Curso de teste');
    expect((await repo.getMap('c1')).totalLessons, 3);
    expect((await repo.getLesson('l1')).progress.notes, 'da web');
    await expectLater(repo.getLesson('l2'), throwsA(isA<NetworkException>()));
  });

  test('um curso eliminado não fica preso na cache', () async {
    await repo.getMap('c1');
    api.missing = true;
    await expectLater(repo.getMap('c1'), throwsA(isA<NotFoundException>()));

    api
      ..missing = false
      ..failWith = 0;
    await expectLater(repo.getMap('c1'), throwsA(isA<NetworkException>()));
  });

  test('sessão expirada não se confunde com falta de rede', () async {
    await repo.getMap('c1');
    api.failWith = 401;
    await expectLater(repo.getMap('c1'), throwsA(isA<DioException>()));
  });

  test('progresso sem rede aparece logo e é enviado depois, junto e uma só vez', () async {
    await repo.getMap('c1');
    api.failWith = 0;

    await repo.saveProgress('l1', positionMs: 5000);
    await repo.saveProgress('l1', positionMs: 60000, isCompleted: true);
    await repo.saveProgress('l1', notes: 'rever');

    final map = await repo.getMap('c1');
    expect(map.completedLessons, 1);
    expect(map.continueLessonId, 'l2');

    api.failWith = null;
    await repo.pushPending();
    await repo.pushPending();
    expect(api.sent, [('l1', 60000, true, 'rever')]);
  });

  test('depois de enviado, a cache antiga continua a mostrar o progresso', () async {
    await repo.getMap('c1');
    await repo.saveProgress('l1', isCompleted: true);
    api.failWith = 0;

    expect((await repo.getMap('c1')).completedLessons, 1);
  });

  test('o que já foi enviado não volta a seguir com a alteração seguinte', () async {
    await repo.saveProgress('l1', isCompleted: true);
    await repo.saveProgress('l1', positionMs: 2000);

    expect(api.sent, [('l1', null, true, null), ('l1', 2000, null, null)]);
  });

  test('reabrir sem rede uma aula já concluída não a dá como por concluir', () async {
    await repo.getMap('c1');
    await repo.getLesson('l1');
    await repo.saveProgress('l1', isCompleted: true, notes: 'minhas');
    api.failWith = 0;
    await repo.saveProgress('l1', positionMs: 2000);

    expect((await repo.getMap('c1')).completedLessons, 1);
    final progress = (await repo.getLesson('l1')).progress;
    expect((progress.positionMs, progress.isCompleted, progress.notes), (2000, true, 'minhas'));
  });

  test('dados mais recentes da API ganham ao progresso já enviado', () async {
    await repo.saveProgress('l1', isCompleted: true);

    // A API responde que está por concluir: foi desmarcada na Web
    expect((await repo.getMap('c1')).completedLessons, 0);
  });

  test('o que muda enquanto o pedido vai a caminho não se perde', () async {
    api.duringSend = () async {
      api.duringSend = null;
      await db.courseDao.saveProgress('l1', positionMs: 9000);
    };
    await repo.saveProgress('l1', positionMs: 5000);

    expect((await db.courseDao.getPendingProgress()).single.positionMs, 9000);
  });

  test('o que a API recusa não fica a repetir; uma falha do servidor fica', () async {
    api.failWith = 500;
    await repo.saveProgress('l1', positionMs: 1);
    expect(await db.courseDao.getPendingProgress(), hasLength(1));

    api.failWith = 400;
    await repo.pushPending();
    expect(await db.courseDao.getPendingProgress(), isEmpty);
  });

  test('continua na aula aberta por último', () async {
    await repo.getMap('c1');
    api.failWith = 0;
    await repo.saveProgress('l3', positionMs: 1000);

    expect((await repo.getMap('c1')).continueLessonId, 'l3');
  });
}

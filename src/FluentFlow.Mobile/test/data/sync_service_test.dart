import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:fluentflow/data/local/database.dart';
import 'package:fluentflow/data/remote/api_client.dart';
import 'package:fluentflow/data/repositories/course_repository.dart';
import 'package:fluentflow/domain/sync/sync_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_database.dart';

/// API de mentira com as regras das sessões: só aceita revisões em sessões abertas.
class _FakeApi implements ApiClient {
  bool offline = false;
  int? failAfter; // fica sem rede depois de N pedidos
  final Set<String> open = {};
  final Set<String> deletedCards = {};
  final Set<String> deletedDecks = {};
  final List<String> log = [];

  void _request() {
    if (failAfter case final left?) {
      offline = left == 0;
      failAfter = left > 0 ? left - 1 : 0;
    }
    if (offline) throw _error(null);
  }

  DioException _error(int? status) {
    final request = RequestOptions(path: '/');
    return DioException(
      requestOptions: request,
      type: status == null ? DioExceptionType.connectionError : DioExceptionType.badResponse,
      response: status == null ? null : Response(requestOptions: request, statusCode: status),
    );
  }

  @override
  Future<Map<String, dynamic>> startSession(String deckId, String mode) async {
    _request();
    if (deletedDecks.contains(deckId)) throw _error(400);
    final id = 's${log.where((l) => l.startsWith('start')).length + 1}';
    open.add(id);
    log.add('start $deckId $mode');
    return {'sessionId': id};
  }

  @override
  Future<void> submitReview({
    required String sessionId,
    required String cardId,
    required int score,
    double? similarityScore,
    String? transcribedText,
  }) async {
    _request();
    if (!open.contains(sessionId) || deletedCards.contains(cardId)) throw _error(400);
    log.add('review $sessionId $cardId $score');
  }

  @override
  Future<Map<String, dynamic>> endSession(String sessionId) async {
    _request();
    open.remove(sessionId);
    log.add('end $sessionId');
    return {};
  }

  @override
  Future<Map<String, dynamic>> getCards(String deckId, {int page = 1, int pageSize = 100}) async {
    _request();
    return {
      'items': [
        for (final id in ['c1', 'c2'])
          {'id': id, 'deckId': deckId, 'front': 'Front $id', 'back': 'Back $id', 'listeningRepetitions': 0},
      ],
    };
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late AppDatabase db;
  late _FakeApi api;
  late SyncService sync;

  setUp(() {
    db = openTestDatabase();
    api = _FakeApi();
    sync = SyncService(db, api, CourseRepository(api, db.courseDao));
  });
  tearDown(() => db.close());

  Future<void> review(String session, String card, {String? deckId = 'd1', String? mode = 'Listening', String? said}) =>
      db.into(db.pendingSyncTable).insert(
        PendingSyncTableCompanion.insert(
          operation: 'submitReview',
          payload: jsonEncode({
            'sessionId': session,
            'cardId': card,
            'score': 4,
            'transcribedText': said,
            if (deckId != null) 'deckId': deckId,
            if (mode != null) 'mode': mode,
          }),
          createdAt: DateTime.utc(2026),
        ),
      );

  Future<int> pending() async => (await db.select(db.pendingSyncTable).get()).length;

  test('uma sessão começada sem internet é criada, enviada e fechada', () async {
    await review('offline_1', 'c1');
    await review('offline_1', 'c2');

    await sync.syncPendingOperations();

    expect(api.log, ['start d1 Listening', 'review s1 c1 4', 'review s1 c2 4', 'end s1']);
    expect(await pending(), 0);
  });

  test('sem rede não se perde nada, por mais vezes que se tente', () async {
    await review('offline_1', 'c1');
    api.offline = true;
    for (var i = 0; i < 10; i++) {
      await sync.syncPendingOperations();
    }
    expect(await pending(), 1);
  });

  test('se a rede cair a meio, continua na mesma sessão e não repete', () async {
    await review('offline_1', 'c1');
    await review('offline_1', 'c2');
    api.failAfter = 2; // cria a sessão e envia uma

    await sync.syncPendingOperations();
    expect(api.log, ['start d1 Listening', 'review s1 c1 4']);

    api
      ..failAfter = null
      ..offline = false;
    await sync.syncPendingOperations();
    expect(api.log.skip(2), ['review s1 c2 4', 'end s1']);
    expect(await pending(), 0);
  });

  test('rede perdida numa sessão normal: envia nessa sessão e só depois a fecha', () async {
    api.open.add('real');
    await review('real', 'c1');
    await sync.syncPendingOperations();
    expect(api.log, ['review real c1 4']); // ainda a estudar: fica aberta

    await review('real', 'c2');
    await sync.queueEndSession('real');
    await sync.syncPendingOperations();
    expect(api.log.skip(1), ['review real c2 4', 'end real']);
  });

  test('se a sessão já fechou, as revisões seguem noutra', () async {
    await review('fechada', 'c1', mode: 'Speaking');

    await sync.syncPendingOperations();

    expect(api.log, ['start d1 Speaking', 'review s1 c1 4', 'end s1']);
  });

  test('um card ou um deck eliminado não prende o resto', () async {
    api.deletedCards.add('c1');
    api.deletedDecks.add('d9');
    await review('offline_1', 'c1');
    await review('offline_1', 'c2');
    await review('offline_2', 'c3', deckId: 'd9');
    await review('offline_3', 'c4', deckId: 'd2');

    await sync.syncPendingOperations();

    expect(api.log, ['start d1 Listening', 'review s1 c2 4', 'end s1', 'start d2 Listening', 'review s2 c4 4', 'end s2']);
    expect(await pending(), 0);
  });

  test('revisões guardadas pela versão anterior da app também são enviadas', () async {
    await db.cardDao.upsertAll([
      CardTableCompanion.insert(id: 'c1', deckId: 'd7', front: 'F', back: 'B', updatedAt: DateTime.utc(2026)),
    ]);
    await review('offline_1', 'c1', deckId: null, mode: null, said: 'hello');

    await sync.syncPendingOperations();

    expect(api.log.first, 'start d7 Speaking');
  });

  test('chamadas ao mesmo tempo enviam uma só vez', () async {
    await review('offline_1', 'c1');
    await Future.wait([sync.syncPendingOperations(), sync.syncPendingOperations()]);
    expect(api.log.where((l) => l.startsWith('review')), hasLength(1));
  });

  test('os dados da API não apagam o progresso de um card ainda por enviar', () async {
    await db.cardDao.upsertAll([
      CardTableCompanion.insert(
        id: 'c1', deckId: 'd1', front: 'F', back: 'B', updatedAt: DateTime.utc(2026),
        listeningRepetitions: const Value(3),
      ),
    ]);
    await review('offline_1', 'c1');
    api.failAfter = 0;
    await sync.pullCardsForDeck('d1');

    // Agora só os cards chegam: o envio falhou, mas a lista veio
    await db.cardDao.upsertAll([
      CardTableCompanion.insert(id: 'c1', deckId: 'd1', front: 'F', back: 'B', updatedAt: DateTime.utc(2026), listeningRepetitions: const Value(0)),
      CardTableCompanion.insert(id: 'c2', deckId: 'd1', front: 'F', back: 'B', updatedAt: DateTime.utc(2026)),
    ]);

    final cards = await db.cardDao.getByDeck('d1');
    expect({for (final c in cards) c.id: c.listeningRepetitions}, {'c1': 3, 'c2': 0});
  });
}

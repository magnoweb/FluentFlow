import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/local/database.dart';
import '../../data/remote/api_client.dart';
import '../../core/errors/app_exception.dart';
import '../../core/services/audio_prefs.dart';
import '../../data/repositories/course_repository.dart';
import '../../features/auth/auth_provider.dart' hide databaseProvider;

class SyncService {
  final AppDatabase _db;
  final ApiClient   _api;
  final CourseRepository _courses;

  SyncService(this._db, this._api, this._courses);

  Future<void>? _running;

  /// Envia o que foi feito sem internet: progresso das aulas e revisões dos cards.
  /// Sem rede não perde nada: fica para a próxima. Chamadas simultâneas partilham o mesmo envio.
  Future<void> syncPendingOperations() =>
      _running ??= _sendPending().whenComplete(() => _running = null);

  Future<void> _sendPending() async {
    await _courses.pushPending();

    final rows = await (_db.select(_db.pendingSyncTable)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    final sessions = <String, List<_PendingItem>>{};
    for (final row in rows) {
      final item = _PendingItem(row.id, row.operation, jsonDecode(row.payload) as Map<String, dynamic>);
      (sessions[item.sessionId] ??= []).add(item);
    }

    for (final MapEntry(key: sessionId, value: items) in sessions.entries) {
      if (!await _sendSession(sessionId, items)) return; // sem rede
    }
  }

  /// false se ficou a meio por falta de rede.
  Future<bool> _sendSession(String sessionId, List<_PendingItem> items) async {
    var session = sessionId;
    var reviews = [for (final i in items) if (i.isReview) i];
    var ends = [for (final i in items) if (!i.isReview) i];

    // Sessão começada sem internet: só existe neste telemóvel
    var needsSession = isLocalSession(session) && reviews.isNotEmpty;

    while (reviews.isNotEmpty) {
      if (needsSession) {
        final moved = await _moveToNewSession(reviews, ends);
        if (moved == null) return false;
        if (moved.isEmpty) return true; // o deck já não existe
        reviews = [for (final i in moved) if (i.isReview) i];
        ends = [for (final i in moved) if (!i.isReview) i];
        session = reviews.first.sessionId;
        needsSession = false;
      }

      final review = reviews.first;
      final outcome = await _try(
        () => _api.submitReview(
          sessionId: session,
          cardId: review.payload['cardId'] as String,
          score: review.payload['score'] as int,
          similarityScore: (review.payload['similarityScore'] as num?)?.toDouble(),
          transcribedText: review.payload['transcribedText'] as String?,
        ),
      );
      if (outcome == _Outcome.offline) return false;
      if (outcome == _Outcome.refused && !review.isMoved) {
        needsSession = true; // a sessão entretanto fechou: repetir noutra
        continue;
      }
      // Enviada; ou recusada também numa sessão acabada de criar, porque o card foi eliminado
      await _remove(review.id);
      reviews.removeAt(0);
    }

    for (final end in ends) {
      if (!isLocalSession(session) &&
          await _try(() => _api.endSession(session)) == _Outcome.offline) {
        return false;
      }
      await _remove(end.id);
    }
    return true;
  }

  /// Cria uma sessão na API e passa para lá o que falta enviar. Grava logo a troca: se a rede cair
  /// a seguir, retoma na mesma sessão. Null sem rede; lista vazia se o deck foi eliminado.
  Future<List<_PendingItem>?> _moveToNewSession(List<_PendingItem> reviews, List<_PendingItem> ends) async {
    final first = reviews.first.payload;
    // Revisões guardadas por versões anteriores da app não traziam o deck nem o modo
    final deckId = first['deckId'] as String? ?? await _deckOf(first['cardId'] as String);
    final mode = first['mode'] as String? ?? (first['transcribedText'] == null ? 'Listening' : 'Speaking');

    String? newId;
    final outcome = deckId == null
        ? _Outcome.refused
        : await _try(() async => newId = (await _api.startSession(deckId, mode))['sessionId'] as String);
    if (outcome == _Outcome.offline) return null;

    return _db.transaction(() async {
      for (final end in ends) {
        await _remove(end.id);
      }
      final id = newId;
      if (id == null) {
        for (final review in reviews) {
          await _remove(review.id);
        }
        return <_PendingItem>[];
      }

      final moved = <_PendingItem>[];
      for (final review in reviews) {
        final payload = {...review.payload, 'sessionId': id, 'moved': true};
        await (_db.update(_db.pendingSyncTable)..where((t) => t.id.equals(review.id)))
            .write(PendingSyncTableCompanion(payload: Value(jsonEncode(payload))));
        moved.add(_PendingItem(review.id, review.operation, payload));
      }
      moved.add(await _addEnd(id));
      return moved;
    });
  }

  /// Fecha a sessão na API assim que houver rede, depois de enviar as revisões dela.
  Future<void> queueEndSession(String sessionId) => _addEnd(sessionId);

  Future<_PendingItem> _addEnd(String sessionId) async {
    final payload = {'sessionId': sessionId};
    final id = await _db.into(_db.pendingSyncTable).insert(
      PendingSyncTableCompanion.insert(
        operation: 'endSession',
        payload: jsonEncode(payload),
        createdAt: DateTime.now().toUtc(),
      ),
    );
    return _PendingItem(id, 'endSession', payload);
  }

  Future<String?> _deckOf(String cardId) async =>
      (await (_db.select(_db.cardTable)..where((c) => c.id.equals(cardId))).getSingleOrNull())?.deckId;

  Future<void> _remove(int id) =>
      (_db.delete(_db.pendingSyncTable)..where((t) => t.id.equals(id))).go();

  Future<_Outcome> _try(Future<void> Function() call) async {
    try {
      await call();
      return _Outcome.done;
    } on NotFoundException {
      return _Outcome.refused;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      // 401, 408 e 429 passam com o tempo ou com novo login: não são uma recusa do conteúdo
      final refused = status != null && status >= 400 && status < 500 && !const {401, 408, 429}.contains(status);
      return refused ? _Outcome.refused : _Outcome.offline;
    }
  }

  /// Sessão começada sem internet (ver StudyRepository.startSession).
  static bool isLocalSession(String sessionId) => sessionId.startsWith('offline_');

  // Sincronizar decks e cards do servidor para local
  Future<void> pullDecksAndCards() async {
    try {
      final result = await _api.getDecks(pageSize: 200);
      final items  = (result['items'] as List<dynamic>);

      for (final d in items) {
        await upsertDeckFromJson(d);
      }
    } catch (_) {
      // Silencioso — dados locais continuam disponíveis
    }
  }

  Future<void> pullCardsForDeck(String deckId) async {
    try {
      await syncPendingOperations(); // primeiro enviar: a resposta já traz o efeito das revisões

      // O deck de um curso passa facilmente das 500 frases: ler todas as páginas
      const pageSize = 500;
      final ids = <String>{};
      for (var page = 1; ; page++) {
        final data = await _api.getCards(deckId, page: page, pageSize: pageSize);
        final cards = (data['items'] as List? ?? []).map((c) => cardFromJson(c)).toList();

        await _db.cardDao.upsertAll(cards);
        ids.addAll(cards.map((c) => c.id.value));
        if (cards.length < pageSize) break;
      }
      await _db.cardDao.deactivateMissing(deckId, ids);
    } catch (e) {
      // Log ou ignore
    }
  }

  Future<void> upsertDeckFromJson(Map<String, dynamic> d) async {
    // Repetições do áudio (Listening): guardadas em SharedPreferences para funcionar offline
    final repeat = d['listeningRepeatCount'] as int?;
    if (repeat != null) {
      await AudioPrefs.setDeckRepeatCount(d['id'] as String, repeat);
    }

    await _db.deckDao.upsertDeck(
      DeckTableCompanion(
        id:              Value(d['id']    as String),
        userId:          Value(d['userId'] as String? ?? ''),
        name:            Value(d['name']  as String),
        description:     Value(d['description'] as String?),
        language:        Value(d['language']     as String),
        nativeLanguage:  Value(d['nativeLanguage'] as String),
        maxNewCardsPerDay: Value(d['maxNewCardsPerDay'] as int? ?? 20),
        maxReviewsPerDay:  Value(d['maxReviewsPerDay']  as int? ?? 100),
        isActive:        const Value(true),
        createdAt:       Value(DateTime.parse(d['createdAt'] as String)),
        updatedAt:       Value(DateTime.now().toUtc()),
        lastSyncAt:      Value(DateTime.now().toUtc()),
      ),
    );
  }

  CardTableCompanion cardFromJson(Map<String, dynamic> c) {
    DateTime? parseDate(dynamic v) => v == null ? null : DateTime.tryParse(v as String);

    return CardTableCompanion(
      id:                   Value(c['id']    as String),
      deckId:               Value(c['deckId'] as String),
      front:                Value(c['front']  as String),
      back:                 Value(c['back']   as String),
      pronunciation:        Value(c['pronunciation'] as String?),
      audioPath:            Value(c['audioPath']     as String?),
      listeningRepetitions: Value(c['listeningRepetitions'] as int? ?? 0),
      listeningEaseFactor:  Value((c['listeningEaseFactor']  as num?)?.toDouble() ?? 2.5),
      listeningInterval:    Value(c['listeningInterval']     as int? ?? 0),
      listeningNextReview:  Value(parseDate(c['listeningNextReview'])),
      speakingRepetitions:  Value(c['speakingRepetitions']  as int? ?? 0),
      speakingEaseFactor:   Value((c['speakingEaseFactor']   as num?)?.toDouble() ?? 2.5),
      speakingInterval:     Value(c['speakingInterval']      as int? ?? 0),
      speakingNextReview:   Value(parseDate(c['speakingNextReview'])),
      isActive:             const Value(true),
      updatedAt:            Value(DateTime.now().toUtc()),
      createdAtUs:          Value(parseDate(c['createdAt'])?.microsecondsSinceEpoch),
    );
  }
}

enum _Outcome { done, refused, offline }

class _PendingItem {
  final int id;
  final String operation;
  final Map<String, dynamic> payload;

  _PendingItem(this.id, this.operation, this.payload);

  String get sessionId => payload['sessionId'] as String;
  bool get isReview => operation == 'submitReview';

  /// Já está numa sessão criada durante o envio.
  bool get isMoved => payload['moved'] == true;
}

// Providers
final courseRepositoryProvider = Provider<CourseRepository>(
  (ref) => CourseRepository(ref.read(apiClientProvider), ref.read(databaseProvider).courseDao),
);

final syncServiceProvider = Provider<SyncService>((ref) {
  final db  = ref.read(databaseProvider);
  final api = ref.read(apiClientProvider);
  return SyncService(db, api, ref.read(courseRepositoryProvider));
});
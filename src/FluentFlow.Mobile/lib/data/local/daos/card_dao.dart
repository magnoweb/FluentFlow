import 'dart:convert';
import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/card_table.dart';

part 'card_dao.g.dart';

@DriftAccessor(tables: [CardTable])
class CardDao extends DatabaseAccessor<AppDatabase> with _$CardDaoMixin {
  CardDao(super.db);

  /// Todos os cards activos de um deck, pela ordem de criação (é por ela que saem os novos, como na API)
  Future<List<CardTableData>> getByDeck(String deckId) =>
      (select(cardTable)
            ..where((c) => c.deckId.equals(deckId) & c.isActive.equals(true))
            ..orderBy([
              (c) => OrderingTerm(expression: c.createdAtUs, nulls: NullsOrder.last),
              (c) => OrderingTerm.asc(c.id),
            ]))
          .get();

  /// Desactiva os cards do deck que a API já não devolve. Só chamar com a lista completa.
  Future<void> deactivateMissing(String deckId, Set<String> remoteIds) async {
    final gone = [
      for (final c in await getByDeck(deckId))
        if (!remoteIds.contains(c.id)) c.id,
    ];
    await batch((b) {
      for (final id in gone) {
        b.update(
          cardTable,
          const CardTableCompanion(isActive: Value(false)),
          where: (c) => c.id.equals(id),
        );
      }
    });
  }

  /// Cards para o plano de hoje
  Future<List<CardTableData>> getDueCards(
    String deckId,
    String mode,
    int maxNew,
    int maxReview,
  ) async {
    final now = DateTime.now().toUtc();
    final today = DateTime.utc(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final all = await getByDeck(deckId);

    final List<CardTableData> overdue;
    final List<CardTableData> due;
    final List<CardTableData> newCards;

    if (mode == 'Listening') {
      // Overdue: nextReview existe e é anterior a hoje
      overdue = all
          .where(
            (c) =>
                c.listeningNextReview != null &&
                c.listeningNextReview!.toUtc().isBefore(today),
          )
          .toList();

      // Due hoje: nextReview >= início do dia e < início de amanhã
      due = all
          .where(
            (c) =>
                c.listeningNextReview != null &&
                !c.listeningNextReview!.toUtc().isBefore(today) &&
                c.listeningNextReview!.toUtc().isBefore(tomorrow),
          )
          .toList();

      // Novos: nunca foram estudados em Listening (nextReview == null)
      // Não confundir com cards novos para Speaking — são independentes
      newCards = all
          .where(
            (c) => c.listeningNextReview == null && c.listeningRepetitions == 0,
          )
          .toList();
    } else {
      overdue = all
          .where(
            (c) =>
                c.speakingNextReview != null &&
                c.speakingNextReview!.toUtc().isBefore(today),
          )
          .toList();

      due = all
          .where(
            (c) =>
                c.speakingNextReview != null &&
                !c.speakingNextReview!.toUtc().isBefore(today) &&
                c.speakingNextReview!.toUtc().isBefore(tomorrow),
          )
          .toList();

      // Novos para Speaking: nunca foram estudados em Speaking
      newCards = all
          .where(
            (c) => c.speakingNextReview == null && c.speakingRepetitions == 0,
          )
          .toList();
    }

    // IMPORTANTE: tal como no backend (StudySchedulerService.GetAvailableCards),
    // o limite diário (maxReview) nunca corta os cards overdue — só os "due hoje".
    // Desconta-se do maxReview o que já foi estudado hoje neste modo, para que o
    // número de cards oferecidos bata certo com o que o Dashboard mostra.
    final studiedToday = await countStudiedToday(deckId, mode);
    final reviewSlots = (maxReview - studiedToday) < 0 ? 0 : maxReview - studiedToday;

    return [...overdue, ...due.take(reviewSlots), ...newCards.take(maxNew)];
  }

  /// Cards estudados hoje (para dashboard local — fallback offline)
  Future<int> countStudiedToday(String deckId, String mode) async {
    final now = DateTime.now().toUtc();
    final today = DateTime.utc(now.year, now.month, now.day);
    final all = await getByDeck(deckId);

    // Card estudado hoje = tem pelo menos 1 repetição no modo pedido
    // E updatedAt é hoje ou depois (início do dia de hoje UTC)
    if (mode == 'Listening') {
      return all
          .where(
            (c) =>
                c.listeningRepetitions > 0 &&
                (c.updatedAt.toUtc().isAfter(today) ||
                    c.updatedAt.toUtc().isAtSameMomentAs(today)),
          )
          .length;
    } else {
      return all
          .where(
            (c) =>
                c.speakingRepetitions > 0 &&
                (c.updatedAt.toUtc().isAfter(today) ||
                    c.updatedAt.toUtc().isAtSameMomentAs(today)),
          )
          .length;
    }
  }

  /// Inserir ou actualizar um card — preservar updatedAt se vier da API
  Future<void> upsertCard(CardTableCompanion card) =>
      into(cardTable).insertOnConflictUpdate(card);

  /// Inserir ou actualizar múltiplos cards da API
  /// A API não diz quando o card foi estudado nem envia o ease factor: se o progresso não mudou,
  /// mantêm-se os locais. Sem isto, cada sincronização contava tudo como "estudado hoje".
  /// Os cards com revisões por enviar ficam como estão: a API ainda não sabe delas e apagava o progresso.
  Future<void> upsertAll(List<CardTableCompanion> cards) async {
    final pending = await _pendingCardIds();
    final decks = {for (final card in cards) card.deckId.value};
    final local = {
      for (final c in await (select(cardTable)..where((c) => c.deckId.isIn(decks))).get()) c.id: c,
    };
    await batch(
      (b) => b.insertAllOnConflictUpdate(cardTable, [
        for (final card in cards)
          if (!pending.contains(card.id.value)) _keepLocalDates(card, local[card.id.value]),
      ]),
    );
  }

  CardTableCompanion _keepLocalDates(CardTableCompanion card, CardTableData? local) {
    // Card novo neste telemóvel: não se sabe quando foi estudado
    if (local == null) return card.copyWith(updatedAt: Value(DateTime.utc(2000)));

    final listening =
        _same(card.listeningRepetitions, local.listeningRepetitions) &&
        _same(card.listeningInterval, local.listeningInterval) &&
        _sameDate(card.listeningNextReview, local.listeningNextReview);
    final speaking =
        _same(card.speakingRepetitions, local.speakingRepetitions) &&
        _same(card.speakingInterval, local.speakingInterval) &&
        _sameDate(card.speakingNextReview, local.speakingNextReview);

    return card.copyWith(
      updatedAt: listening && speaking ? Value(local.updatedAt) : null,
      listeningEaseFactor: listening ? Value(local.listeningEaseFactor) : null,
      speakingEaseFactor: speaking ? Value(local.speakingEaseFactor) : null,
    );
  }

  static bool _same(Value<int> remote, int local) => !remote.present || remote.value == local;

  /// A base guarda as datas em segundos.
  static bool _sameDate(Value<DateTime?> remote, DateTime? local) {
    if (!remote.present) return true;
    final date = remote.value;
    if (date == null || local == null) return date == local;
    return date.millisecondsSinceEpoch ~/ 1000 == local.millisecondsSinceEpoch ~/ 1000;
  }

  Future<Set<Object?>> _pendingCardIds() async {
    final rows = await attachedDatabase.select(attachedDatabase.pendingSyncTable).get();
    return {
      for (final row in rows)
        if (row.operation == 'submitReview') (jsonDecode(row.payload) as Map<String, dynamic>)['cardId'],
    };
  }

  /// Aplicar SM-2 localmente — sempre em UTC
  Future<void> applySM2(String cardId, String mode, int score) async {
    final card = await (select(
      cardTable,
    )..where((c) => c.id.equals(cardId))).getSingleOrNull();

    if (card == null) return;

    final companion = _computeSM2(card, mode, score);
    await (update(
      cardTable,
    )..where((c) => c.id.equals(cardId))).write(companion);
  }

  CardTableCompanion _computeSM2(CardTableData card, String mode, int score) {
    // Sempre UTC — consistente com a API e com getDueCards
    final now = DateTime.now().toUtc();

    int reps;
    double ef;
    int interval;

    if (mode == 'Listening') {
      reps = card.listeningRepetitions;
      ef = card.listeningEaseFactor;
      interval = card.listeningInterval;
    } else {
      reps = card.speakingRepetitions;
      ef = card.speakingEaseFactor;
      interval = card.speakingInterval;
    }

    // SM-2
    if (score < 3) {
      reps = 0;
      interval = 1;
    } else {
      interval = reps == 0
          ? 1
          : reps == 1
          ? 6
          : (interval * ef).round();
      reps++;
    }
    ef = (ef + (0.1 - (5 - score) * (0.08 + (5 - score) * 0.02))).clamp(
      1.3,
      5.0,
    );

    // nextReview = início do dia UTC + interval dias
    // Garante que a comparação em getDueCards funciona correctamente
    final todayUtc = DateTime.utc(now.year, now.month, now.day);
    final nextReview = todayUtc.add(Duration(days: interval));

    if (mode == 'Listening') {
      return CardTableCompanion(
        listeningRepetitions: Value(reps),
        listeningEaseFactor: Value(ef),
        listeningInterval: Value(interval),
        listeningNextReview: Value(nextReview),
        updatedAt: Value(now), // UTC
      );
    } else {
      return CardTableCompanion(
        speakingRepetitions: Value(reps),
        speakingEaseFactor: Value(ef),
        speakingInterval: Value(interval),
        speakingNextReview: Value(nextReview),
        updatedAt: Value(now), // UTC
      );
    }
  }
}

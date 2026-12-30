import 'package:drift/drift.dart' show Value;
import 'package:fluentflow/data/local/database.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_database.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = openTestDatabase());
  tearDown(() => db.close());

  CardTableCompanion card(String id, {int? createdAtUs, String deck = 'd1'}) => CardTableCompanion(
    id: Value(id),
    deckId: Value(deck),
    front: Value('Front $id'),
    back: Value('Back $id'),
    updatedAt: Value(DateTime.utc(2026, 1, 1)),
    createdAtUs: Value(createdAtUs),
  );

  test('os cards novos saem pela ordem em que foram criados, mesmo no mesmo segundo', () async {
    await db.cardDao.upsertAll([
      card('sem-data'),
      card('b', createdAtUs: 1700000000002000),
      card('c', createdAtUs: 1700000000003000),
      card('a', createdAtUs: 1700000000001000),
    ]);

    final due = await db.cardDao.getDueCards('d1', 'Listening', 3, 100);

    expect(due.map((c) => c.id), ['a', 'b', 'c']);
  });

  test('o que foi eliminado no servidor sai do deck, sem tocar nos outros', () async {
    await db.cardDao.upsertAll([card('a'), card('b'), card('x', deck: 'd2')]);

    await db.cardDao.deactivateMissing('d1', {'a'});

    expect((await db.cardDao.getByDeck('d1')).map((c) => c.id), ['a']);
    expect((await db.cardDao.getByDeck('d2')).map((c) => c.id), ['x']);

    // Se voltar a aparecer, volta a contar
    await db.cardDao.upsertAll([card('b').copyWith(isActive: const Value(true))]);
    expect(await db.cardDao.getByDeck('d1'), hasLength(2));
  });

  group('estudados hoje', () {
    CardTableCompanion studied(String id, int repetitions, {int inDays = 6}) => card(id).copyWith(
      listeningRepetitions: Value(repetitions),
      listeningInterval: const Value(6),
      listeningNextReview: Value(DateTime.now().toUtc().add(Duration(days: inDays))),
      listeningEaseFactor: const Value(2.5),
      updatedAt: Value(DateTime.now().toUtc()), // é o que o parse da API põe
    );

    test('sincronizar não conta os cards antigos como estudados hoje', () async {
      final cards = [studied('a', 3), studied('b', 2)];
      await db.cardDao.upsertAll(cards);
      await db.cardDao.upsertAll(cards);

      expect(await db.cardDao.countStudiedToday('d1', 'Listening'), 0);
    });

    test('um card revisto noutro aparelho desde a última sincronização conta', () async {
      await db.cardDao.upsertAll([studied('a', 3), studied('b', 2)]);
      await db.cardDao.upsertAll([studied('a', 4, inDays: 15), studied('b', 2)]);

      expect(await db.cardDao.countStudiedToday('d1', 'Listening'), 1);
    });

    test('o que se estudou aqui continua a contar, com a mesma facilidade', () async {
      await db.cardDao.upsertAll([card('a')]);
      await db.cardDao.applySM2('a', 'Listening', 3);
      final local = (await db.cardDao.getByDeck('d1')).single;

      // A API devolve o mesmo resultado, mas com a facilidade por omissão
      await db.cardDao.upsertAll([
        card('a').copyWith(
          listeningRepetitions: Value(local.listeningRepetitions),
          listeningInterval: Value(local.listeningInterval),
          listeningNextReview: Value(local.listeningNextReview),
          listeningEaseFactor: const Value(2.5),
          updatedAt: Value(DateTime.now().toUtc()),
        ),
      ]);

      expect(await db.cardDao.countStudiedToday('d1', 'Listening'), 1);
      expect((await db.cardDao.getByDeck('d1')).single.listeningEaseFactor, local.listeningEaseFactor);
      expect(local.listeningEaseFactor, lessThan(2.5));
    });
  });
}

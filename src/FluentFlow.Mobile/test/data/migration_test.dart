import 'package:flutter_test/flutter_test.dart';

import 'test_database.dart';

/// Esquema da versão 1, tal como está nos telemóveis que já têm a app. Não actualizar.
const _v1 = '''
CREATE TABLE deck_table (
  id TEXT NOT NULL, user_id TEXT NOT NULL, name TEXT NOT NULL, description TEXT NULL,
  language TEXT NOT NULL, native_language TEXT NOT NULL,
  max_new_cards_per_day INTEGER NOT NULL DEFAULT 20, max_reviews_per_day INTEGER NOT NULL DEFAULT 100,
  is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, last_sync_at INTEGER NULL,
  PRIMARY KEY (id));
CREATE TABLE card_table (
  id TEXT NOT NULL, deck_id TEXT NOT NULL, front TEXT NOT NULL, back TEXT NOT NULL,
  pronunciation TEXT NULL, audio_path TEXT NULL, cefr_level TEXT NULL,
  listening_repetitions INTEGER NOT NULL DEFAULT 0, listening_ease_factor REAL NOT NULL DEFAULT 2.5,
  listening_interval INTEGER NOT NULL DEFAULT 0, listening_next_review INTEGER NULL,
  speaking_repetitions INTEGER NOT NULL DEFAULT 0, speaking_ease_factor REAL NOT NULL DEFAULT 2.5,
  speaking_interval INTEGER NOT NULL DEFAULT 0, speaking_next_review INTEGER NULL,
  is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)), updated_at INTEGER NOT NULL,
  PRIMARY KEY (id));
CREATE TABLE pending_sync (
  id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, operation TEXT NOT NULL, payload TEXT NOT NULL,
  created_at INTEGER NOT NULL, retry_count INTEGER NOT NULL DEFAULT 0);
INSERT INTO deck_table (id, user_id, name, language, native_language, created_at, updated_at)
  VALUES ('d1', 'u1', 'Viagens', 'en', 'pt', 1700000000, 1700000000);
INSERT INTO card_table (id, deck_id, front, back, listening_repetitions, listening_ease_factor, listening_interval, updated_at)
  VALUES ('c1', 'd1', 'The red boat', 'O barco vermelho', 3, 2.36, 15, 1700000000);
INSERT INTO pending_sync (operation, payload, created_at) VALUES ('submitReview', '{"cardId":"c1"}', 1700000000);
PRAGMA user_version = 1;
''';

void main() {
  test('da versão 1 para a 2 não se perdem decks, progresso nem revisões por enviar', () async {
    final db = openTestDatabase(setup: (raw) => raw.execute(_v1));
    addTearDown(db.close);

    expect((await db.deckDao.getAll()).single.name, 'Viagens');
    final card = (await db.cardDao.getByDeck('d1')).single;
    expect((card.listeningRepetitions, card.listeningEaseFactor, card.listeningInterval), (3, 2.36, 15));
    expect(card.createdAtUs, isNull);
    expect((await db.select(db.pendingSyncTable).get()).single.payload, contains('c1'));

    // As tabelas novas já aceitam dados
    await db.courseDao.putCache('courses', '[]', 0);
    await db.courseDao.saveProgress('l1', positionMs: 1000);
    expect(await db.select(db.courseFileTable).get(), isEmpty);
  });

  test('numa instalação nova o banco nasce completo', () async {
    final db = openTestDatabase();
    addTearDown(db.close);

    expect(await db.cardDao.getByDeck('d1'), isEmpty);
    expect(await db.courseDao.getPendingProgress(), isEmpty);
  });
}

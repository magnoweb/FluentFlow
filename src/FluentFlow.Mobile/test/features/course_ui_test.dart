import 'package:fluentflow/data/dto/course_dto.dart';
import 'package:fluentflow/features/courses/course_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  LessonPhraseDto phrase(
    String id, {
    String? group,
    bool review = false,
    bool inDeck = false,
    String? translation = 'x',
  }) => LessonPhraseDto.fromJson({
    'id': id,
    'text': 'Phrase $id',
    'translation': translation,
    'groupKey': group,
    'needsReview': review,
    'inDeck': inDeck,
  });

  List<String> ids(List<LessonPhraseDto> phrases, [Set<String> added = const {}]) =>
      [for (final p in phrasesToAdd(phrases, added)) p.id];

  test('das variações da mesma frase vai só uma para o deck', () {
    expect(ids([phrase('a', group: 'g'), phrase('b', group: 'g'), phrase('c')]), ['a', 'c']);
  });

  test('se uma variação já está no deck, as outras não vão', () {
    final phrases = [phrase('a', group: 'g'), phrase('b', group: 'g', inDeck: true), phrase('c')];
    expect(ids(phrases), ['c']);
    expect(ids(phrases, {'c'}), isEmpty);
  });

  test('frases por rever ou sem tradução ficam de fora', () {
    final phrases = [
      phrase('a', group: 'g', review: true),
      phrase('b', group: 'g'),
      phrase('c', translation: null),
    ];
    expect(ids(phrases), ['b']);
  });
}

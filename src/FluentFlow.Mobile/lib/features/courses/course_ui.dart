import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/errors/app_exception.dart';
import '../../data/dto/course_dto.dart';
import '../../domain/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';

final coursesProvider = FutureProvider.autoDispose<List<CourseListItemDto>>((ref) async {
  final repo = ref.read(courseRepositoryProvider);
  await repo.pushPending();
  return repo.getCourses();
});

final courseMapProvider = FutureProvider.autoDispose.family<CourseMapDto, String>(
  (ref, id) => ref.read(courseRepositoryProvider).getMap(id),
);

/// Preferências do ecrã da aula.
class CoursePrefs {
  static const rates = [0.75, 1.0, 1.25, 1.5];

  final double rate;
  final bool showTranslation;

  const CoursePrefs({this.rate = 1.0, this.showTranslation = true});

  static Future<CoursePrefs> load() async {
    final p = await SharedPreferences.getInstance();
    final rate = p.getDouble('ff_course_rate') ?? 1.0;
    return CoursePrefs(
      rate: rates.contains(rate) ? rate : 1.0,
      showTranslation: p.getBool('ff_course_translation') ?? true,
    );
  }

  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setDouble('ff_course_rate', rate);
    await p.setBool('ff_course_translation', showTranslation);
  }

  CoursePrefs copyWith({double? rate, bool? showTranslation}) => CoursePrefs(
    rate: rate ?? this.rate,
    showTranslation: showTranslation ?? this.showTranslation,
  );
}

String lessonTypeLabel(AppLocalizations l10n, String type) => switch (type) {
  'Dialogue' => l10n.courseTypeDialogue,
  'Grammar' => l10n.courseTypeGrammar,
  'Pronunciation' => l10n.courseTypePronunciation,
  'NativeTalk' => l10n.courseTypeNativeTalk,
  'PhrasalVerbs' => 'Phrasal verbs',
  'Drill' => l10n.courseTypeDrill,
  'WrapUp' => l10n.courseTypeWrapUp,
  _ => type,
};

IconData lessonTypeIcon(String type) => switch (type) {
  'Dialogue' => Icons.forum_outlined,
  'Grammar' => Icons.menu_book_outlined,
  'Pronunciation' => Icons.record_voice_over_outlined,
  'NativeTalk' => Icons.public,
  'PhrasalVerbs' => Icons.link,
  'Drill' => Icons.timer_outlined,
  _ => Icons.play_circle_outline,
};

String audioLabel(AppLocalizations l10n, String kind) => switch (kind) {
  'DialogueOnce' => l10n.courseAudioDialogueOnce,
  'DialogueThreeTimes' => l10n.courseAudioDialogueThreeTimes,
  'WalkAndTalk' => "Walk 'n' Talk",
  'LessonAudio' => l10n.courseAudioLesson,
  _ => kind,
};

bool canAddToDeck(LessonPhraseDto p) => !p.needsReview && (p.translation?.isNotEmpty ?? false);

/// O que falta levar para o deck. Das variações da mesma frase ("We're" / "We are") basta uma.
List<LessonPhraseDto> phrasesToAdd(List<LessonPhraseDto> phrases, Set<String> added) {
  final groups = <String, List<LessonPhraseDto>>{};
  for (final p in phrases) {
    (groups[p.groupKey ?? p.id] ??= []).add(p);
  }
  return [
    for (final group in groups.values)
      if (!group.any((p) => p.inDeck || added.contains(p.id))) ...group.where(canAddToDeck).take(1),
  ];
}

/// Erro ao abrir uma página de cursos, com botão para tentar de novo.
class CourseError extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;

  const CourseError({super.key, required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final offline = error is NetworkException;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(offline ? Icons.wifi_off : Icons.error_outline, size: 40, color: Colors.grey.shade600),
            const SizedBox(height: 12),
            Text(offline ? l10n.courseOffline : l10n.commonError, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: Text(l10n.commonRetry)),
          ],
        ),
      ),
    );
  }
}

/// Barra de progresso com o texto "3 de 8 aulas".
class LessonsProgress extends StatelessWidget {
  final int done;
  final int total;

  const LessonsProgress({super.key, required this.done, required this.total});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        AppLocalizations.of(context)!.courseProgress(done, total),
        style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
      ),
      const SizedBox(height: 6),
      LinearProgressIndicator(
        value: total == 0 ? 0 : done / total,
        minHeight: 5,
        borderRadius: BorderRadius.circular(3),
      ),
    ],
  );
}

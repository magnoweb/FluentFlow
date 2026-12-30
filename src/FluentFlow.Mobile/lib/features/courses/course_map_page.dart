import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/downloads/course_downloader.dart';
import '../../data/dto/course_dto.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/ff_app_bar.dart';
import '../../shared/widgets/ff_loading.dart';
import '../podcasts/podcast_provider.dart' show formatPodcastTime;
import 'course_downloads.dart';
import 'course_ui.dart';

/// Mapa do curso: a aula a continuar e as unidades por etapa.
class CourseMapPage extends ConsumerWidget {
  final String courseId;

  /// Página inicial da aba: não há para onde voltar.
  final bool isRoot;

  const CourseMapPage({super.key, required this.courseId, this.isRoot = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final map = ref.watch(courseMapProvider(courseId));
    final deckId = map.valueOrNull?.deckId;
    final storage = ref.watch(courseStorageProvider(courseId)).valueOrNull ?? const {};

    return Scaffold(
      appBar: FFAppBar(
        title: map.valueOrNull?.title ?? l10n.navCourses,
        showBack: !isRoot,
        actions: [
          if (deckId != null)
            IconButton(
              tooltip: l10n.courseOpenDeck,
              icon: const Icon(Icons.style_outlined),
              onPressed: () => context.go('/decks/$deckId'),
            ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(courseMapProvider(courseId).future),
          child: map.when(
            skipLoadingOnReload: true, // ao voltar de uma aula, não piscar
            loading: () => const FFLoading(),
            error: (e, _) => CourseError(error: e, onRetry: () => ref.invalidate(courseMapProvider(courseId))),
            data: (data) => _content(context, l10n, data, storage),
          ),
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    AppLocalizations l10n,
    CourseMapDto map,
    Map<String, UnitStorage> storage,
  ) {
    final children = <Widget>[_hero(context, l10n, map)];
    int? wave;
    for (final unit in map.units) {
      if (unit.wave != wave) {
        wave = unit.wave;
        children.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
            child: Text(l10n.courseWave(unit.wave), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          ),
        );
      }
      children.add(_unit(context, l10n, unit, isDownloaded: storage[unit.id]?.isComplete ?? false));
    }
    return ListView(padding: const EdgeInsets.all(16), children: children);
  }

  Widget _hero(BuildContext context, AppLocalizations l10n, CourseMapDto map) {
    final next = [
      for (final unit in map.units)
        for (final lesson in unit.lessons)
          if (lesson.id == map.continueLessonId) (unit, lesson),
    ].firstOrNull;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(12)),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.courseProgress(map.completedLessons, map.totalLessons)),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: map.totalLessons == 0 ? 0 : map.completedLessons / map.totalLessons,
              minHeight: 5,
              borderRadius: BorderRadius.circular(3),
              color: Colors.white,
              backgroundColor: Colors.white.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            if (next case (final unit, final lesson)?) ...[
              Text(lesson.title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text('${l10n.courseUnitDay(unit.number, lesson.day)} · ${lessonTypeLabel(l10n, lesson.type)}'),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppTheme.primary),
                icon: const Icon(Icons.play_arrow),
                label: Text(
                  lesson.positionMs > 0
                      ? l10n.courseContinueAt(formatPodcastTime(lesson.positionMs))
                      : map.completedLessons > 0
                      ? l10n.podcastsContinue
                      : l10n.courseStart,
                ),
                onPressed: () => context.push('/courses/lessons/${lesson.id}'),
              ),
            ] else
              Text(l10n.courseAllDone, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _unit(
    BuildContext context,
    AppLocalizations l10n,
    CourseUnitDto unit, {
    required bool isDownloaded,
  }) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.push('/courses/$courseId/units/${unit.number}'),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            SizedBox(
              width: 36,
              child: unit.isCompleted
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : Text(
                      '${unit.number}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppTheme.primary),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    unit.isCompleted ? '${unit.number}. ${unit.title}' : unit.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  LessonsProgress(done: unit.completedLessons, total: unit.totalLessons),
                ],
              ),
            ),
            if (isDownloaded)
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Icon(
                  Icons.download_done,
                  size: 20,
                  color: Colors.grey.shade600,
                  semanticLabel: l10n.courseDownloaded,
                ),
              ),
            if (unit.bestQuizScore case final score?)
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text('Quiz\n$score%', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
              ),
          ],
        ),
      ),
    ),
  );
}

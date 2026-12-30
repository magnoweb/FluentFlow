import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/dto/course_dto.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/ff_app_bar.dart';
import '../../shared/widgets/ff_loading.dart';
import '../podcasts/podcast_provider.dart' show formatPodcastTime;
import 'course_downloads.dart';
import 'course_ui.dart';

/// As aulas de uma unidade, por dia.
class UnitPage extends ConsumerWidget {
  final String courseId;
  final int number;
  const UnitPage({super.key, required this.courseId, required this.number});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final map = ref.watch(courseMapProvider(courseId));

    return Scaffold(
      appBar: FFAppBar(title: l10n.courseUnit(number)),
      body: SafeArea(
        child: map.when(
          skipLoadingOnReload: true,
          loading: () => const FFLoading(),
          error: (e, _) => CourseError(error: e, onRetry: () => ref.invalidate(courseMapProvider(courseId))),
          data: (data) {
            final unit = data.units.where((u) => u.number == number).firstOrNull;
            return unit == null
                ? Center(child: Text(l10n.courseUnitNotFound))
                : _content(context, l10n, unit, data.continueLessonId);
          },
        ),
      ),
    );
  }

  Widget _content(BuildContext context, AppLocalizations l10n, CourseUnitDto unit, String? continueId) {
    final children = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
        child: Text(unit.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: LessonsProgress(done: unit.completedLessons, total: unit.totalLessons),
      ),
      const SizedBox(height: 8),
      UnitDownloadTile(courseId: courseId, unit: unit),
    ];
    int? day;
    for (final lesson in unit.lessons) {
      if (lesson.day != day) {
        day = lesson.day;
        children.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 20, 4, 6),
            child: Text(l10n.courseDay(lesson.day), style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        );
      }
      children.add(_lesson(context, l10n, lesson, isNext: lesson.id == continueId));
    }
    return ListView(padding: const EdgeInsets.all(16), children: children);
  }

  Widget _lesson(BuildContext context, AppLocalizations l10n, LessonSummaryDto lesson, {required bool isNext}) {
    final started = !lesson.isCompleted && lesson.positionMs > 0;
    final details = [
      lessonTypeLabel(l10n, lesson.type),
      if (started)
        l10n.podcastsStoppedAt(formatPodcastTime(lesson.positionMs), formatPodcastTime(lesson.durationMs))
      else if (lesson.durationMs > 0)
        formatPodcastTime(lesson.durationMs)
      else if (lesson.phraseCount > 0)
        l10n.coursePhraseCount(lesson.phraseCount),
    ];
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: isNext
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppTheme.primary, width: 1.5),
            )
          : null,
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(lessonTypeIcon(lesson.type), color: AppTheme.primary),
        title: Text(lesson.title),
        subtitle: Text(details.join(' · ')),
        trailing: lesson.isCompleted
            ? Icon(Icons.check_circle, color: Colors.green, semanticLabel: l10n.courseLessonDone)
            : const Icon(Icons.chevron_right),
        onTap: () => context.push('/courses/lessons/${lesson.id}'),
      ),
    );
  }
}

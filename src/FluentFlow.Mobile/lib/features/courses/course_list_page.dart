import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/dto/course_dto.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/ff_app_bar.dart';
import '../../shared/widgets/ff_card.dart';
import '../../shared/widgets/ff_loading.dart';
import 'course_map_page.dart';
import 'course_ui.dart';

class CourseListPage extends ConsumerWidget {
  const CourseListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final courses = ref.watch(coursesProvider);

    // Com um só curso, a lista seria um passo a mais
    if (courses.valueOrNull case [final only]) return CourseMapPage(courseId: only.id, isRoot: true);

    return Scaffold(
      appBar: FFAppBar(title: l10n.navCourses, showBack: false),
      body: SafeArea(
        child: courses.when(
          loading: () => const FFLoading(),
          error: (e, _) => CourseError(error: e, onRetry: () => ref.invalidate(coursesProvider)),
          data: (items) => items.isEmpty ? _empty(l10n) : _list(context, items),
        ),
      ),
    );
  }

  Widget _empty(AppLocalizations l10n) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.courseEmpty, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(l10n.courseEmptyHint, textAlign: TextAlign.center),
        ],
      ),
    ),
  );

  Widget _list(BuildContext context, List<CourseListItemDto> items) => ListView(
    padding: const EdgeInsets.all(12),
    children: [
      for (final course in items)
        FFCard(
          onTap: () => context.push('/courses/${course.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(course.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              LessonsProgress(done: course.completedLessons, total: course.totalLessons),
            ],
          ),
        ),
    ],
  );
}

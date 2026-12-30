import 'package:fluentflow/core/providers/locale_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/auth/login_page.dart';
import 'features/auth/auth_provider.dart';
import 'features/auth/social_callback_page.dart';
import 'features/home/home_page.dart';
import 'features/courses/course_list_page.dart';
import 'features/courses/course_map_page.dart';
import 'features/courses/downloads_page.dart';
import 'features/courses/lesson_page.dart';
import 'features/courses/unit_page.dart';
import 'features/decks/deck_list_page.dart';
import 'features/decks/deck_detail_page.dart';
import 'features/podcasts/podcast_library_page.dart';
import 'features/podcasts/podcast_player_page.dart';
import 'features/shell/app_shell.dart';
import 'features/study/session_list_page.dart';
import 'features/study/study_plan_page.dart';
import 'features/study/study_session_page.dart';
import 'features/study/study_summary_page.dart';
import 'l10n/app_localizations.dart';
import 'shared/theme/app_theme.dart';
import 'core/constants/storage_keys.dart';

const _publicRoutes = ['/login'];

/// Um só router durante toda a vida da app: recriá-lo apagava a página aberta em cada aba.
final _routerProvider = Provider<GoRouter>((ref) {
  final authChanged = ValueNotifier(0);
  ref.listen(authProvider.select((s) => s.isAuthenticated), (_, __) => authChanged.value++);

  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: authChanged,
    redirect: (context, state) {
      final isAuthenticated = ref.read(authProvider).isAuthenticated;
      final isPublic = _publicRoutes.contains(state.matchedLocation);

      // Callback de social login — não redirecionar
      if (state.matchedLocation == '/social-callback') return null;

      if (!isAuthenticated && !isPublic) return '/login';
      if (isAuthenticated && isPublic) return '/';

      return null;
    },
    // Endereço desconhecido (ex.: o link de regresso do login social)
    onException: (_, __, router) => router.go('/'),
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(
        path: '/social-callback',
        builder: (_, state) => SocialCallbackPage(callbackUri: state.uri.toString()),
      ),

      // ── Abas (pela ordem de AppTab) ─────────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/', builder: (_, __) => const HomePage())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/courses',
                builder: (_, __) => const CourseListPage(),
                routes: [
                  GoRoute(
                    path: 'lessons/:id',
                    builder: (_, state) => LessonPage(
                      key: ValueKey(state.pathParameters['id']), // outra aula, outro estado
                      lessonId: state.pathParameters['id']!,
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => CourseMapPage(courseId: state.pathParameters['id']!),
                  ),
                  GoRoute(
                    path: ':id/units/:number',
                    builder: (_, state) => UnitPage(
                      courseId: state.pathParameters['id']!,
                      number: int.tryParse(state.pathParameters['number']!) ?? 0,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/decks',
                builder: (_, __) => const DeckListPage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => DeckDetailPage(
                      key: ValueKey(state.pathParameters['id']),
                      deckId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/podcasts',
                builder: (_, __) => const PodcastLibraryPage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => PodcastPlayerPage(
                      episodeId: state.pathParameters['id']!,
                      start: state.uri.queryParameters['start'],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      // ── Sem barra: por cima das abas ────────────────────────────────────
      GoRoute(path: '/downloads', builder: (_, __) => const DownloadsPage()),
      GoRoute(path: '/sessions', builder: (_, __) => const SessionListPage()),
      GoRoute(
        path: '/sessions/:id',
        builder: (_, state) => SessionDetailPage(sessionId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/study/:deckId/plan',
        builder: (_, state) => StudyPlanPage(deckId: state.pathParameters['deckId']!),
      ),
      GoRoute(
        path: '/study/:sessionId/:deckId/:mode',
        builder: (_, state) => StudySessionPage(
          sessionId: state.pathParameters['sessionId']!,
          deckId: state.pathParameters['deckId']!,
          mode: state.pathParameters['mode']!,
        ),
      ),
      GoRoute(
        path: '/study/summary/:sessionId',
        builder: (_, state) => StudySummaryPage(
          sessionId: state.pathParameters['sessionId']!,
          reviewed: int.tryParse(state.uri.queryParameters['reviewed'] ?? '0') ?? 0,
          average: double.tryParse(state.uri.queryParameters['average'] ?? '0') ?? 0.0,
        ),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    authChanged.dispose();
  });
  return router;
});

class FluentFlowApp extends ConsumerWidget {
  const FluentFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: 'FluentFlow',
      theme: AppTheme.light,
      routerConfig: ref.watch(_routerProvider),
      debugShowCheckedModeBanner: false,

      // ── Localização ──────────────────────────────────────────────────────
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    );
  }
}

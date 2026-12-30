import 'package:fluentflow/features/shell/app_shell.dart';
import 'package:fluentflow/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  late GoRouter router;

  Widget page(String name, {String? next}) => Scaffold(
    body: Builder(
      builder: (context) => TextButton(
        onPressed: next == null ? null : () => context.push(next),
        child: Text('página $name'),
      ),
    ),
  );

  StatefulShellBranch branch(String path) => StatefulShellBranch(
    routes: [
      GoRoute(
        path: path,
        builder: (_, __) => page(path, next: '$path/x'),
        routes: [GoRoute(path: 'x', builder: (_, __) => page('$path/x'))],
      ),
    ],
  );

  Future<void> open(WidgetTester tester) async {
    router = GoRouter(
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, __, shell) => AppShell(shell: shell),
          branches: [
            StatefulShellBranch(
              routes: [GoRoute(path: '/', builder: (_, __) => page('home'))],
            ),
            for (final path in ['/courses', '/decks', '/podcasts']) branch(path),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          locale: const Locale('pt'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('cada aba guarda a página onde ficou; tocar de novo volta ao início dela', (tester) async {
    await open(tester);
    await tap(tester, 'Cursos');
    await tap(tester, 'página /courses');
    expect(find.text('página /courses/x'), findsOneWidget);

    await tap(tester, 'Decks');
    expect(find.text('página /decks'), findsOneWidget);
    await tap(tester, 'Cursos');
    expect(find.text('página /courses/x'), findsOneWidget);

    await tap(tester, 'Cursos');
    expect(find.text('página /courses'), findsOneWidget);
    expect(find.text('página /courses/x'), findsNothing);
  });

  testWidgets('voltar recua dentro da aba e depois vai para a Home', (tester) async {
    await open(tester);
    await tap(tester, 'Podcasts');
    await tap(tester, 'página /podcasts');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('página /podcasts'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('página home'), findsOneWidget);
  });

  testWidgets('a aba activa fica disponível para as páginas pararem o som', (tester) async {
    await open(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(AppShell)));
    await tap(tester, 'Decks');
    expect(container.read(currentTabProvider), AppTab.decks);

    router.go('/courses/x'); // também quando se muda por um botão da página
    await tester.pumpAndSettle();
    expect(container.read(currentTabProvider), AppTab.courses);
  });
}

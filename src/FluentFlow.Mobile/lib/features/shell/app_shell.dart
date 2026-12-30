import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/theme/app_theme.dart';
import '../courses/course_ui.dart';
import '../decks/deck_provider.dart';
import '../home/home_provider.dart';

/// Abas da barra inferior, pela ordem das rotas em app.dart.
enum AppTab { home, courses, decks, podcasts }

/// As páginas das outras abas continuam vivas: é por aqui que sabem que deixaram de se ver.
final currentTabProvider = StateProvider<AppTab>((_) => AppTab.home);

/// Barra inferior. Cada aba guarda a página onde ficou.
class AppShell extends ConsumerStatefulWidget {
  final StatefulNavigationShell shell;
  const AppShell({super.key, required this.shell});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  @override
  void initState() {
    super.initState();
    _tabChanged(refresh: false);
  }

  @override
  void didUpdateWidget(AppShell old) {
    super.didUpdateWidget(old);
    if (old.shell.currentIndex != widget.shell.currentIndex) _tabChanged(refresh: true);
  }

  void _tabChanged({required bool refresh}) {
    final tab = AppTab.values[widget.shell.currentIndex];
    // Durante o build não se podem alterar providers
    Future.microtask(() {
      if (!mounted) return;
      ref.read(currentTabProvider.notifier).state = tab;
      if (!refresh) return;
      switch (tab) {
        case AppTab.home:
          ref.invalidate(decksProvider);
          ref.invalidate(homeSummaryProvider);
        case AppTab.courses:
          ref.invalidate(coursesProvider);
          ref.invalidate(courseMapProvider);
        case AppTab.decks:
          ref.invalidate(decksProvider);
          ref.invalidate(dashboardProvider);
        case AppTab.podcasts:
          break; // o player já actualiza a biblioteca
      }
    });
  }

  void _select(int index) => widget.shell.goBranch(
    index,
    initialLocation: index == widget.shell.currentIndex, // tocar na aba activa volta ao início dela
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return PopScope(
      canPop: widget.shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.shell.goBranch(0); // no início de outra aba, "Voltar" vai para a Home
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false, // cada página trata do teclado
        body: widget.shell,
        bottomNavigationBar: keyboardOpen
            ? null
            : BottomNavigationBar(
                type: BottomNavigationBarType.fixed,
                currentIndex: widget.shell.currentIndex,
                selectedItemColor: AppTheme.primary,
                unselectedItemColor: Colors.grey.shade700,
                selectedFontSize: 12,
                onTap: _select,
                items: [
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.home_outlined),
                    activeIcon: const Icon(Icons.home),
                    label: l10n.navHome,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.school_outlined),
                    activeIcon: const Icon(Icons.school),
                    label: l10n.navCourses,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.style_outlined),
                    activeIcon: const Icon(Icons.style),
                    label: l10n.navDecksShort,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.podcasts),
                    label: l10n.navPodcasts,
                  ),
                ],
              ),
      ),
    );
  }
}

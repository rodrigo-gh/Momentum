import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:momentum/app/providers.dart';
import 'package:momentum/features/auth/presentation/onboarding_page.dart';
import 'package:momentum/features/auth/presentation/welcome_page.dart';
import 'package:momentum/features/rhythm/presentation/rhythm_page.dart';
import 'package:momentum/features/settings/domain/app_settings.dart';
import 'package:momentum/features/settings/presentation/settings_page.dart';
import 'package:momentum/features/tasks/presentation/tasks_page.dart';
import 'package:momentum/features/today/presentation/day_review_page.dart';
import 'package:momentum/features/today/presentation/today_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefreshNotifier();
  ref.listen(authStateProvider, (_, _) => refresh.notify());
  ref.listen(settingsControllerProvider, (_, _) => refresh.notify());
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: '/today',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final settingsAsync = ref.read(settingsControllerProvider);
      final location = state.matchedLocation;
      final guard =
          location == '/loading' ||
          location == '/welcome' ||
          location == '/onboarding';

      if (auth.isLoading || settingsAsync.isLoading) {
        return location == '/loading' ? null : '/loading';
      }
      final user = auth.valueOrNull;
      if (user == null) return location == '/welcome' ? null : '/welcome';

      final settings = settingsAsync.valueOrNull ?? const AppSettings();
      if (!settings.hasCompletedOnboarding) {
        return location == '/onboarding' ? null : '/onboarding';
      }
      if (guard) return '/today';
      return null;
    },
    routes: [
      GoRoute(path: '/loading', builder: (_, _) => const _LoadingPage()),
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomePage()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingPage()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _HomeShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/today', builder: (_, _) => const TodayPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/tasks', builder: (_, _) => const TasksPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/rhythm', builder: (_, _) => const RhythmPage()),
            ],
          ),
        ],
      ),
      GoRoute(path: '/day-review', builder: (_, _) => const DayReviewPage()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _RouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

class _HomeShell extends StatelessWidget {
  const _HomeShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today_rounded),
            label: 'Hoje',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist_rounded),
            label: 'Tarefas',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Ritmo',
          ),
        ],
      ),
    );
  }
}

class _LoadingPage extends StatelessWidget {
  const _LoadingPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Semantics(
          label: 'Abrindo Momentum',
          child: const CircularProgressIndicator(),
        ),
      ),
    );
  }
}

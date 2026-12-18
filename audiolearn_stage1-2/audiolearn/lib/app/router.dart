import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/stage_placeholder_screen.dart';
import '../data/providers/auth_providers.dart';
import '../features/auth/presentation/forgot_password_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/home/presentation/app_shell.dart';
import '../features/library/presentation/book_list_screen.dart';
import '../features/library/providers/book_providers.dart';
import '../features/listening/presentation/listening_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authStateProvider, (_, __) => refresh.value++);
  ref.onDispose(refresh.dispose);

  const authPaths = {AppRoutes.loginPath, AppRoutes.registerPath, AppRoutes.forgotPath};

  final router = GoRouter(
    initialLocation: AppRoutes.listeningPath,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      if (auth.isLoading) return null;
      final loggedIn = auth.valueOrNull != null;
      final onAuthPage = authPaths.contains(state.matchedLocation);
      if (!loggedIn) return onAuthPage ? null : AppRoutes.loginPath;
      if (onAuthPage) return AppRoutes.listeningPath;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.loginPath,
        name: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.registerPath,
        name: AppRoutes.register,
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPath,
        name: AppRoutes.forgot,
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.studiesPath,
              name: AppRoutes.studies,
              builder: (_, __) => const StagePlaceholderScreen(
                  title: 'Études', icon: Icons.school_rounded, stage: 5),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.listeningPath,
              name: AppRoutes.listening,
              builder: (_, __) => const ListeningScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.podcastsPath,
              name: AppRoutes.podcasts,
              builder: (_, __) => const StagePlaceholderScreen(
                  title: 'Podcasts', icon: Icons.podcasts_rounded, stage: 5),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.libraryPath,
              name: AppRoutes.library,
              builder: (_, __) => const StagePlaceholderScreen(
                  title: 'Bibliothèque', icon: Icons.local_library_rounded, stage: 5),
            ),
          ]),
        ],
      ),
      GoRoute(
        path: '/recherche',
        name: AppRoutes.search,
        builder: (_, __) => const StagePlaceholderScreen(
            title: 'Recherche', icon: Icons.search_rounded, stage: 5, standalone: true),
      ),
      GoRoute(
        path: '/profil',
        name: AppRoutes.profile,
        builder: (_, __) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/lecteur',
        name: AppRoutes.player,
        builder: (_, __) => const StagePlaceholderScreen(
            title: 'Lecteur', icon: Icons.play_circle_rounded, stage: 3, standalone: true),
      ),
      GoRoute(
        path: '/livre/:id',
        name: AppRoutes.book,
        builder: (_, __) => const StagePlaceholderScreen(
            title: 'Détail du livre', icon: Icons.menu_book_rounded, stage: 5, standalone: true),
      ),
      GoRoute(
        path: '/liste/:filter',
        name: AppRoutes.bookList,
        redirect: (_, state) =>
            BookListFilter.fromSlug(state.pathParameters['filter']) == null
                ? AppRoutes.listeningPath
                : null,
        builder: (_, state) => BookListScreen(
          filter: BookListFilter.fromSlug(state.pathParameters['filter'])!,
        ),
      ),
      GoRoute(
        path: '/historique',
        name: AppRoutes.history,
        builder: (_, __) => const StagePlaceholderScreen(
            title: 'Historique', icon: Icons.history_rounded, stage: 5, standalone: true),
      ),
      GoRoute(
        path: '/parametres',
        name: AppRoutes.settings,
        builder: (_, __) => const StagePlaceholderScreen(
            title: 'Paramètres', icon: Icons.settings_rounded, stage: 5, standalone: true),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

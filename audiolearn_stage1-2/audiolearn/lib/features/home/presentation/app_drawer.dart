import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../library/providers/book_providers.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void go(String path) {
      Navigator.of(context).pop();
      context.go(path);
    }

    void push(String name, {Map<String, String> params = const {}}) {
      Navigator.of(context).pop();
      context.pushNamed(name, pathParameters: params);
    }

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: AppLogo(),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _item(Icons.home_rounded, 'Accueil', () => go(AppRoutes.listeningPath)),
                  _item(Icons.school_rounded, 'Études', () => go(AppRoutes.studiesPath)),
                  _item(Icons.headphones_rounded, 'Écoute', () => go(AppRoutes.listeningPath)),
                  _item(Icons.podcasts_rounded, 'Podcasts', () => go(AppRoutes.podcastsPath)),
                  _item(Icons.local_library_rounded, 'Bibliothèque', () => go(AppRoutes.libraryPath)),
                  const Divider(height: 24),
                  _item(Icons.favorite_rounded, 'Favoris',
                      () => push(AppRoutes.bookList, params: {'filter': BookListFilter.favorites.slug})),
                  _item(Icons.history_rounded, 'Historique', () => push(AppRoutes.history)),
                  _item(Icons.settings_rounded, 'Paramètres', () => push(AppRoutes.settings)),
                ],
              ),
            ),
            const Divider(height: 1),
            _item(Icons.logout_rounded, 'Déconnexion', () async {
              Navigator.of(context).pop();
              await ref.read(authRepositoryProvider).signOut();
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _item(IconData icon, String label, VoidCallback onTap) => ListTile(
        leading: Icon(icon, color: AppColors.lavender),
        title: Text(label, style: AppTypography.sans(size: 15, weight: FontWeight.w600)),
        onTap: onTap,
      );
}

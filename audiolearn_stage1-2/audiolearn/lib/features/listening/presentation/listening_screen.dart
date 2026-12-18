import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/book_list_tile.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../data/services/dev_seed_service.dart';
import '../../../data/services/firebase_service.dart';
import '../../library/providers/book_providers.dart';
import '../widgets/category_selector.dart';
import '../widgets/now_playing_card.dart';
import '../widgets/time_based_section.dart';
import '../widgets/weekly_selection_section.dart';

class ListeningScreen extends ConsumerWidget {
  const ListeningScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books = ref.watch(booksProvider);

    return books.when(
      loading: () => const _ListeningSkeleton(),
      error: (_, __) => ErrorView(
        message:
            'Impossible de charger votre bibliothèque. Vérifiez votre connexion.',
        onRetry: () => ref.invalidate(booksProvider),
      ),
      data: (list) =>
          list.isEmpty ? const _EmptyLibraryView() : const _ListeningContent(),
    );
  }
}

class _ListeningContent extends ConsumerWidget {
  const _ListeningContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(listeningCategoryProvider);

    const pad = EdgeInsets.symmetric(horizontal: AppSpacing.l);

    final List<Widget> children = [
      const SizedBox(height: AppSpacing.s),
      const CategorySelector(),
      const SizedBox(height: AppSpacing.xl),
    ];

    switch (category) {
      case ListeningCategory.courses:
        children.add(
          _RedirectState(
            icon: Icons.school_rounded,
            title: 'Cours enregistrés',
            message:
                'Retrouvez vos cours et leur progression dans l’onglet Études.',
            label: 'Ouvrir Études',
            path: AppRoutes.studiesPath,
          ),
        );

      case ListeningCategory.podcasts:
        children.add(
          _RedirectState(
            icon: Icons.podcasts_rounded,
            title: 'Podcasts',
            message:
                'Découvrez et suivez vos podcasts dans l’onglet Podcasts.',
            label: 'Ouvrir Podcasts',
            path: AppRoutes.podcastsPath,
          ),
        );

      case ListeningCategory.favorites:
        children.addAll([
          const Padding(
            padding: pad,
            child: SectionHeader(title: 'Vos favoris', showDot: true),
          ),
          const SizedBox(height: AppSpacing.m),
          const Padding(
            padding: pad,
            child: _FavoritesList(),
          ),
        ]);

      case ListeningCategory.all:
      case ListeningCategory.audiobooks:
        children.addAll([
          Padding(
            padding: pad,
            child: SectionHeader(
              title: 'En cours d’écoute',
              showDot: true,
              trailing: Text(
                'REPRISE IMMÉDIATE',
                style: AppTypography.overline(),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          const Padding(
            padding: pad,
            child: NowPlayingCard(),
          ),
          const SizedBox(height: AppSpacing.xxl),
          const Padding(
            padding: pad,
            child: TimeBasedSection(),
          ),
          const SizedBox(height: AppSpacing.xxl),
          const Padding(
            padding: pad,
            child: WeeklySelectionSection(),
          ),
        ]);
    }

    children.add(const SizedBox(height: AppSpacing.xxl));

    return ListView(
      children: children,
    );
  }
}

class _FavoritesList extends ConsumerWidget {
  const _FavoritesList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(
      bookListProvider(BookListFilter.favorites),
    );

    return favorites.when(
      loading: () => const SkeletonBox(height: 90),
      error: (_, __) => const SizedBox.shrink(),
      data: (books) {
        if (books.isEmpty) {
          return const EmptyState(
            icon: Icons.favorite_border_rounded,
            title: 'Aucun favori pour le moment',
            message:
                'Touchez le marque-page d’un livre pour le retrouver ici.',
          );
        }

        return Column(
          children: [
            for (final b in books) ...[
              BookListTile(book: b),
              const SizedBox(height: AppSpacing.s),
            ],
          ],
        );
      },
    );
  }
}

class _RedirectState extends StatelessWidget {
  const _RedirectState({
    required this.icon,
    required this.title,
    required this.message,
    required this.label,
    required this.path,
  });

  final IconData icon;
  final String title;
  final String message;
  final String label;
  final String path;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxxl),
      child: EmptyState(
        icon: icon,
        title: title,
        message: message,
        actionLabel: label,
        onAction: () => context.go(path),
      ),
    );
  }
}

class _ListeningSkeleton extends StatelessWidget {
  const _ListeningSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.l),
        child: Column(
          children: [
            SkeletonBox(height: 40, radius: 999),
            SizedBox(height: AppSpacing.xl),
            SkeletonBox(
              height: 340,
              radius: AppRadius.card,
            ),
            SizedBox(height: AppSpacing.xl),
            SkeletonBox(height: 110),
            SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

class _EmptyLibraryView extends ConsumerStatefulWidget {
  const _EmptyLibraryView();

  @override
  ConsumerState<_EmptyLibraryView> createState() =>
      _EmptyLibraryViewState();
}

class _EmptyLibraryViewState extends ConsumerState<_EmptyLibraryView> {
  bool _seeding = false;

  Future<void> _seed() async {
    setState(() => _seeding = true);

    final messenger = ScaffoldMessenger.of(context);

    try {
      await DevSeedService(
        ref.read(firestoreProvider),
      ).seedBooks();

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Données de démonstration chargées.'),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Échec du chargement. Vérifiez vos règles Firestore.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _seeding = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.menu_book_rounded,
      title: 'Aucun livre pour le moment',
      message: kDebugMode
          ? 'Ajoutez des livres dans la collection « books » de Firestore, ou chargez les données de démonstration (mode développement).'
          : 'De nouveaux contenus arrivent bientôt.',
      actionLabel: kDebugMode
          ? (_seeding
              ? 'Chargement…'
              : 'Charger les données de démonstration')
          : null,
      onAction: kDebugMode && !_seeding ? _seed : null,
    );
  }
}

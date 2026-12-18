import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/book_cover.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../data/models/book_model.dart';
import '../../../data/providers/auth_providers.dart';
import '../../library/providers/book_providers.dart';
import '../../library/providers/favorites_actions.dart';
import '../providers/audio_controller.dart';

class WeeklySelectionSection extends ConsumerWidget {
  const WeeklySelectionSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(weeklySelectionProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Sélection de la semaine',
          subtitle: 'Recommandé pour les concours & partiels',
          trailing: TextButton(
            onPressed: () => context.pushNamed(
              AppRoutes.bookList,
              pathParameters: {'filter': BookListFilter.selection.slug},
            ),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.lavender,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 36),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Explorer', style: AppTypography.sans(size: 13, weight: FontWeight.w700, color: AppColors.lavender)),
                const Icon(Icons.chevron_right_rounded, size: 18),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.m),
        selection.when(
          loading: () => const SkeletonBox(height: 170, radius: AppRadius.card),
          error: (_, __) => const SizedBox.shrink(),
          data: (books) {
            if (books.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: AppColors.cardSecondary,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: Text('Aucun livre pour le moment', style: AppTypography.body()),
              );
            }
            return _FeaturedBookCard(book: books.first);
          },
        ),
      ],
    );
  }
}

class _FeaturedBookCard extends ConsumerWidget {
  const _FeaturedBookCard({required this.book});
  final BookModel book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(favoriteIdsProvider.select((ids) => ids.contains(book.id)));
    final subtitle = [book.author, if (book.publisher.isNotEmpty) book.publisher].join(' • ');
    final isCurrentPlaying = ref.watch(
      audioControllerProvider.select((s) => s.book?.id == book.id && s.playing),
    );

    return Material(
      color: AppColors.cardSecondary,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: () => context.pushNamed(AppRoutes.book, pathParameters: {'id': book.id}),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.m),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 96, child: BookCover(url: book.coverUrl, radius: 14)),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (book.featured)
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.warning.withOpacity(0.16),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                AppConstants.featuredBadge,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.sans(
                                  size: 10.5,
                                  weight: FontWeight.w800,
                                  color: AppColors.warning,
                                ),
                              ),
                            ),
                          )
                        else
                          const Spacer(),
                        const Spacer(),
                        InkWell(
                          onTap: () => toggleFavoriteBook(ref, context, book),
                          customBorder: const CircleBorder(),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              isFavorite ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                              size: 22,
                              color: isFavorite ? AppColors.lavender : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.serifTitle(size: 19),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.sans(size: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, size: 16, color: AppColors.warning),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            book.hasRating
                                ? '${book.rating.toStringAsFixed(1)} / 5'
                                : 'Pas encore noté',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.sans(size: 12, weight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.schedule_rounded, size: 14, color: AppColors.textMuted),
                        const SizedBox(width: 3),
                        Text(
                          book.durationLabel,
                          style: AppTypography.sans(size: 12, color: AppColors.textMuted),
                        ),
                        const Spacer(),
                        Material(
                          color: AppColors.lavender,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () {
                              final controller = ref.read(audioControllerProvider.notifier);
                              final isCurrent = ref.read(audioControllerProvider).book?.id == book.id;
                              if (isCurrent) {
                                controller.togglePlay();
                              } else {
                                controller.open(book);
                              }
                            },
                            child: SizedBox(
                              width: 38,
                              height: 38,
                              child: Icon(
                                isCurrentPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                size: 24,
                                color: AppColors.onAccent,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

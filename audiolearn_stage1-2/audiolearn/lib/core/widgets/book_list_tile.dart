import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/models/book_model.dart';
import '../../data/providers/auth_providers.dart';
import '../../features/library/providers/favorites_actions.dart';
import '../../features/listening/providers/audio_controller.dart';
import '../constants/app_spacing.dart';
import 'book_cover.dart';

class BookListTile extends ConsumerWidget {
  const BookListTile({super.key, required this.book});
  final BookModel book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(favoriteIdsProvider.select((ids) => ids.contains(book.id)));
    return Material(
      color: AppColors.cardSecondary,
      borderRadius: BorderRadius.circular(AppRadius.cardSmall),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.cardSmall),
        onTap: () => context.pushNamed(AppRoutes.book, pathParameters: {'id': book.id}),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Row(
            children: [
              SizedBox(width: 56, child: BookCover(url: book.coverUrl, radius: 10)),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.serifTitle(size: 16)),
                    const SizedBox(height: 3),
                    Text(book.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.sans(size: 12, color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    Text(
                      book.hasRating
                          ? '${book.durationLabel} • ★ ${book.rating.toStringAsFixed(1)}'
                          : book.durationLabel,
                      style: AppTypography.sans(size: 11.5, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
                onPressed: () => toggleFavoriteBook(ref, context, book),
                icon: Icon(
                  isFavorite ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: isFavorite ? AppColors.lavender : AppColors.textSecondary,
                ),
              ),
              IconButton.filled(
                tooltip: 'Écouter',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.lavender,
                  foregroundColor: AppColors.onAccent,
                ),
                onPressed: () => ref.read(audioControllerProvider.notifier).open(book),
                icon: const Icon(Icons.play_arrow_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

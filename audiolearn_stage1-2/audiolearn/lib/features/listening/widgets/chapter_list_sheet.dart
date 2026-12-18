import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../data/models/book_model.dart';
import '../providers/audio_controller.dart';

class ChapterListSheet extends ConsumerWidget {
  const ChapterListSheet({super.key, required this.book});
  final BookModel book;

  static Future<void> show(BuildContext context, BookModel book) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => ChapterListSheet(book: book),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(audioControllerProvider.select(
      (s) => s.book?.id == book.id ? book.chapterIndexAt(s.position) : -1,
    ));
    final maxHeight = MediaQuery.of(context).size.height * 0.7;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text('Chapitres', style: AppTypography.sectionTitle()),
            ),
            if (book.chapters.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 24),
                child: EmptyState(
                  icon: Icons.list_alt_rounded,
                  title: 'Aucun chapitre',
                  message: 'Ce contenu n’est pas découpé en chapitres.',
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: book.chapters.length,
                  itemBuilder: (_, i) {
                    final chapter = book.chapters[i];
                    final active = i == currentIndex;
                    return ListTile(
                      leading: CircleAvatar(
                        radius: 16,
                        backgroundColor:
                            active ? AppColors.lavender : AppColors.cardPrimary,
                        child: active
                            ? const Icon(Icons.graphic_eq_rounded, size: 18, color: AppColors.onAccent)
                            : Text('${i + 1}', style: AppTypography.sans(size: 12, weight: FontWeight.w700)),
                      ),
                      title: Text(
                        chapter.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.sans(
                          size: 14,
                          weight: active ? FontWeight.w800 : FontWeight.w600,
                          color: active ? AppColors.lavender : AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        formatClock(chapter.start),
                        style: AppTypography.sans(size: 12, color: AppColors.textMuted),
                      ),
                      onTap: () {
                        ref.read(audioControllerProvider.notifier).playChapter(book, i);
                        Navigator.of(context).pop();
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

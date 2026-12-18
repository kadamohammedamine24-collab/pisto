import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/book_list_tile.dart';
import '../../../core/widgets/state_widgets.dart';
import '../providers/book_providers.dart';

class BookListScreen extends ConsumerWidget {
  const BookListScreen({super.key, required this.filter});
  final BookListFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books = ref.watch(bookListProvider(filter));
    return Scaffold(
      appBar: AppBar(title: Text(filter.title)),
      body: books.when(
        loading: () => const LoadingIndicator(),
        error: (_, __) => ErrorView(
          message: 'Impossible de charger cette liste.',
          onRetry: () => ref.invalidate(booksProvider),
        ),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: filter == BookListFilter.favorites
                  ? Icons.favorite_border_rounded
                  : Icons.library_books_outlined,
              title: filter == BookListFilter.favorites
                  ? 'Aucun favori pour le moment'
                  : 'Aucun livre pour le moment',
              message: 'Aucun contenu ne correspond à cette sélection.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.l),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.s),
            itemBuilder: (_, i) => BookListTile(book: list[i]),
          );
        },
      ),
    );
  }
}

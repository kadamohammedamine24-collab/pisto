import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/book_model.dart';
import '../../../data/providers/auth_providers.dart';
import '../../../data/repositories/book_repository.dart';

enum BookListFilter {
  selection('selection', 'Sélection de la semaine'),
  flash('flash', 'Synthèse Flash'),
  commute('trajet', 'Trajet & Pause'),
  immersion('immersion', 'Immersion Totale'),
  favorites('favoris', 'Favoris');

  const BookListFilter(this.slug, this.title);
  final String slug;
  final String title;

  static BookListFilter? fromSlug(String? slug) {
    for (final f in BookListFilter.values) {
      if (f.slug == slug) return f;
    }
    return null;
  }

  /// Tranches de durée. « Trajet & Pause » couvre 15 min → < 1 h afin qu'aucun
  /// contenu entre 45 et 60 min ne soit exclu des trois cartes.
  bool matchesDuration(int seconds) {
    switch (this) {
      case BookListFilter.flash:
        return seconds < 15 * 60;
      case BookListFilter.commute:
        return seconds >= 15 * 60 && seconds < 60 * 60;
      case BookListFilter.immersion:
        return seconds >= 60 * 60;
      default:
        return true;
    }
  }
}

final booksProvider = StreamProvider<List<BookModel>>(
  (ref) => ref.watch(bookRepositoryProvider).watchBooks(),
);

/// Livres disposant d'une version audio.
final audioBooksProvider = Provider<AsyncValue<List<BookModel>>>(
  (ref) => ref.watch(booksProvider).whenData((l) => l.where((b) => b.hasAudio).toList()),
);

/// Sélection de la semaine : livres « featured », à défaut les plus récents.
final weeklySelectionProvider = Provider<AsyncValue<List<BookModel>>>((ref) {
  return ref.watch(audioBooksProvider).whenData((books) {
    final featured = books.where((b) => b.featured).toList();
    return featured.isNotEmpty ? featured : books.take(5).toList();
  });
});

final bookListProvider =
    Provider.family<AsyncValue<List<BookModel>>, BookListFilter>((ref, filter) {
  final favorites = ref.watch(favoriteIdsProvider);
  if (filter == BookListFilter.selection) return ref.watch(weeklySelectionProvider);
  return ref.watch(audioBooksProvider).whenData((books) {
    switch (filter) {
      case BookListFilter.favorites:
        return books.where((b) => favorites.contains(b.id)).toList();
      case BookListFilter.flash:
      case BookListFilter.commute:
      case BookListFilter.immersion:
        return books.where((b) => filter.matchesDuration(b.durationSeconds)).toList();
      case BookListFilter.selection:
        return books;
    }
  });
});

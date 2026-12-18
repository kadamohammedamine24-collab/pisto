import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/book_model.dart';
import '../../../data/providers/auth_providers.dart';
import '../../../data/repositories/user_repository.dart';

Future<void> toggleFavoriteBook(WidgetRef ref, BuildContext context, BookModel book) async {
  final uid = ref.read(uidProvider);
  if (uid == null) return;
  final wasFavorite = ref.read(favoriteIdsProvider).contains(book.id);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref.read(userRepositoryProvider).setFavorite(uid, book.id, !wasFavorite);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(wasFavorite ? 'Retiré des favoris' : 'Ajouté aux favoris'),
        duration: const Duration(seconds: 2),
      ));
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Impossible de mettre à jour vos favoris.')),
    );
  }
}

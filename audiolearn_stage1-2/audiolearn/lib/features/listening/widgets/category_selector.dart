import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/category_chip.dart';

enum ListeningCategory {
  all('Tout', Icons.apps_rounded),
  audiobooks('Livres Audio', Icons.headphones_rounded),
  courses('Cours Enregistrés', Icons.school_rounded),
  podcasts('Podcasts', Icons.podcasts_rounded),
  favorites('Favoris', Icons.favorite_rounded);

  const ListeningCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

final listeningCategoryProvider =
    StateProvider<ListeningCategory>((ref) => ListeningCategory.all);

class CategorySelector extends ConsumerWidget {
  const CategorySelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(listeningCategoryProvider);
    const items = ListeningCategory.values;
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => CategoryChip(
          label: items[i].label,
          icon: items[i].icon,
          selected: items[i] == selected,
          onTap: () => ref.read(listeningCategoryProvider.notifier).state = items[i],
        ),
      ),
    );
  }
}

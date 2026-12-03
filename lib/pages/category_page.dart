import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/calculators.dart';
import '../core/providers.dart';
import '../widgets/widgets.dart';

class CategoryPage extends ConsumerWidget {
  const CategoryPage({super.key, required this.categoryId});
  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBn = ref.watch(isBnProvider);
    final cat = categories.firstWhere((c) => c.id == categoryId,
        orElse: () => categories.first);
    final calcs = calculatorsForCategory(cat.id);
    final favorites = ref.watch(favoritesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(cat.title(isBn))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(cat.desc(isBn), style: TextStyle(color: Theme.of(context).hintColor)),
          const SizedBox(height: 16),
          for (final c in calcs)
            Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: Icon(categoryIcon(c.category), color: Theme.of(context).colorScheme.primary),
                title: Text(c.title(isBn)),
                subtitle: Text(c.formula(isBn), maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12)),
                trailing: IconButton(
                  icon: Icon(favorites.contains(c.id) ? Icons.star : Icons.star_border,
                      color: favorites.contains(c.id) ? Theme.of(context).colorScheme.primary : null),
                  onPressed: () =>
                      ref.read(favoritesProvider.notifier).toggle(c.id, ref.read(sharedPrefsProvider)),
                ),
                onTap: () => context.push('/calc/${c.id}'),
              ),
            ),
        ],
      ),
    );
  }
}

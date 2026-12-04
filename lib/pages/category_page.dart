import 'package:expressive_m3/expressive_m3.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/calculators.dart';
import '../core/localization.dart';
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
    final accent =
        categoryColor(cat.id, Theme.of(context).brightness == Brightness.dark);
    return Scaffold(
      appBar: AppBar(title: Text(cat.title(isBn))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          // Category banner: solid category tint (Editorial Ink — flat,
          // no gradient) with the category hue on the tile + border.
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: accent.withValues(alpha: 0.30)),
            ),
            child: Row(
              children: [
                CategoryIconTile(categoryId: cat.id, size: 60),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(cat.title(isBn),
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(cat.desc(isBn),
                          style: TextStyle(
                              color: Theme.of(context).hintColor,
                              fontSize: 13,
                              height: 1.4)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${calcs.length} ${tr('calculators', isBn)}',
                style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.bold, color: accent),
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (final c in calcs)
            PressableScale(
              child: Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  leading: CategoryIconTile(categoryId: c.category, size: 44),
                  title: Text(c.title(isBn),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(c.formula(isBn),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Star: at least a 48×48 tap target, 26dp icon.
                      // Favorited is a SOLID cobalt star; unfavorited is
                      // an outline star in onSurfaceVariant (same
                      // language as the Home tiles).
                      IconButton(
                        tooltip: isBn ? 'প্রিয়' : 'Favourite',
                        style: IconButton.styleFrom(
                            minimumSize: const Size(48, 48),
                            padding: EdgeInsets.zero),
                        icon: Icon(
                          favorites.contains(c.id)
                              ? Icons.star
                              : Icons.star_border,
                          size: 26,
                          color: favorites.contains(c.id)
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                        ),
                        onPressed: () {
                          final added = !favorites.contains(c.id);
                          ref.read(favoritesProvider.notifier).toggle(
                                c.id,
                                ref.read(sharedPrefsProvider),
                              );
                          showFavoriteSnackBar(context, isBn, added);
                        },
                      ),
                      Icon(Icons.chevron_right,
                          color: Theme.of(context).hintColor, size: 18),
                    ],
                  ),
                  onTap: () => context.push('/calc/${c.id}'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

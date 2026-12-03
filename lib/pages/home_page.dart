import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/calculators.dart';
import '../core/localization.dart';
import '../core/providers.dart';
import '../widgets/widgets.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isBn = ref.watch(isBnProvider);
    final prefs = ref.watch(sharedPrefsProvider);
    final favorites = ref.watch(favoritesProvider);
    final history = ref.watch(historyProvider);
    final themeMode = ref.watch(themeModeProvider);

    final q = _query.trim().toLowerCase();
    final searchResults = q.isEmpty
        ? <CalcDef>[]
        : allCalculators
            .where((c) =>
                c.titleBn.toLowerCase().contains(q) ||
                c.titleEn.toLowerCase().contains(q) ||
                c.id.contains(q))
            .toList();
    final favCalcs = allCalculators.where((c) => favorites.contains(c.id)).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.calculate, color: Colors.black, size: 22),
            ),
            const SizedBox(width: 10),
            const Text('TexCalc', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => ref.read(localeProvider.notifier).toggle(prefs),
            child: Text(isBn ? 'EN' : 'বাং', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          IconButton(
            tooltip: isBn ? 'থিম' : 'Theme',
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(prefs),
            icon: Icon(themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Hero
          Text(tr('heroTitle', isBn), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(tr('heroSubtitle', isBn), style: TextStyle(color: Theme.of(context).hintColor, fontSize: 14)),
          const SizedBox(height: 4),
          Text('🧵 ${tr('heroNote', isBn)}',
              style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 13)),
          const SizedBox(height: 16),
          // Search
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: tr('searchHint', isBn),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(() => _query = '')),
            ),
          ),
          const SizedBox(height: 16),
          if (q.isNotEmpty) ...[
            Text('${searchResults.length} ${tr('calculators', isBn)}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (searchResults.isEmpty)
              Text(tr('noResults', isBn))
            else
              for (final c in searchResults) _calcTile(context, ref, c, isBn),
            const SizedBox(height: 8),
          ],
          if (q.isEmpty) ...[
            if (favCalcs.isNotEmpty) ...[
              _sectionTitle(context, tr('favorites', isBn)),
              for (final c in favCalcs) _calcTile(context, ref, c, isBn),
              const SizedBox(height: 16),
            ],
            _sectionTitle(context, tr('categories', isBn)),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.15,
              ),
              itemCount: categories.length,
              itemBuilder: (context, i) {
                final cat = categories[i];
                final count = calculatorsForCategory(cat.id).length;
                return InkWell(
                  onTap: () => context.push('/category/${cat.id}'),
                  borderRadius: BorderRadius.circular(16),
                  child: Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                            child: Icon(categoryIcon(cat.id),
                                color: Theme.of(context).colorScheme.primary),
                          ),
                          const SizedBox(height: 10),
                          Text(cat.title(isBn), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 4),
                          Text(cat.desc(isBn),
                              maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor)),
                          const Spacer(),
                          Text('$count ${tr('calculators', isBn)}',
                              style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.primary)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _sectionTitle(context, tr('history', isBn))),
                if (history.isNotEmpty)
                  TextButton(
                    onPressed: () => ref.read(historyProvider.notifier).clear(prefs),
                    child: Text(tr('clear', isBn)),
                  ),
              ],
            ),
            if (history.isEmpty)
              Text(tr('noHistory', isBn), style: TextStyle(color: Theme.of(context).hintColor))
            else
              for (final h in history)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history),
                  title: Text(h.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(h.summary, maxLines: 1, overflow: TextOverflow.ellipsis),
                  onTap: () => context.push('/calc/${h.calcId}'),
                ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                'TexCalc • ${tr('version', isBn)}\n${tr('author', isBn)}',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      );

  Widget _calcTile(BuildContext context, WidgetRef ref, CalcDef c, bool isBn) {
    final isFav = ref.watch(favoritesProvider).contains(c.id);
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(categoryIcon(c.category), color: Theme.of(context).colorScheme.primary),
        title: Text(c.title(isBn)),
        subtitle: Text(categories.firstWhere((k) => k.id == c.category).title(isBn)),
        trailing: IconButton(
          icon: Icon(isFav ? Icons.star : Icons.star_border,
              color: isFav ? Theme.of(context).colorScheme.primary : null),
          onPressed: () =>
              ref.read(favoritesProvider.notifier).toggle(c.id, ref.read(sharedPrefsProvider)),
        ),
        onTap: () => context.push('/calc/${c.id}'),
      ),
    );
  }
}

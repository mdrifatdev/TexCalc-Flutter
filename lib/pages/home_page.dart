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
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [texAccent, texAccentDeep],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: texAccent.withValues(alpha: 0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.calculate, color: Colors.black, size: 22),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TexCalc', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                Text(
                  tr('appTagline', isBn),
                  style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 4),
            decoration: BoxDecoration(
              border: Border.all(color: scheme.primary.withValues(alpha: 0.4)),
              borderRadius: BorderRadius.circular(20),
            ),
            child: TextButton(
              onPressed: () => ref.read(localeProvider.notifier).toggle(prefs),
              style: TextButton.styleFrom(
                minimumSize: const Size(44, 34),
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              child: Text(isBn ? 'EN' : 'বাং',
                  style: TextStyle(fontWeight: FontWeight.bold, color: scheme.primary)),
            ),
          ),
          IconButton(
            tooltip: isBn ? 'থিম' : 'Theme',
            style: IconButton.styleFrom(
              backgroundColor: scheme.primary.withValues(alpha: 0.10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(prefs),
            icon: Icon(
              themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
              color: scheme.primary,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          // Premium gradient hero card with stats.
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFBBF24), texAccent, texAccentDeep],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: texAccent.withValues(alpha: isDark ? 0.35 : 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('heroTitle', isBn),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tr('heroSubtitle', isBn),
                  style: const TextStyle(fontSize: 13.5, color: Colors.black87, height: 1.4),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _heroStat('${allCalculators.length}', tr('calculators', isBn)),
                    const SizedBox(width: 8),
                    _heroStat('${categories.length}', tr('categories', isBn)),
                    const SizedBox(width: 8),
                    _heroStat('🧵', isBn ? 'অফলাইন' : 'Offline'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '🧵 ${tr('heroNote', isBn)}',
            style: TextStyle(color: scheme.primary, fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          // Polished search.
          TextField(
            onChanged: (v) => setState(() => _query = v),
            style: const TextStyle(fontSize: 16),
            decoration: InputDecoration(
              hintText: tr('searchHint', isBn),
              prefixIcon: Icon(Icons.search, color: scheme.primary),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(() => _query = '')),
            ),
          ),
          const SizedBox(height: 20),
          if (q.isNotEmpty) ...[
            Text('${searchResults.length} ${tr('calculators', isBn)}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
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
              const SizedBox(height: 20),
            ],
            _sectionTitle(context, tr('categories', isBn)),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.05,
              ),
              itemCount: categories.length,
              itemBuilder: (context, i) {
                final cat = categories[i];
                final count = calculatorsForCategory(cat.id).length;
                final accent = categoryColor(cat.id);
                return InkWell(
                  onTap: () => context.push('/category/${cat.id}'),
                  borderRadius: BorderRadius.circular(20),
                  child: Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CategoryIconTile(categoryId: cat.id, size: 46),
                              const Spacer(),
                              Icon(Icons.chevron_right,
                                  color: Theme.of(context).hintColor, size: 20),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(cat.title(isBn),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text(cat.desc(isBn),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor, height: 1.35)),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '$count ${tr('calculators', isBn)}',
                              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: accent),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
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
                Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.history, size: 18, color: scheme.primary),
                    ),
                    title: Text(h.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(h.summary, maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: Icon(Icons.chevron_right,
                        color: Theme.of(context).hintColor, size: 18),
                    onTap: () => context.push('/calc/${h.calcId}'),
                  ),
                ),
            const SizedBox(height: 24),
            const Divider(height: 1),
            const SizedBox(height: 16),
            Center(
              child: Text(
                'TexCalc • ${tr('version', isBn)}\n${tr('author', isBn)}',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor, height: 1.5),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _heroStat(String value, String label) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(value,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
              const SizedBox(height: 2),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: Colors.black87, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );

  Widget _sectionTitle(BuildContext context, String title) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Container(
              width: 28,
              height: 3,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      );

  Widget _calcTile(BuildContext context, WidgetRef ref, CalcDef c, bool isBn) {
    final isFav = ref.watch(favoritesProvider).contains(c.id);
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: CategoryIconTile(categoryId: c.category, size: 44),
        title: Text(c.title(isBn), style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(categories.firstWhere((k) => k.id == c.category).title(isBn)),
        trailing: IconButton(
          icon: Icon(isFav ? Icons.star : Icons.star_border, color: isFav ? texAccent : null),
          onPressed: () =>
              ref.read(favoritesProvider.notifier).toggle(c.id, ref.read(sharedPrefsProvider)),
        ),
        onTap: () => context.push('/calc/${c.id}'),
      ),
    );
  }
}

import 'package:expressive_m3/expressive_m3.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/calculators.dart';
import '../core/localization.dart';
import '../core/providers.dart';
import '../widgets/widgets.dart';

/// Home shell: floating rounded white bottom NavigationBar (Home / Search /
/// Favorites / History) with the selected tab index held here. Category and
/// calculator pages stay pushed routes via go_router on top of this shell.
/// Language/theme controls stay in the AppBar; the Home tab keeps its hero
/// and category grid, the Search tab is a dedicated live-search page.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isBn = ref.watch(isBnProvider);
    final prefs = ref.watch(sharedPrefsProvider);
    final themeMode = ref.watch(themeModeProvider);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // Content scrolls underneath the floating nav dock.
      extendBody: true,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                // Solid cobalt logo tile (Editorial Ink), white icon.
                color: isDark ? texCobalt : texCobaltLight,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: (isDark ? texCobalt : texCobaltLight)
                        .withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.calculate, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('TexCalc',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                  Text(
                    tr('appTagline', isBn),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).hintColor,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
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
                minimumSize: const Size(48, 36),
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              child: Text(isBn ? 'EN' : 'বাং',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: scheme.primary)),
            ),
          ),
          IconButton(
            tooltip: isBn ? 'থিম' : 'Theme',
            style: IconButton.styleFrom(
              backgroundColor: scheme.primary.withValues(alpha: 0.10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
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
      body: IndexedStack(
        index: _tabIndex,
        children: [
          // Home gets a tab-switch callback for its quick-access cards.
          _HomeTab(onSelectTab: (i) => setState(() => _tabIndex = i)),
          const _SearchTab(),
          const _FavoritesTab(),
          const _HistoryTab(),
        ],
      ),
      // Floating pill nav dock: white (#FFFFFF) in BOTH themes, 16dp side
      // and bottom margins, fully rounded, soft shadow. Dark ink icons and
      // labels keep it readable on white; the selected item gets the
      // cobalt pill indicator. The local NavigationBarTheme override is
      // deliberate — the global theme's dark-mode icon/label colours
      // (light cobalt on ink) would be unreadable on a white dock.
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
                color: Colors.black.withValues(alpha: 0.06), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.20),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: NavigationBarTheme(
              data: NavigationBarThemeData(
                backgroundColor: Colors.white,
                elevation: 0,
                indicatorColor: const Color(0xFFDBEAFE),
                iconTheme: WidgetStateProperty.resolveWith(
                    (states) => IconThemeData(
                          color: states.contains(WidgetState.selected)
                              ? texCobaltLight
                              : const Color(0xFF4B5563),
                          size: 24,
                        )),
                labelTextStyle: WidgetStateProperty.resolveWith(
                    (states) => TextStyle(
                          fontSize: 12,
                          fontWeight: states.contains(WidgetState.selected)
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: states.contains(WidgetState.selected)
                              ? texCobaltLight
                              : const Color(0xFF4B5563),
                        )),
              ),
              child: NavigationBar(
                backgroundColor: Colors.white,
                elevation: 0,
                selectedIndex: _tabIndex,
                onDestinationSelected: (i) => setState(() => _tabIndex = i),
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.home_outlined),
                    selectedIcon: const Icon(Icons.home),
                    label: tr('home', isBn),
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.search_outlined),
                    selectedIcon: const Icon(Icons.search),
                    label: tr('search', isBn),
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.star_border),
                    selectedIcon: const Icon(Icons.star),
                    label: tr('tabFavorites', isBn),
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.history_outlined),
                    selectedIcon: const Icon(Icons.history),
                    label: tr('tabHistory', isBn),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Home tab: minimal dashboard + compact category grid ────────────────────
// Restrained header (greeting + one-line subtitle, no heavy hero), a flat
// stat strip, compact search, quick-access cards for Favorites/History
// (live counts, tap switches tab), and the 12 categories as a compact grid
// (3 columns on phones, 4 on wide screens). Tiles keep the Editorial Ink
// solid tints (hue at 14% alpha, no gradients); titles are always onSurface.
// Spacing follows the 8pt grid via ExpressiveSpacing; shapes use the
// expressive radius scale (xxl 28 / pill); tiles enter with a staggered
// rise on ExpressiveMotion (500ms total); opening a category uses the
// theme's shared-axis route transition.
class _HomeTab extends ConsumerStatefulWidget {
  const _HomeTab({required this.onSelectTab});
  final void Function(int index) onSelectTab;
  @override
  ConsumerState<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<_HomeTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isBn = ref.watch(isBnProvider);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final favorites = ref.watch(favoritesProvider);
    final history = ref.watch(historyProvider);
    final emphasized = Theme.of(context).extension<EmphasizedTextTheme>();

    final q = _query.trim().toLowerCase();
    // Shared with the Search tab — same matching, same results.
    final searchResults = searchCalculators(_query);

    return ListView(
      // Bottom padding clears the floating nav dock.
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
      children: [
        // Dashboard header: greeting + subtitle, one entrance animation.
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: ExpressiveMotion.entrance,
          curve: Curves.easeOutCubic,
          builder: (context, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, (1 - t) * 16),
              child: child,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: ExpressiveSpacing.sm),
              Text(
                tr('dashboardGreeting', isBn),
                style: (emphasized?.headlineSmall ??
                        const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w700))
                    .copyWith(height: 1.25),
              ),
              const SizedBox(height: ExpressiveSpacing.xs),
              Text(
                tr('dashboardSubtitle', isBn),
                style: TextStyle(
                    fontSize: 14,
                    color: scheme.onSurfaceVariant,
                    height: 1.4),
              ),
              const SizedBox(height: ExpressiveSpacing.lg),
              // Flat stat strip: live counts, no gradient, no card chrome.
              Row(
                children: [
                  _statChip(
                      Icons.calculate,
                      '${allCalculators.length} ${tr('calculators', isBn)}',
                      scheme),
                  const SizedBox(width: ExpressiveSpacing.sm),
                  _statChip(
                      Icons.category,
                      '${categories.length} ${tr('categories', isBn)}',
                      scheme),
                  const SizedBox(width: ExpressiveSpacing.sm),
                  _statChip(Icons.wifi_off, tr('offline', isBn), scheme),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: ExpressiveSpacing.lg),
        // Compact search field with clear (X) affordance.
        TextField(
          key: const ValueKey('homeSearchField'),
          onChanged: (v) => setState(() => _query = v),
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: tr('searchHint', isBn),
            prefixIcon: Icon(Icons.search, color: scheme.primary),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: isBn ? 'মুছুন' : 'Clear',
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() => _query = ''),
                  ),
          ),
        ),
        const SizedBox(height: ExpressiveSpacing.lg),
        if (q.isNotEmpty) ...[
          if (searchResults.isEmpty)
            EmptyState(
              icon: Icons.search_off,
              title: tr('noResults', isBn),
              subtitle: tr('searchHint', isBn),
            )
          else ...[
            Text('${searchResults.length} ${tr('calculators', isBn)}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: ExpressiveSpacing.lg),
            for (final c in searchResults) _calcTile(context, ref, c, isBn),
          ],
        ],
        if (q.isEmpty) ...[
          // Quick access: Favorites / History counts, tap switches tab.
          Row(
            children: [
              Expanded(
                child: _quickCard(
                  icon: Icons.star,
                  accent: texVermilion,
                  label: tr('tabFavorites', isBn),
                  count: favorites.length,
                  onTap: () => widget.onSelectTab(2),
                ),
              ),
              const SizedBox(width: ExpressiveSpacing.sm),
              Expanded(
                child: _quickCard(
                  icon: Icons.history,
                  accent: scheme.primary,
                  label: tr('tabHistory', isBn),
                  count: history.length,
                  onTap: () => widget.onSelectTab(3),
                ),
              ),
            ],
          ),
          const SizedBox(height: ExpressiveSpacing.xl),
          _sectionTitle(context, tr('categories', isBn)),
          LayoutBuilder(
            builder: (context, constraints) {
              // Compact grid: 3 columns on phones, 4 on wide screens.
              final wide = constraints.maxWidth > 600;
              final cols = wide ? 4 : 3;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: ExpressiveSpacing.sm,
                  mainAxisSpacing: ExpressiveSpacing.sm,
                  childAspectRatio: wide ? 1.3 : 0.8,
                ),
                itemCount: categories.length,
                itemBuilder: (context, i) {
                  final cat = categories[i];
                  final count = calculatorsForCategory(cat.id).length;
                  final accent = categoryColor(cat.id, isDark);
                  // Compact tile: small solid-tint glyph, short title in
                  // onSurface, count in the category hue. Spring press
                  // via PressableScale; staggered rise on entrance.
                  return _StaggeredRise(
                    index: i,
                    child: PressableScale(
                      child: Card(
                        elevation: 0,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => context.push('/category/${cat.id}'),
                          borderRadius: BorderRadius.circular(
                              ExpressiveRadius.xxl),
                          child: Padding(
                            padding: const EdgeInsets.all(
                                ExpressiveSpacing.md),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CategoryIconTile(
                                    categoryId: cat.id, size: 44),
                                const SizedBox(
                                    height: ExpressiveSpacing.sm),
                                Text(
                                  cat.title(isBn),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    height: 1.3,
                                    color: scheme.onSurface,
                                  ),
                                ),
                                const SizedBox(
                                    height: ExpressiveSpacing.xs),
                                Text(
                                  '$count ${tr('calculators', isBn)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: ExpressiveSpacing.xl),
          const Divider(height: 1),
          const SizedBox(height: ExpressiveSpacing.lg),
          Center(
            child: Text(
              'TexCalc • ${tr('version', isBn)}\n${tr('author', isBn)}',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).hintColor,
                  height: 1.5),
            ),
          ),
        ],
      ],
    );
  }
}

/// Flat stat pill for the dashboard header strip (icon + live count text).
Widget _statChip(IconData icon, String label, ColorScheme scheme) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
            vertical: 10, horizontal: ExpressiveSpacing.sm),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: scheme.primary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );

/// Quick-access card: tinted icon, short label, live count pill. Tap
/// switches to the matching tab (Favorites = 2, History = 3).
Widget _quickCard({
  required IconData icon,
  required Color accent,
  required String label,
  required int count,
  required VoidCallback onTap,
}) =>
    PressableScale(
      child: Card(
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(ExpressiveRadius.xxl),
          child: Padding(
            padding: const EdgeInsets.all(ExpressiveSpacing.lg),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: accent, size: 22),
                ),
                const SizedBox(width: ExpressiveSpacing.md),
                Expanded(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14)),
                ),
                const SizedBox(width: ExpressiveSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text('$count',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: accent)),
                ),
              ],
            ),
          ),
        ),
      ),
    );

/// Staggered rise-in for grid tiles: each tile fades + rises 12dp.
/// 25ms stagger per index over a 500ms entrance, so the whole grid
/// settles in ~500ms (motion-system rule) on the shared emphasized
/// decelerate curve.
class _StaggeredRise extends StatelessWidget {
  const _StaggeredRise({required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final start = (index * 0.04).clamp(0.0, 0.44);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Interval(start, 1.0, curve: ExpressiveMotion.enter),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 12),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

// ─── Search tab: dedicated live search over all 63 calculators ──────────
// Same matching as the Home search field (shared searchCalculators), same
// clear (X) affordance and guided no-results EmptyState. Tapping a result
// opens that calculator; the field keeps its query while the tab is alive
// (IndexedStack), so switching tabs does not lose the search.
class _SearchTab extends ConsumerStatefulWidget {
  const _SearchTab();
  @override
  ConsumerState<_SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends ConsumerState<_SearchTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isBn = ref.watch(isBnProvider);
    final scheme = Theme.of(context).colorScheme;

    final q = _query.trim().toLowerCase();
    final searchResults = searchCalculators(_query);

    return ListView(
      // Bottom padding clears the floating nav dock.
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
      children: [
        _sectionTitle(context, tr('search', isBn)),
        TextField(
          key: const ValueKey('searchTabField'),
          onChanged: (v) => setState(() => _query = v),
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: tr('searchHint', isBn),
            prefixIcon: Icon(Icons.search, color: scheme.primary),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: isBn ? 'মুছুন' : 'Clear',
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() => _query = ''),
                  ),
          ),
        ),
        const SizedBox(height: 24),
        if (q.isEmpty)
          EmptyState(
            icon: Icons.search,
            title: tr('search', isBn),
            subtitle: tr('searchStart', isBn),
          )
        else if (searchResults.isEmpty)
          EmptyState(
            icon: Icons.search_off,
            title: tr('noResults', isBn),
            subtitle: tr('searchHint', isBn),
          )
        else ...[
          Text('${searchResults.length} ${tr('calculators', isBn)}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          for (final c in searchResults) _calcTile(context, ref, c, isBn),
        ],
      ],
    );
  }
}

// ─── Favorites tab ──────────────────────────────────────────────────────────
class _FavoritesTab extends ConsumerWidget {
  const _FavoritesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBn = ref.watch(isBnProvider);
    final favorites = ref.watch(favoritesProvider);
    final favCalcs =
        allCalculators.where((c) => favorites.contains(c.id)).toList();

    return ListView(
      // Bottom padding clears the floating nav dock.
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
      children: [
        _sectionTitle(context, tr('favorites', isBn)),
        if (favCalcs.isEmpty)
          EmptyState(
            icon: Icons.star_border,
            title: tr('noFavorites', isBn),
          )
        else
          for (final c in favCalcs) _calcTile(context, ref, c, isBn),
      ],
    );
  }
}

// ─── History tab ────────────────────────────────────────────────────────────
class _HistoryTab extends ConsumerWidget {
  const _HistoryTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBn = ref.watch(isBnProvider);
    final prefs = ref.watch(sharedPrefsProvider);
    final history = ref.watch(historyProvider);

    return ListView(
      // Bottom padding clears the floating nav dock.
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
      children: [
        Row(
          children: [
            Expanded(child: _sectionTitle(context, tr('history', isBn))),
            if (history.isNotEmpty)
              TextButton(
                onPressed: () =>
                    ref.read(historyProvider.notifier).clear(prefs),
                child: Text(tr('clear', isBn)),
              ),
          ],
        ),
        if (history.isEmpty)
          EmptyState(
            icon: Icons.history_outlined,
            title: tr('noHistory', isBn),
          )
        else
          for (var i = 0; i < history.length; i++)
            _historyTile(context, ref, history[i], i, isBn),
      ],
    );
  }
}

// ─── Shared rows ────────────────────────────────────────────────────────────
Widget _sectionTitle(BuildContext context, String title) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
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
  return PressableScale(
    child: Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: CategoryIconTile(categoryId: c.category, size: 44),
        title: Text(c.title(isBn),
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle:
            Text(categories.firstWhere((k) => k.id == c.category).title(isBn)),
        trailing: IconButton(
          tooltip: isBn ? 'প্রিয়' : 'Favourite',
          icon: Icon(isFav ? Icons.star : Icons.star_border,
              color: isFav ? texVermilion : null),
          onPressed: () {
            ref
                .read(favoritesProvider.notifier)
                .toggle(c.id, ref.read(sharedPrefsProvider));
            showFavoriteSnackBar(context, isBn, !isFav);
          },
        ),
        onTap: () => context.push('/calc/${c.id}'),
      ),
    ),
  );
}

Widget _historyTile(
    BuildContext context, WidgetRef ref, HistoryEntry h, int index, bool isBn) {
  final scheme = Theme.of(context).colorScheme;
  return PressableScale(
    child: Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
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
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: isBn ? 'সরান' : 'Remove',
              icon: const Icon(Icons.delete_outline, size: 20),
              onPressed: () => ref
                  .read(historyProvider.notifier)
                  .removeAt(index, ref.read(sharedPrefsProvider)),
            ),
            Icon(Icons.chevron_right,
                color: Theme.of(context).hintColor, size: 18),
          ],
        ),
        onTap: () => context.push('/calc/${h.calcId}'),
      ),
    ),
  );
}


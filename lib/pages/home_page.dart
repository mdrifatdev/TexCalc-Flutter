import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:expressive_m3/expressive_m3.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/calculators.dart';
import '../core/feedback.dart';
import '../core/knowledge_base.dart';
import '../core/localization.dart';
import '../core/providers.dart';
import '../widgets/widgets.dart';

/// Home type scale — ONE system for Bangla + English (Sora renders Latin,
/// Bangla falls back to the system Bengali font):
///   app title    titleLarge 20 w700            (AppBar 'TexCalc')
///   tagline      13 w700 onSurface
///   greeting     headlineSmall (Emphasized) 22 w700
///   subtitle     bodyMedium 14 onSurfaceVariant
///   section      titleLarge 20 w700 + cobalt underline accent
///   chip label   labelMedium 12 w700
///   grid title   13 w700 onSurface
///   grid count   labelSmall 11 w700 in the category hue
///   nav label    13 w700 selected / w400 unselected
///   footer       bodySmall 12 hintColor
///
/// Bottom padding is MEASURED from the real floating dock (GlobalKey on
/// the SafeArea + post-frame measure) AND floored by the live system
/// inset: padding = max(measured dock, 80 bar + 16 margin + system
/// bottom inset) + 20dp clearance, so the last grid row never hides under
/// the dock — on gesture-nav AND 3-button-nav devices. The v1.0.15 fix
/// (measured + 24dp) still failed on a 3-button phone because the first
/// measurement can land before Android delivers the real inset, and this
/// state never depended on MediaQuery, so no re-measure ever fired: the
/// padding stayed stale-small while the dock grew. The MediaQuery floor
/// in build() (which rebuilds when insets change) plus a
/// WidgetsBindingObserver re-measure on didChangeMetrics make the padding
/// reactive. Fallback 144dp (80 bar + 16 margin + ~24 inset + 24
/// clearance) until the first measure lands.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with WidgetsBindingObserver {
  int _tabIndex = 0;

  /// Measured height of the floating dock (bar + margins + safe-area
  /// inset). Falls back to 120dp (80 bar + 16 margin + ~24 inset) until
  /// the first post-frame measure.
  final _dockKey = GlobalKey();
  double _dockHeight = 120;

  /// Content clearance below the dock: the larger of the measured dock
  /// and the dock geometry computed from the live system inset, plus
  /// 20dp clearance (the user's prescription: nav height + 16–20px).
  double _bottomPadding(BuildContext context) {
    final systemBottom = MediaQuery.paddingOf(context).bottom;
    final dockGeometry = 80.0 + 16.0 + systemBottom;
    return math.max(_dockHeight, dockGeometry) + 20;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureDock());
    // One-time offline message (first launch only): the app works
    // without internet — a big advantage on the factory floor, where the
    // network is weak. Shown once, then never again.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final prefs = ref.read(sharedPrefsProvider);
      if (prefs.getBool('texcalc-offline-seen') == true) return;
      await prefs.setBool('texcalc-offline-seen', true);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('offlineMsg', ref.read(isBnProvider))),
          duration: const Duration(seconds: 5),
        ),
      );
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    // Orientation / system-nav changes alter the dock's real height —
    // re-measure after the frame settles.
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureDock());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureDock());
  }

  void _measureDock() {
    final h = _dockKey.currentContext?.size?.height;
    if (h != null && h != _dockHeight && mounted) {
      setState(() => _dockHeight = h);
    }
  }

  /// Shared 48×48 tonal container for the AppBar action — a single ⋮ menu
  /// button (round 3: three buttons — language, theme, menu — ate the
  /// space and truncated the subtitle, so dark mode + language live
  /// INSIDE the menu now and only the ⋮ stays outside).
  Widget _tonalAction({required Widget child}) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 48,
      height: 48,
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBn = ref.watch(isBnProvider);
    final prefs = ref.watch(sharedPrefsProvider);
    final themeMode = ref.watch(themeModeProvider);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // MediaQuery.paddingOf registers this state as a MediaQuery dependent,
    // so the padding recomputes (and rebuilds) when the system inset
    // changes — the missing piece in v1.0.15.
    final bottomPadding = _bottomPadding(context);
    final bg = Theme.of(context).scaffoldBackgroundColor;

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
                  // Tagline at 13 w700 onSurface — bigger, bolder, higher
                  // contrast (was 12 w600 onSurfaceVariant, too faint).
                  // FittedBox (scaleDown): the short "টেক্সটাইল
                  // ক্যালকুলেটর" fits a real phone at full 13px, but the
                  // tagline can NEVER truncate — on very narrow screens
                  // (or wide fallback fonts) it scales down slightly
                  // instead of ellipsising. Same pattern as the stat chip.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      tr('appTagline', isBn),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // ONE button outside: the ⋮ menu. Language (বাংলা/English),
          // dark mode and feedback all live inside it, so the subtitle
          // ("টেক্সটাইল ইঞ্জিনিয়ারিং ক্যালকুলেটর") has room to breathe.
          _tonalAction(
            child: PopupMenuButton<String>(
              tooltip: tr('menu', isBn),
              icon: Icon(Icons.more_vert, color: scheme.primary, size: 22),
              style: IconButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onSelected: (value) {
                if (value == 'lang-bn') {
                  ref
                      .read(localeProvider.notifier)
                      .setLocale(const Locale('bn'), prefs);
                } else if (value == 'lang-en') {
                  ref
                      .read(localeProvider.notifier)
                      .setLocale(const Locale('en'), prefs);
                } else if (value == 'theme') {
                  ref.read(themeModeProvider.notifier).toggle(prefs);
                } else if (value == 'feedback') {
                  openFeedback(context, isBn: isBn);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  value: 'lang-bn',
                  child: _menuRow(
                    icon: Icons.language,
                    label: 'বাংলা',
                    checked: isBn,
                    scheme: scheme,
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'lang-en',
                  child: _menuRow(
                    icon: Icons.language,
                    label: 'English',
                    checked: !isBn,
                    scheme: scheme,
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'theme',
                  child: _menuRow(
                    icon: themeMode == ThemeMode.dark
                        ? Icons.light_mode
                        : Icons.dark_mode,
                    label: tr('darkMode', isBn),
                    checked: themeMode == ThemeMode.dark,
                    scheme: scheme,
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'feedback',
                  child: _menuRow(
                    icon: Icons.feedback_outlined,
                    label: tr('feedback', isBn),
                    checked: false,
                    scheme: scheme,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          IndexedStack(
            index: _tabIndex,
            children: [
              _HomeTab(bottomPadding: bottomPadding),
              _FavoritesTab(bottomPadding: bottomPadding),
              _HistoryTab(bottomPadding: bottomPadding),
              _SearchTab(
                  bottomPadding: bottomPadding, isActive: _tabIndex == 3),
            ],
          ),
          // Real blur behind the floating dock (round 4): the round-3
          // fade scrim alone still let scrolling content (e.g. the
          // "বিভাগসমূহ" heading half-hidden below the nav) distract, so
          // a BackdropFilter blurs the list in the bottom 150dp as well.
          // The dock itself is slightly translucent white (0.85) so the
          // frosted effect shows through it. IgnorePointer so taps pass
          // through; the scrim below paints the fade on top of the blur.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 150,
            child: IgnorePointer(
              child: ClipRect(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    key: const ValueKey('dockBlur'),
                    color: Colors.transparent,
                  ),
                ),
              ),
            ),
          ),
          // Bottom fade scrim behind the floating dock (round 3): content
          // scrolling under the dock fades into the scaffold background
          // instead of clashing with the white pill (e.g. the "কনভার্টার"
          // card half-hidden behind the nav). IgnorePointer so taps pass
          // through; the opaque dock itself paints above this.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 150,
            child: IgnorePointer(
              child: Container(
                key: const ValueKey('dockScrim'),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      bg.withValues(alpha: 0),
                      bg.withValues(alpha: 0.85),
                      bg,
                    ],
                    stops: const [0.0, 0.6, 1.0],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      // Floating pill nav dock: white in BOTH themes, 16dp side and
      // bottom margins, fully rounded, soft shadow. Round 4: slightly
      // translucent white (0.85) so the BackdropFilter blur behind it
      // shows through as frosted glass — the solid white pill hid the
      // blur entirely. Dark ink icons and labels keep it readable on
      // white; the selected item gets the cobalt pill indicator. The
      // local NavigationBarTheme override is deliberate — the global
      // theme's dark-mode icon/label colours (light cobalt on ink) would
      // be unreadable on a white dock.
      // The GlobalKey measures the dock's real height (bar + margins +
      // safe-area inset) so the tabs can pad their content clear of it.
      // Responsive: on tablets the dock caps at 520dp and centres —
      // a full-width bar at 768dp+ looked like a desktop toolbar, not
      // a floating pill. Phones are unaffected (viewport < 520dp).
      // A Row (not Center) does the centring: Center expands to fill
      // the height the Scaffold offers the bottom bar, which broke
      // the _dockKey height measurement (dock read ~844dp tall and
      // the list's bottom padding blew out to 864dp). A Row sizes its
      // height to its child, so the dock stays ~98dp tall.
      bottomNavigationBar: SafeArea(
        key: _dockKey,
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Flexible bounds the pill to the Row's width: a bare
            // ConstrainedBox inside a Row gets unbounded width and
            // takes its full 520dp even on a 320dp phone (200px
            // overflow). With Flexible it caps at min(viewport, 520).
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.85),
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
                backgroundColor: Colors.white.withValues(alpha: 0.85),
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
                          fontSize: 13,
                          fontWeight: states.contains(WidgetState.selected)
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: states.contains(WidgetState.selected)
                              ? texCobaltLight
                              : const Color(0xFF4B5563),
                        )),
              ),
              child: NavigationBar(
                backgroundColor: Colors.white.withValues(alpha: 0.85),
                elevation: 0,
                selectedIndex: _tabIndex,
                onDestinationSelected: (i) => setState(() => _tabIndex = i),
                // Tab order (round 4): Home, Favorites, History, Search
                // — the user opens Favorites/History far more than Search,
                // so Search moves to the last slot. The IndexedStack
                // children above follow the same order, and the Search
                // tab's autofocus keys off index 3.
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.home_outlined),
                    selectedIcon: const Icon(Icons.home),
                    label: tr('home', isBn),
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
                  NavigationDestination(
                    icon: const Icon(Icons.search_outlined),
                    selectedIcon: const Icon(Icons.search),
                    label: tr('search', isBn),
                  ),
                ],
              ),
            ),
          ),
        ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One row of the AppBar ⋮ menu: leading icon, label, and a check mark
/// when the option is the current one (language / dark mode). The empty
/// SizedBox keeps unchecked rows aligned with checked ones.
Widget _menuRow({
  required IconData icon,
  required String label,
  required bool checked,
  required ColorScheme scheme,
}) {
  return Row(
    children: [
      Icon(icon, size: 20, color: scheme.onSurface),
      const SizedBox(width: 12),
      // Expanded + ellipsis: at 2.0x text scale the Bangla labels
      // ('ফিডব্যাক দিন' ≈ 250px) overflow the 280dp-capped menu by
      // 47px. The label shows fully at 1.0x and is cut, never crashed,
      // at large scales; the check stays flush right.
      Expanded(
        child: Text(
          label,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      if (checked)
        Icon(Icons.check, size: 18, color: scheme.primary)
      else
        const SizedBox(width: 18),
    ],
  );
}

// ─── Home tab: minimal dashboard + compact category grid ────────────────────
// Restrained header (greeting + one-line subtitle, 24dp gap above the
// greeting, no heavy hero), a flat stat strip (one row: the "৬৭
// ক্যালকুলেটর" chip at its natural width + a compact green "অফলাইন"
// badge beside it; the "১২ বিভাগসমূহ" chip was dropped in round 3 — the
// categories are visible just below),
// compact search with a category filter, a Popular calculators section
// (recently used first, curated fallback so it is never empty) with a
// "সব দেখুন" link beside its heading that scrolls to the categories, and
// the 12 categories as a compact grid (3 columns on phones, 4 on wide
// screens, 12dp gutters, 56dp solid-tint glyphs).
// Tiles keep the Editorial Ink solid tints (harmonized hue family at 14%
// alpha, no gradients); titles are always onSurface, counts in the
// category hue (WCAG AA verified). Spacing follows the 8pt grid via
// ExpressiveSpacing; shapes use the expressive radius scale (xxl 28 /
// pill); tiles enter with a staggered rise on ExpressiveMotion (500ms
// total); opening a category uses the theme's shared-axis route
// transition. Bottom padding clears the floating dock: max(measured dock,
// 80 bar + 16 margin + live system inset) + 20dp, reactive to inset
// changes (see HomePage._bottomPadding).
class _HomeTab extends ConsumerStatefulWidget {
  const _HomeTab({required this.bottomPadding});
  final double bottomPadding;
  @override
  ConsumerState<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<_HomeTab> {
  String _query = '';
  String? _filterCategory;
  final _queryController = TextEditingController();
  final _scrollController = ScrollController();
  final _categoriesKey = GlobalKey();

  /// "সব দেখুন" scrolls the Home list down to the "বিভাগসমূহ" section.
  void _scrollToCategories() {
    final ctx = _categoriesKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _queryController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isBn = ref.watch(isBnProvider);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final history = ref.watch(historyProvider);
    final emphasized = Theme.of(context).extension<EmphasizedTextTheme>();

    final q = _query.trim().toLowerCase();
    // Shared with the Search tab — same matching, same results. The
    // category filter applies too; with an empty query it lists the
    // whole filtered category.
    final searchResults =
        searchCalculators(_query, categoryId: _filterCategory);
    final showResults = q.isNotEmpty || _filterCategory != null;
    final popular =
        popularCalculators(history.map((h) => h.calcId).toList());

    return ListView(
      controller: _scrollController,
      // 24dp gap above the greeting (16dp + 8dp more — the greeting sat
      // too close to the AppBar); bottom padding is the measured dock
      // height floored by the live system inset + 20dp clearance, so the
      // last row never hides under it.
      padding: EdgeInsets.fromLTRB(
          responsiveHPad(context), 24, responsiveHPad(context), widget.bottomPadding),
      children: [
        // Dashboard header: greeting + subtitle, one entrance animation.
        // Tightened: 22px greeting and md gaps so Popular sits closer.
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
              Text(
                tr('dashboardGreeting', isBn),
                style: (emphasized?.headlineSmall ??
                        const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w700))
                    .copyWith(height: 1.25, fontSize: 22),
              ),
              const SizedBox(height: ExpressiveSpacing.xs),
              Text(
                tr('dashboardSubtitle', isBn),
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: ExpressiveSpacing.md),
              // Flat stat strip, ONE row (round 4): the "৬৭ ক্যালকুলেটর"
              // chip at its natural width plus the compact "অফলাইন"
              // badge beside it, so the Popular section moves up. The
              // full "অফলাইনে কাজ করে" badge (≈201dp) could never share
              // a row with the chip (≈210dp) on a 360dp phone (418dp vs
              // 328dp) — the badge is shortened to "অফলাইন"/"Offline"
              // with its green check, ≈95dp, so chip + 8dp gap + badge
              // ≈ 290dp fits. The chip hugs its content (its inner Row
              // is mainAxisSize.min); the "১২ বিভাগসমূহ" chip stays
              // dropped (round 3) — the categories are visible below.
              Row(
                children: [
                  // Loose Flexible bounds the chip: its inner Row has a
                  // Flexible/FittedBox that needs bounded constraints.
                  // flex 2 gives the chip up to ~2/3 of the row, so its
                  // 171.5dp label never scales down; the badge takes
                  // flex 1 and sizes to its content.
                  Flexible(
                    fit: FlexFit.loose,
                    flex: 2,
                    child: _statChip(
                        Icons.calculate,
                        '${allCalculators.length} ${tr('calculators', isBn)}',
                        scheme),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    fit: FlexFit.loose,
                    flex: 1,
                    child: _offlineBadge(context, isBn),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: ExpressiveSpacing.md),
        // Compact search field: filter icon + clear (X) affordance.
        _searchField(
          context: context,
          fieldKey: const ValueKey('homeSearchField'),
          controller: _queryController,
          isBn: isBn,
          scheme: scheme,
          query: _query,
          filterCategory: _filterCategory,
          onQuery: (v) => setState(() => _query = v),
          onFilterTap: () => _showCategoryFilterSheet(
            context,
            isBn,
            _filterCategory,
            (id) => setState(() => _filterCategory = id),
          ),
          onClearQuery: () {
            _queryController.clear();
            setState(() => _query = '');
          },
          onSubmitted: (q) => ref
              .read(recentSearchesProvider.notifier)
              .add(q, ref.read(sharedPrefsProvider)),
        ),
        if (_filterCategory != null)
          _activeFilterChip(
            context: context,
            isBn: isBn,
            categoryId: _filterCategory!,
            onClear: () => setState(() => _filterCategory = null),
          ),
        // The offline badge moved up into the stat strip (round 4), so
        // nothing sits between the search field and the Popular section
        // except this one gap — Popular moved up ~40dp.
        const SizedBox(height: ExpressiveSpacing.lg),
        if (showResults) ...[
          if (searchResults.isEmpty)
            EmptyState(
              icon: Icons.search_off,
              title: tr('noResults', isBn),
              subtitle: tr('searchHint', isBn),
            )
          else ...[
            Text('${searchResults.length} ${tr('calculators', isBn)}',
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: ExpressiveSpacing.sm),
            for (final c in searchResults)
              _calcTile(context, ref, c, isBn, showDesc: true),
          ],
        ],
        if (!showResults) ...[
          // Popular calculators: recently used first, curated fallback.
          // "সব দেখুন" sits BESIDE the heading on the right (round 3) —
          // it used to sit below the list. Round 4: the down arrow read
          // as download/expand, so the chevron points RIGHT (it navigates
          // to the categories section), and the button's right padding is
          // 0 so the chevron's right edge lines up with the cards' right
          // edge instead of sitting inset.
          _sectionTitle(
            context,
            tr('popular', isBn),
            trailing: TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(64, 48),
                padding: const EdgeInsets.only(left: 12),
              ),
              onPressed: _scrollToCategories,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(tr('seeAll', isBn)),
                  const SizedBox(width: 2),
                  const Icon(Icons.chevron_right, size: 18),
                ],
              ),
            ),
          ),
          for (final c in popular) _calcTile(context, ref, c, isBn),
          const SizedBox(height: ExpressiveSpacing.md),
          KeyedSubtree(
            key: _categoriesKey,
            child: _sectionTitle(context, tr('categories', isBn)),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              // Compact grid: 3 columns on phones, 4 on wide screens.
              final wide = constraints.maxWidth > 600;
              final cols = wide ? 4 : 3;
              // The tile height comes from childAspectRatio, but the tile's
              // text (title up to 2 lines + count) grows with the user's
              // font size while the 56dp glyph does not — at 1.3x/2.0x
              // text scaling the Column overflowed the fixed-height tile.
              // Shrink the aspect ratio as text grows so tiles get taller
              // and nothing clips; at 1.0x this is exactly the old value.
              final textScale =
                  MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 2.0);
              // …and floor the tile height at the tile's real content
              // height, because the width shrinks on narrow phones while
              // the content does not: 12dp padding top+bottom (24) +
              // 56dp glyph + 8dp + 4dp gaps (12) + title (2 lines ×
              // 13px × 1.3) + count (11px × ~1.35) ≈ 141dp at 1.0x
              // (measured; +2dp slack). The old fixed ratio overflowed
              // by 19px at 320dp and 0.26px at 360dp — a tile can now
              // only ever grow to fit its content, never shrink under it.
              final tileW = (constraints.maxWidth -
                      (cols - 1) * ExpressiveSpacing.md) /
                  cols;
              final contentH = 94 + 49 * textScale;
              final tileH =
                  math.max(tileW / (wide ? 1.2 : 0.72), contentH);
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: ExpressiveSpacing.md,
                  mainAxisSpacing: ExpressiveSpacing.md,
                  childAspectRatio: tileW / tileH,
                ),
                itemCount: categories.length,
                itemBuilder: (context, i) {
                  final cat = categories[i];
                  final count = calculatorsForCategory(cat.id).length;
                  final accent = categoryColor(cat.id, isDark);
                  // Compact tile: 56dp solid-tint glyph, short title in
                  // onSurface, count in the category hue (WCAG AA).
                  // Spring press via PressableScale; staggered rise.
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
                                    categoryId: cat.id, size: 56),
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
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(color: accent),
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
          // Knowledge Base entry (v1.0.31): offline Bn/En textile
          // glossary. A tinted banner (same pattern as the category
          // page banner), below the category grid and above the footer.
          PressableScale(
            child: Container(
              padding: EdgeInsets.zero,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                    color: scheme.primary.withValues(alpha: 0.30)),
              ),
              child: InkWell(
                onTap: () => context.push('/knowledge'),
                borderRadius: BorderRadius.circular(32),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(Icons.menu_book,
                            size: 30, color: scheme.primary),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr('knowledgeBase', isBn),
                              style: const TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${knowledgeBaseTerms.length} '
                              '${tr('kbTerms', isBn)} • '
                              '${tr('kbSubtitle', isBn)}',
                              style: TextStyle(
                                color: Theme.of(context).hintColor,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right,
                          color: Theme.of(context).hintColor, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: ExpressiveSpacing.xl),
          const Divider(height: 1),
          const SizedBox(height: ExpressiveSpacing.lg),
          Center(
            child: Text(
              'TexCalc • ${tr('version', isBn)}\n${tr('author', isBn)}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).hintColor, height: 1.5),
            ),
          ),
        ],
      ],
    );
  }
}

/// Search field shared by the Home tab and the Search tab: hint, filter
/// icon (opens the category filter sheet; filled + primary while a filter
/// is active), and a clear (X) affordance once the field has text.
Widget _searchField({
  required BuildContext context,
  required Key fieldKey,
  required TextEditingController controller,
  required bool isBn,
  required ColorScheme scheme,
  required String query,
  required String? filterCategory,
  required void Function(String) onQuery,
  required VoidCallback onFilterTap,
  required VoidCallback onClearQuery,
  FocusNode? focusNode,
  // UX Phase 1, item 5: keyboard submit records the query as a recent
  // search (local only).
  void Function(String)? onSubmitted,
}) {
  return TextField(
    key: fieldKey,
    controller: controller,
    focusNode: focusNode,
    onChanged: onQuery,
    onSubmitted: onSubmitted,
    style: const TextStyle(fontSize: 16),
    decoration: InputDecoration(
      hintText: tr('searchHint', isBn),
      prefixIcon: Icon(Icons.search, color: scheme.primary),
      suffixIcon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            key: ValueKey(
                '${(fieldKey as ValueKey).value}-filterButton'),
            tooltip: tr('filter', isBn),
            icon: Icon(
              filterCategory == null
                  ? Icons.filter_alt_outlined
                  : Icons.filter_alt,
              color: filterCategory == null
                  ? scheme.onSurfaceVariant
                  : scheme.primary,
            ),
            onPressed: onFilterTap,
          ),
          if (query.isNotEmpty)
            IconButton(
              tooltip: isBn ? 'মুছুন' : 'Clear',
              icon: const Icon(Icons.clear),
              onPressed: onClearQuery,
            ),
        ],
      ),
    ),
  );
}

/// Active-filter chip shown under the search field while a category
/// filter is set; tapping the X clears the filter.
Widget _activeFilterChip({
  required BuildContext context,
  required bool isBn,
  required String categoryId,
  required VoidCallback onClear,
}) {
  final scheme = Theme.of(context).colorScheme;
  return Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Align(
      alignment: Alignment.centerLeft,
      child: InputChip(
        label: Text(
            categories.firstWhere((c) => c.id == categoryId).title(isBn)),
        avatar: Icon(Icons.filter_alt, size: 16, color: scheme.primary),
        deleteIcon: const Icon(Icons.close, size: 16),
        onDeleted: onClear,
        backgroundColor: scheme.primary.withValues(alpha: 0.10),
        labelStyle: TextStyle(
            fontWeight: FontWeight.bold, color: scheme.primary),
      ),
    ),
  );
}

/// Category filter sheet: 'All categories' + the 12 categories.
/// (Voice search was skipped — it would need mic permission and a new
/// speech dependency; the user asked for voice OR filter.)
Future<void> _showCategoryFilterSheet(
  BuildContext context,
  bool isBn,
  String? current,
  void Function(String?) onPick,
) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(tr('filterByCategory', isBn),
                  style: Theme.of(context).textTheme.titleMedium),
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                _filterOption(context, isBn, null, current, onPick),
                for (final cat in categories)
                  _filterOption(context, isBn, cat.id, current, onPick),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _filterOption(
  BuildContext context,
  bool isBn,
  String? id,
  String? current,
  void Function(String?) onPick,
) {
  final selected = id == current;
  final scheme = Theme.of(context).colorScheme;
  return ListTile(
    leading: id == null
        ? CircleAvatar(
            backgroundColor: scheme.primary.withValues(alpha: 0.12),
            child: Icon(Icons.filter_list, color: scheme.primary),
          )
        : CategoryIconTile(categoryId: id, size: 36),
    title: Text(
      id == null
          ? tr('allCategories', isBn)
          : categories.firstWhere((c) => c.id == id).title(isBn),
      style:
          TextStyle(fontWeight: selected ? FontWeight.bold : FontWeight.w400),
    ),
    trailing:
        selected ? Icon(Icons.check, color: scheme.primary) : null,
    onTap: () {
      Navigator.of(context).pop();
      onPick(id);
    },
  );
}

/// Small "offline" badge beside the stat chip: a green check +
/// "অফলাইন" (Bn) / "Offline" (En) on a subtle green tint. Round 4
/// shortened the label from "অফলাইনে কাজ করে" / "Works offline" so the
/// badge fits in the same row as the "৬৭ ক্যালকুলেটর" chip (≈95dp
/// instead of ≈201dp); the full wording still lives on the intro page
/// (offlineWorks) and in the one-time offline snackbar (offlineMsg).
Widget _offlineBadge(BuildContext context, bool isBn) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final green =
      isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D);
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
    decoration: BoxDecoration(
      color: green.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.check_circle, size: 12, color: green),
        const SizedBox(width: 4),
        // FittedBox (scaleDown) instead of ellipsis: the badge must
        // never truncate — at 2.0x on a 320dp phone the Bangla label
        // is wider than the badge's flex-1 share and ellipsized. The
        // outer Flexible bounds the FittedBox, so it scales the text
        // down to fit (same pattern as _statChip, no ellipsis anywhere).
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              tr('offlineShort', isBn),
              maxLines: 1,
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w600, color: green),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Flat stat pill for the dashboard header strip (icon + live count text).
/// The full label must fit, never truncate: the text is wrapped in a
/// FittedBox (scaleDown), so it stays 12px when it fits (real phones) and
/// scales down only when the Bangla label is wider than the chip (narrow
/// phones, wide fallback fonts). No ellipsis anywhere. The caller wraps it
/// in a Flexible so the inner Flexible/FittedBox gets bounded constraints.
/// The inner Row is mainAxisSize.min (round 4) so the pill hugs its
/// content instead of spanning the row — it shares the row with the
/// offline badge now.
Widget _statChip(IconData icon, String label, ColorScheme scheme) =>
    Container(
      padding: const EdgeInsets.symmetric(
          vertical: 10, horizontal: ExpressiveSpacing.sm),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: scheme.primary),
          const SizedBox(width: 6),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label,
                  softWrap: false,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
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

// ─── Search tab: dedicated live search over all 67 calculators ──────────
// Same matching as the Home search field (shared searchCalculators), same
// clear (X) affordance and guided no-results EmptyState, plus the same
// category filter. Tapping a result opens that calculator; the field
// keeps its query while the tab is alive (IndexedStack), so switching
// tabs does not lose the search. When the tab is selected, the field
// autofocuses so the keyboard opens immediately — autofocus on the
// TextField itself would fire at app start (IndexedStack builds all
// tabs), so focus is requested only when the tab becomes active.
class _SearchTab extends ConsumerStatefulWidget {
  const _SearchTab({required this.bottomPadding, this.isActive = false});
  final double bottomPadding;
  final bool isActive;
  @override
  ConsumerState<_SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends ConsumerState<_SearchTab> {
  String _query = '';
  String? _filterCategory;
  final _queryController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void didUpdateWidget(covariant _SearchTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _queryController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isBn = ref.watch(isBnProvider);
    final scheme = Theme.of(context).colorScheme;

    final q = _query.trim().toLowerCase();
    final searchResults =
        searchCalculators(_query, categoryId: _filterCategory);
    final showResults = q.isNotEmpty || _filterCategory != null;

    return ListView(
      // Bottom padding clears the floating nav dock (measured, +24dp).
      padding: EdgeInsets.fromLTRB(16, 8, 16, widget.bottomPadding),
      children: [
        _sectionTitle(context, tr('search', isBn)),
        _searchField(
          context: context,
          fieldKey: const ValueKey('searchTabField'),
          controller: _queryController,
          focusNode: _focusNode,
          isBn: isBn,
          scheme: scheme,
          query: _query,
          filterCategory: _filterCategory,
          onQuery: (v) => setState(() => _query = v),
          onFilterTap: () => _showCategoryFilterSheet(
            context,
            isBn,
            _filterCategory,
            (id) => setState(() => _filterCategory = id),
          ),
          onClearQuery: () {
            _queryController.clear();
            setState(() => _query = '');
          },
          onSubmitted: (q) => ref
              .read(recentSearchesProvider.notifier)
              .add(q, ref.read(sharedPrefsProvider)),
        ),
        if (_filterCategory != null)
          _activeFilterChip(
            context: context,
            isBn: isBn,
            categoryId: _filterCategory!,
            onClear: () => setState(() => _filterCategory = null),
          ),
        const SizedBox(height: 24),
        if (!showResults) ...[
          // UX Phase 1, item 5: recent searches (local only) as chips
          // while the field is empty, so a repeat search is one tap.
          if (ref.watch(recentSearchesProvider).isNotEmpty) ...[
            Row(
              children: [
                Expanded(
                  child: Text(tr('recentSearches', isBn),
                      style: Theme.of(context).textTheme.titleSmall),
                ),
                TextButton(
                  onPressed: () => ref
                      .read(recentSearchesProvider.notifier)
                      .clear(ref.read(sharedPrefsProvider)),
                  child: Text(tr('clear', isBn)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final q in ref.watch(recentSearchesProvider))
                  ActionChip(
                    label: Text(q),
                    onPressed: () {
                      _queryController.text = q;
                      setState(() => _query = q);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
          ],
          EmptyState(
            icon: Icons.search,
            title: tr('search', isBn),
            subtitle: tr('searchStart', isBn),
          ),
        ] else if (searchResults.isEmpty)
          EmptyState(
            icon: Icons.search_off,
            title: tr('noResults', isBn),
            subtitle: tr('searchHint', isBn),
          )
        else ...[
          Text('${searchResults.length} ${tr('calculators', isBn)}',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 16),
          for (final c in searchResults)
            _calcTile(context, ref, c, isBn, showDesc: true),
        ],
      ],
    );
  }
}

// ─── Favorites tab ──────────────────────────────────────────────────────────
class _FavoritesTab extends ConsumerWidget {
  const _FavoritesTab({required this.bottomPadding});
  final double bottomPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBn = ref.watch(isBnProvider);
    final favorites = ref.watch(favoritesProvider);
    final favCalcs =
        allCalculators.where((c) => favorites.contains(c.id)).toList();

    return ListView(
      // Bottom padding clears the floating nav dock (measured, +24dp).
      padding: EdgeInsets.fromLTRB(16, 8, 16, bottomPadding),
      children: [
        _sectionTitle(context, tr('favorites', isBn)),
        if (favCalcs.isEmpty)
          EmptyState(
            icon: Icons.star_border,
            title: tr('noFavorites', isBn),
            subtitle: tr('noFavoritesHint', isBn),
          )
        else
          for (final c in favCalcs) _calcTile(context, ref, c, isBn),
      ],
    );
  }
}

// ─── History tab ────────────────────────────────────────────────────────────
class _HistoryTab extends ConsumerWidget {
  const _HistoryTab({required this.bottomPadding});
  final double bottomPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBn = ref.watch(isBnProvider);
    final prefs = ref.watch(sharedPrefsProvider);
    final history = ref.watch(historyProvider);

    return ListView(
      // Bottom padding clears the floating nav dock (measured, +24dp).
      padding: EdgeInsets.fromLTRB(16, 8, 16, bottomPadding),
      children: [
        Row(
          children: [
            Expanded(child: _sectionTitle(context, tr('history', isBn))),
            if (history.isNotEmpty)
              TextButton(
                style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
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
            subtitle: tr('noHistoryHint', isBn),
          )
        else
          for (var i = 0; i < history.length; i++)
            _historyTile(context, ref, history[i], i, isBn),
      ],
    );
  }
}

// ─── Shared rows ────────────────────────────────────────────────────────────
// Section headings share one style (titleLarge 20 w700) and one accent:
// a 28dp cobalt underline — the same accent on every section. An
// optional [trailing] action (e.g. the Popular "সব দেখুন" link) sits
// beside the heading on the right, vertically centred with it.
Widget _sectionTitle(BuildContext context, String title,
        {Widget? trailing}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: trailing == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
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
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: Theme.of(context).textTheme.titleLarge),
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
                ),
                trailing,
              ],
            ),
    );

Widget _calcTile(BuildContext context, WidgetRef ref, CalcDef c, bool isBn,
    {bool showDesc = false}) {
  final isFav = ref.watch(favoritesProvider).contains(c.id);
  final cat =
      categories.firstWhere((k) => k.id == c.category, orElse: () => categories.first);
  return PressableScale(
    child: Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: CategoryIconTile(categoryId: c.category, size: 44),
        // 16dp breathing room between the title text and the star (was
        // 12dp — the two-line "ফ্যাব্রিক কনসাম্পশন ও মার্কার" title sat
        // too close to it).
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Text(c.title(isBn),
              style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        // UX Phase 1, item 5: search results show the category name
        // AND its short description, so the user can tell similar
        // calculators apart before tapping. Other lists (Popular,
        // Favourites, category rows) keep the plain category name.
        subtitle: showDesc
            ? Text('${cat.title(isBn)} • ${cat.desc(isBn)}',
                maxLines: 2, overflow: TextOverflow.ellipsis)
            : Text(cat.title(isBn)),
        // Favourite star (round 4): the shared FavoriteStarButton —
        // outline when unfavourited, filled cobalt when favourited.
        trailing: FavoriteStarButton(
          isFavorite: isFav,
          isBn: isBn,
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
              style: IconButton.styleFrom(
                  minimumSize: const Size(48, 48), padding: EdgeInsets.zero),
              icon: const Icon(Icons.delete_outline, size: 20),
              onPressed: () => ref
                  .read(historyProvider.notifier)
                  .removeAt(index, ref.read(sharedPrefsProvider)),
            ),
            Icon(Icons.chevron_right,
                color: Theme.of(context).hintColor, size: 18),
          ],
        ),
        // Tapping a history entry reopens the calculator WITH the saved
        // inputs prefilled (HistoryEntry.inputs).
        onTap: () => context.push('/calc/${h.calcId}', extra: h.inputs),
      ),
    ),
  );
}

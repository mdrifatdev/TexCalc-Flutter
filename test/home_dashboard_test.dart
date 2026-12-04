// Widget tests for the minimal dashboard Home tab after the 2026-12-04
// design-feedback rounds: 24dp header gap, 22px greeting, one-row stat
// chips ("৬৩ ক্যালকুলেটর" + the small "অফলাইনে কাজ করে" badge; the "১২
// বিভাগসমূহ" chip was dropped in round 3), a single ⋮ AppBar menu holding
// language + dark mode + feedback (the full subtitle never truncates),
// Popular calculators (recently used first, curated fallback) with a
// "সব দেখুন" link BESIDE its heading, compact category grid (12dp
// gutters, 56dp glyphs, 0.65 glyph ratio), bottom padding that clears the
// floating dock even with a 48dp 3-button system nav inset, solid filled
// favourite stars in both states, a bottom fade scrim behind the dock,
// and the category filter on the search field. The floating white nav dock
// itself is covered by nav_bar_test.dart.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:texcalc/core/providers.dart';
import 'package:texcalc/pages/home_page.dart';
import 'package:texcalc/widgets/widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpHome(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    Brightness brightness = Brightness.dark,
    Map<String, Object> mockPrefs = const {},
    double bottomInset = 0,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    if (bottomInset > 0) {
      // Simulate a 3-button system navigation bar (e.g. Galaxy A05).
      tester.view.padding = FakeViewPadding(bottom: bottomInset);
      tester.view.viewPadding = FakeViewPadding(bottom: bottomInset);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
    }
    SharedPreferences.setMockInitialValues(mockPrefs);
    final prefs = await SharedPreferences.getInstance();
    // Mirror main(): load persisted state before the first frame.
    final container = ProviderContainer(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    );
    await container.read(favoritesProvider.notifier).load(prefs);
    await container.read(historyProvider.notifier).load(prefs);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, __) => const HomePage()),
        GoRoute(
          path: '/category/:id',
          builder: (_, s) => Scaffold(
            body: Center(child: Text('cat:${s.pathParameters['id']}')),
          ),
        ),
        GoRoute(
          path: '/calc/:id',
          builder: (_, s) =>
              Scaffold(body: Text('calc:${s.pathParameters['id']}')),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: buildTheme(brightness),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The white pill dock (same predicate as nav_bar_test.dart).
  Finder dockFinder() => find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).color == Colors.white &&
            (w.decoration as BoxDecoration).borderRadius ==
                BorderRadius.circular(999),
      );

  /// Scrolls the Home list until the grid is built (the Popular section
  /// pushed it below the initial viewport; ListView builds lazily).
  Future<void> scrollToGrid(WidgetTester tester) async {
    await tester.dragUntilVisible(
      find.text('আই.ই.'),
      find.byType(ListView).first,
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
  }

  group('minimal dashboard home tab', () {
    testWidgets('header has a 24dp gap, a 22px greeting and a readable tagline',
        (tester) async {
      await pumpHome(tester);
      final list = tester.widget<ListView>(find.byType(ListView).first);
      expect((list.padding as EdgeInsets).top, 24);
      final tagline =
          tester.widget<Text>(find.text('টেক্সটাইল ক্যালকুলেটর'));
      expect(tagline.style?.fontSize, 13);
      expect(tagline.style?.fontWeight, FontWeight.w700);
      expect(tagline.style?.color,
          buildTheme(Brightness.dark).colorScheme.onSurface);
      final greeting =
          tester.widget<Text>(find.text('স্বাগতম'));
      expect(greeting.style?.fontSize, 22);
    });

    testWidgets(
        'AppBar has ONE menu button; language, dark mode and feedback live inside it',
        (tester) async {
      await pumpHome(tester);
      // Exactly one action under the AppBar — the ⋮ menu, 48×48.
      final menuButton = find.descendant(
          of: find.byType(AppBar), matching: find.byTooltip('মেনু'));
      expect(menuButton, findsOneWidget);
      expect(tester.getSize(menuButton), const Size(48, 48));
      // No separate language or theme buttons any more.
      expect(find.text('EN'), findsNothing);
      expect(find.byTooltip('থিম'), findsNothing);
      expect(find.byTooltip('ফিডব্যাক দিন'), findsNothing);
      // The menu holds language choice, dark-mode toggle, feedback.
      await tester.tap(menuButton);
      await tester.pumpAndSettle();
      expect(find.text('বাংলা'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('ডার্ক মোড'), findsOneWidget);
      expect(find.text('ফিডব্যাক দিন'), findsOneWidget);
      // Language switches immediately from the menu.
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(find.text('Textile Calculator'), findsOneWidget);
      expect(find.text('Welcome'), findsOneWidget);
    });

    testWidgets('subtitle never truncates at 360dp with one AppBar action',
        (tester) async {
      await pumpHome(tester, size: const Size(360, 800));
      // The short tagline "টেক্সটাইল ক্যালকুলেটর" (the user's own offered
      // wording, round 3): the full "টেক্সটাইল ইঞ্জিনিয়ারিং ক্যালকুলেটর"
      // measured 463.8dp in the test font and truncated even with only
      // one AppBar action, so both fixes were needed.
      final para = tester
          .renderObject<RenderParagraph>(find.text('টেক্সটাইল ক্যালকুলেটর'));
      expect(para.didExceedMaxLines, isFalse,
          reason: 'full subtitle must show at 360dp');
      // The tagline is one line, no ellipsis.
      expect(para.text.toPlainText(), 'টেক্সটাইল ক্যালকুলেটর');
    });

    for (final brightness in [Brightness.dark, Brightness.light]) {
      testWidgets(
          'chips: 63 chip alone in the row, badge below the search bar ($brightness)',
          (tester) async {
        await pumpHome(tester, brightness: brightness);
        expect(find.text('স্বাগতম'), findsOneWidget);
        expect(find.text('আজ কী হিসাব করবেন?'), findsOneWidget);
        expect(find.text('63 ক্যালকুলেটর'), findsOneWidget);
        expect(find.text('12 বিভাগসমূহ'), findsNothing);
        expect(find.text('অফলাইনে কাজ করে'), findsOneWidget);
        expect(find.text('অফলাইন'), findsNothing);
        // The badge is NOT in the chip row: it sits tight below the
        // search bar, where the full 328dp row fits its ~201dp. One row
        // with both was measured impossible (chip ≈210dp + badge ≈201dp
        // = 418dp vs 328dp at 360dp) — it truncated the badge.
        final searchBottom = tester
            .getBottomLeft(find.byKey(const ValueKey('homeSearchField')))
            .dy;
        final badgeTop =
            tester.getTopLeft(find.text('অফলাইনে কাজ করে')).dy;
        expect(badgeTop, greaterThan(searchBottom),
            reason: 'offline badge must sit below the search bar');
        // The chip label fits at its full 12px size: its FittedBox is
        // exactly the text's natural width (171.5dp), i.e. no scale-down.
        final box = find.ancestor(
            of: find.text('63 ক্যালকুলেটর'), matching: find.byType(FittedBox));
        expect(tester.getSize(box).width, closeTo(171.5, 0.5),
            reason: '63 ক্যালকুলেটর must fit at full size in $brightness');
        final badgePara =
            tester.renderObject<RenderParagraph>(find.text('অফলাইনে কাজ করে'));
        expect(badgePara.didExceedMaxLines, isFalse,
            reason: 'offline badge must not truncate in $brightness');
      });
    }

    testWidgets('chip row fits on a narrow 360dp phone without truncation',
        (tester) async {
      await pumpHome(tester, size: const Size(360, 800));
      expect(find.text('63 ক্যালকুলেটর'), findsOneWidget);
      expect(find.text('12 বিভাগসমূহ'), findsNothing);
      expect(find.text('অফলাইনে কাজ করে'), findsOneWidget);
      final box = find.ancestor(
          of: find.text('63 ক্যালকুলেটর'), matching: find.byType(FittedBox));
      expect(tester.getSize(box).width, closeTo(171.5, 0.5),
          reason: '63 ক্যালকুলেটর must fit at full size at 360dp');
      final badgePara =
          tester.renderObject<RenderParagraph>(find.text('অফলাইনে কাজ করে'));
      expect(badgePara.didExceedMaxLines, isFalse,
          reason: 'offline badge must not truncate at 360dp');
    });

    testWidgets('quick-access cards are gone; Popular section is present',
        (tester) async {
      await pumpHome(tester);
      // 'প্রিয়' / 'ইতিহাস' now appear exactly once each — the nav labels.
      expect(find.text('প্রিয়'), findsOneWidget);
      expect(find.text('ইতিহাস'), findsOneWidget);
      expect(find.text('জনপ্রিয় ক্যালকুলেটর'), findsOneWidget);
      // Curated fallback on a fresh install (no history).
      expect(find.text('কাউন্ট কনভার্সন'), findsOneWidget);
      expect(find.text('জিএসএম ও কভার ফ্যাক্টর'), findsOneWidget);
      expect(find.text('ফ্যাব্রিক কনসাম্পশন ও মার্কার'), findsOneWidget);
      expect(find.text('ইউনিট কনভার্টার'), findsOneWidget);
    });

    testWidgets('Popular section puts recently used calculators first',
        (tester) async {
      await pumpHome(tester, mockPrefs: {
        'texcalc-history': jsonEncode([
          {
            'calcId': 'ie-smv',
            'title': 'SMV ও SAM',
            'summary': 'SMV 10.0',
            'at': '2026-12-04T10:00:00.000',
          },
        ]),
      });
      expect(find.text('জনপ্রিয় ক্যালকুলেটর'), findsOneWidget);
      expect(find.text('SMV ও SAM'), findsOneWidget);
      // Recently used sits above the curated fallback.
      final recentTop =
          tester.getTopLeft(find.text('SMV ও SAM')).dy;
      final curatedTop =
          tester.getTopLeft(find.text('কাউন্ট কনভার্সন')).dy;
      expect(recentTop, lessThan(curatedTop));
    });

    testWidgets('compact grid has all 12 categories in 3 columns on phones',
        (tester) async {
      await pumpHome(tester);
      await scrollToGrid(tester);
      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 3);
      expect(delegate.crossAxisSpacing, 12);
      expect(delegate.mainAxisSpacing, 12);
      final childDelegate =
          grid.childrenDelegate as SliverChildBuilderDelegate;
      expect(childDelegate.childCount, 12);
      expect(find.text('স্পিনিং'), findsWidgets);
      expect(find.text('আই.ই.'), findsOneWidget);
      // 56dp glyphs in the grid (Popular tiles keep their 44dp leading).
      final gridGlyph = find.descendant(
          of: find.byType(GridView),
          matching: find.byType(CategoryIconTile));
      expect(tester.getSize(gridGlyph.first), const Size(56, 56));
      // Count text in the category hue under each tile.
      expect(find.text('11 ক্যালকুলেটর'), findsWidgets);
    });

    testWidgets('wide screens get a 4-column grid', (tester) async {
      await pumpHome(tester, size: const Size(800, 600));
      await scrollToGrid(tester);
      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 4);
    });

    testWidgets('tapping a category opens the category page',
        (tester) async {
      await pumpHome(tester);
      await scrollToGrid(tester);
      final spinningTile = find.descendant(
          of: find.byType(GridView), matching: find.text('স্পিনিং'));
      // Scrolling to the last row pushed the first row off-screen.
      await tester.ensureVisible(spinningTile);
      await tester.pumpAndSettle();
      await tester.tap(spinningTile);
      await tester.pumpAndSettle();
      expect(find.text('cat:spinning'), findsOneWidget);
    });

    testWidgets('last grid row and footer stay clear of the floating dock',
        (tester) async {
      await pumpHome(tester);
      // Scroll to the very bottom of the Home list.
      await tester.dragUntilVisible(
        find.textContaining('Md Rifat Aslam'),
        find.byType(ListView).first,
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      final dockTop = tester.getTopLeft(dockFinder()).dy;
      expect(tester.getBottomRight(find.text('আই.ই.')).dy,
          lessThan(dockTop));
      expect(
          tester
              .getBottomRight(find.textContaining('Md Rifat Aslam'))
              .dy,
          lessThan(dockTop));
      // Visible clearance, not just "above": the footer ends at least
      // 16dp above the dock's top edge (padding is dock + 20dp).
      expect(
          tester
              .getBottomRight(find.textContaining('Md Rifat Aslam'))
              .dy,
          lessThanOrEqualTo(dockTop - 16));
    });

    testWidgets(
        'last grid row and footer stay clear of the dock with a 48dp 3-button nav inset',
        (tester) async {
      await pumpHome(tester, bottomInset: 48);
      // Scroll to the very bottom of the Home list.
      await tester.dragUntilVisible(
        find.textContaining('Md Rifat Aslam'),
        find.byType(ListView).first,
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      final dockTop = tester.getTopLeft(dockFinder()).dy;
      expect(tester.getBottomRight(find.text('আই.ই.')).dy,
          lessThan(dockTop));
      expect(
          tester
              .getBottomRight(find.textContaining('Md Rifat Aslam'))
              .dy,
          lessThan(dockTop));
      // Visible clearance: at least 16dp of empty space between the
      // footer and the dock (padding is dock + 20dp, so ~20dp here).
      expect(
          tester
              .getBottomRight(find.textContaining('Md Rifat Aslam'))
              .dy,
          lessThanOrEqualTo(dockTop - 16));
      // Padding = max(measured 146, computed 80+16+48) + 20 = 166.
      // (The measured dock is 146, not the nominal 144: the NavigationBar
      // renders 80dp, but its own SafeArea keeps a 2dp sliver of the
      // system inset — the max() floor absorbs such geometry surprises.)
      final list = tester.widget<ListView>(find.byType(ListView).first);
      expect((list.padding as EdgeInsets).bottom,
          greaterThanOrEqualTo(164));
    });

    testWidgets(
        'popular stars are solid filled in both states, 48x48, cobalt when favourited',
        (tester) async {
      await pumpHome(tester);
      final starButton = find.byTooltip('প্রিয়').first;
      final size = tester.getSize(starButton);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
      // Unfavourited: a SOLID filled star in a mid-tone (not a thin
      // outline) — every Popular tile shows one.
      final starsBefore = find.byIcon(Icons.star);
      expect(starsBefore, findsWidgets);
      expect(
          tester.widget<Icon>(starsBefore.first).color,
          buildTheme(Brightness.dark).colorScheme.onSurfaceVariant);
      // (The inactive Favorites tab's EmptyState also holds a
      // star_border icon, so no star_border assertion here.)
      await tester.tap(starButton);
      await tester.pumpAndSettle();
      // The tapped tile's star is now solid cobalt; the others stay the
      // filled mid-tone.
      expect(
          tester.widget<Icon>(find.byIcon(Icons.star).first).color,
          buildTheme(Brightness.dark).colorScheme.primary);
    });

    testWidgets('"সব দেখুন" sits beside the Popular heading and scrolls to categories',
        (tester) async {
      await pumpHome(tester);
      expect(find.text('সব দেখুন'), findsOneWidget);
      // Beside the heading, not below the list: its top is above the
      // first Popular tile's top (it shares the heading row).
      final seeAllTop = tester.getTopLeft(find.text('সব দেখুন')).dy;
      final firstTileTop =
          tester.getTopLeft(find.text('কাউন্ট কনভার্সন')).dy;
      expect(seeAllTop, lessThan(firstTileTop));
      // The link sits below the fold (after the search field) — bring it
      // into view before tapping, or the tap lands on the dock.
      await tester.ensureVisible(find.text('সব দেখুন'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('সব দেখুন'));
      await tester.pumpAndSettle();
      // The categories section (heading + grid) is now in view.
      expect(find.byType(GridView), findsOneWidget);
      final headingTop = tester.getTopLeft(find.text('বিভাগসমূহ')).dy;
      expect(headingTop, greaterThanOrEqualTo(0));
      expect(headingTop, lessThan(844));
    });

    testWidgets('bottom fade scrim sits behind the dock', (tester) async {
      await pumpHome(tester);
      final scrim = find.byKey(const ValueKey('dockScrim'));
      expect(scrim, findsOneWidget);
      expect(tester.getSize(scrim).height, 150);
      // It is a fade: transparent at the top, opaque scaffold background
      // at the bottom.
      final container = tester.widget<Container>(scrim);
      final gradient =
          (container.decoration as BoxDecoration).gradient as LinearGradient;
      expect(gradient.colors.first.a, 0.0);
      expect(gradient.colors.last,
          buildTheme(Brightness.dark).scaffoldBackgroundColor);
      // Taps pass through it (it is wrapped in an IgnorePointer).
      expect(find.ancestor(of: scrim, matching: find.byType(IgnorePointer)),
          findsWidgets);
    });

    testWidgets('popular tile title keeps 16dp from the star', (tester) async {
      await pumpHome(tester);
      // The title's Padding (right: 16) is an ancestor of the tile title.
      final padding = find.ancestor(
          of: find.text('কাউন্ট কনভার্সন'),
          matching: find.byWidgetPredicate((w) =>
              w is Padding &&
              w.padding == const EdgeInsets.only(right: 16)));
      expect(padding, findsOneWidget);
    });

    testWidgets('grid glyphs are 0.65 of their 56dp tile and darkened',
        (tester) async {
      await pumpHome(tester);
      await scrollToGrid(tester);
      final gridGlyph = find.descendant(
          of: find.byType(GridView), matching: find.byType(CategoryIconTile));
      expect(tester.getSize(gridGlyph.first), const Size(56, 56));
      final icon = find.descendant(
          of: gridGlyph.first, matching: find.byType(Icon));
      expect(tester.widget<Icon>(icon).size, closeTo(56 * 0.65, 0.01));
      // Darkened glyph shade, not the plain category hue.
      expect(tester.widget<Icon>(icon).color,
          categoryGlyphColor('spinning', true));
    });

    testWidgets('home search filters inline and clearing restores the grid',
        (tester) async {
      await pumpHome(tester);
      await tester.enterText(
          find.byKey(const ValueKey('homeSearchField')), 'gsm');
      await tester.pumpAndSettle();
      // Grid replaced by results; category tiles are gone.
      expect(find.byType(GridView), findsNothing);
      expect(find.text('জিএসএম ও কভার ফ্যাক্টর'), findsWidgets);
      await tester.tap(find.byTooltip('মুছুন'));
      await tester.pumpAndSettle();
      await scrollToGrid(tester);
      expect(find.byType(GridView), findsOneWidget);
      expect(find.text('আই.ই.'), findsOneWidget);
    });

    testWidgets('filter icon filters search results by category',
        (tester) async {
      await pumpHome(tester);
      await tester.enterText(
          find.byKey(const ValueKey('homeSearchField')), 'gsm');
      await tester.pumpAndSettle();
      await tester.tap(
          find.byKey(const ValueKey('homeSearchField-filterButton')));
      await tester.pumpAndSettle();
      expect(find.text('সব বিভাগ'), findsOneWidget);
      // 'gsm' has no Spinning calculator → guided no-results.
      // (Scoped to the sheet: 'স্পিনিং' is also a Popular tile subtitle.)
      await tester.tap(find.descendant(
          of: find.byType(BottomSheet), matching: find.text('স্পিনিং')));
      await tester.pumpAndSettle();
      expect(find.text('কোনো ফলাফল পাওয়া যায়নি'), findsOneWidget);
      // Back to all categories → GSM results return.
      await tester.tap(
          find.byKey(const ValueKey('homeSearchField-filterButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
          of: find.byType(BottomSheet), matching: find.text('সব বিভাগ')));
      await tester.pumpAndSettle();
      expect(find.textContaining('GSM'), findsWidgets);
    });

    testWidgets('filter alone lists the whole category', (tester) async {
      await pumpHome(tester);
      await tester.tap(
          find.byKey(const ValueKey('homeSearchField-filterButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
          of: find.byType(BottomSheet), matching: find.text('উইভিং')));
      await tester.pumpAndSettle();
      // Weaving has 8 calculators; grid and Popular are replaced.
      expect(find.text('8 ক্যালকুলেটর'), findsOneWidget);
      expect(find.byType(GridView), findsNothing);
      expect(find.text('জনপ্রিয় ক্যালকুলেটর'), findsNothing);
      // The active-filter chip clears the filter.
      await tester.tap(find.byIcon(Icons.close).first);
      await tester.pumpAndSettle();
      expect(find.text('জনপ্রিয় ক্যালকুলেটর'), findsOneWidget);
    });
  });
}

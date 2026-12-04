// Widget tests for the minimal dashboard Home tab after the 2026-12-04
// design-feedback rounds: 24dp header gap, 22px greeting, full stat-chip
// text ("৬৩ ক্যালকুলেটর", "১২ বিভাগসমূহ") plus the small "অফলাইনে কাজ
// করে" badge, Popular calculators (recently used first, curated fallback)
// with a "সব দেখুন" link that scrolls to the categories, compact category
// grid (12dp gutters, 56dp glyphs), bottom padding that clears the
// floating dock even with a 48dp 3-button system nav inset, a 48×48 solid
// cobalt favourite star, and the category filter on the search field. The
// floating white nav dock itself is covered by nav_bar_test.dart.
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
      final tagline = tester.widget<Text>(
          find.text('টেক্সটাইল ইঞ্জিনিয়ারিং ক্যালকুলেটর'));
      expect(tagline.style?.fontSize, 13);
      expect(tagline.style?.fontWeight, FontWeight.w700);
      expect(tagline.style?.color,
          buildTheme(Brightness.dark).colorScheme.onSurface);
      final greeting =
          tester.widget<Text>(find.text('স্বাগতম'));
      expect(greeting.style?.fontSize, 22);
    });

    testWidgets(
        'AppBar language, theme and feedback actions share one 48x48 style',
        (tester) async {
      await pumpHome(tester);
      final enButton = find.descendant(
          of: find.byType(AppBar), matching: find.byType(TextButton));
      expect(enButton, findsOneWidget);
      expect(tester.getSize(enButton), const Size(48, 48));
      // Theme toggle and the feedback menu are both IconButtons under
      // the AppBar (the PopupMenuButton builds an IconButton) — all 48x48.
      final themeButton = find.descendant(
          of: find.byType(AppBar), matching: find.byTooltip('থিম'));
      final feedbackButton = find.descendant(
          of: find.byType(AppBar), matching: find.byTooltip('ফিডব্যাক দিন'));
      expect(themeButton, findsOneWidget);
      expect(feedbackButton, findsOneWidget);
      expect(tester.getSize(themeButton), const Size(48, 48));
      expect(tester.getSize(feedbackButton), const Size(48, 48));
    });

    for (final brightness in [Brightness.dark, Brightness.light]) {
      testWidgets(
          'stat chips show full text, no truncation, plus the offline badge ($brightness)',
          (tester) async {
        await pumpHome(tester, brightness: brightness);
        expect(find.text('স্বাগতম'), findsOneWidget);
        expect(find.text('আজ কী হিসাব করবেন?'), findsOneWidget);
        expect(find.text('63 ক্যালকুলেটর'), findsOneWidget);
        expect(find.text('12 বিভাগসমূহ'), findsOneWidget);
        expect(find.text('অফলাইনে কাজ করে'), findsOneWidget);
        expect(find.text('অফলাইন'), findsNothing);
        // The chip labels scale down (FittedBox) if they cannot fit —
        // assert the RENDERED box fits inside its half-width chip
        // (chip = (390 - 32 padding - 8 gap) / 2 = 175; minus icon 16,
        // gap 6 and chip padding 16 leaves 137 for the text). Note the
        // Text itself lays out at its natural width — the FittedBox is
        // what scales it, so measure the FittedBox.
        for (final label in ['63 ক্যালকুলেটর', '12 বিভাগসমূহ']) {
          final box = find.ancestor(
              of: find.text(label), matching: find.byType(FittedBox));
          expect(tester.getSize(box).width, lessThanOrEqualTo(137.5),
              reason: '$label must fit its chip in $brightness');
        }
        final badgePara =
            tester.renderObject<RenderParagraph>(find.text('অফলাইনে কাজ করে'));
        expect(badgePara.didExceedMaxLines, isFalse,
            reason: 'offline badge must not truncate in $brightness');
      });
    }

    testWidgets('stat chips do not truncate on a narrow 360dp phone',
        (tester) async {
      await pumpHome(tester, size: const Size(360, 800));
      // Chip = (360 - 32 - 8) / 2 = 160; text space = 160 - 38 = 122.
      for (final label in ['63 ক্যালকুলেটর', '12 বিভাগসমূহ']) {
        final box = find.ancestor(
            of: find.text(label), matching: find.byType(FittedBox));
        expect(tester.getSize(box).width, lessThanOrEqualTo(122.5),
            reason: '$label must fit its chip at 360dp');
      }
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
      // Padding = max(measured 146, computed 80+16+48) + 20 = 166.
      // (The measured dock is 146, not the nominal 144: the NavigationBar
      // renders 80dp, but its own SafeArea keeps a 2dp sliver of the
      // system inset — the max() floor absorbs such geometry surprises.)
      final list = tester.widget<ListView>(find.byType(ListView).first);
      expect((list.padding as EdgeInsets).bottom,
          greaterThanOrEqualTo(164));
    });

    testWidgets('popular star has a 48x48 tap target and turns solid cobalt',
        (tester) async {
      await pumpHome(tester);
      final starButton = find.byTooltip('প্রিয়').first;
      final size = tester.getSize(starButton);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
      await tester.tap(starButton);
      await tester.pumpAndSettle();
      // Exactly one solid star now: the favorited Popular tile (the nav
      // Favorites destination is unselected, so it shows the outline).
      expect(find.byIcon(Icons.star), findsOneWidget);
      final icon = tester.widget<Icon>(find.byIcon(Icons.star));
      expect(icon.size, 26);
      expect(icon.color,
          buildTheme(Brightness.dark).colorScheme.primary);
    });

    testWidgets('"সব দেখুন" scrolls the Home list to the categories section',
        (tester) async {
      await pumpHome(tester);
      expect(find.text('সব দেখুন'), findsOneWidget);
      // The link sits below the fold (after the Popular tiles) — bring it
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

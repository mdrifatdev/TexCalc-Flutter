// Widget tests for the minimal dashboard Home tab after the 2026-12-04
// design-feedback round: 16dp header gap, two short stat chips (no
// Offline chip, no truncation), Popular calculators (recently used first,
// curated fallback), compact category grid (12dp gutters, 56dp glyphs),
// measured bottom padding so the last grid row clears the floating dock,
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
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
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
    testWidgets('header has a 16dp gap and a readable tagline',
        (tester) async {
      await pumpHome(tester);
      final list = tester.widget<ListView>(find.byType(ListView).first);
      expect((list.padding as EdgeInsets).top, 16);
      final tagline = tester.widget<Text>(
          find.text('টেক্সটাইল ইঞ্জিনিয়ারিং ক্যালকুলেটর'));
      expect(tagline.style?.fontSize, 12);
      expect(tagline.style?.fontWeight, FontWeight.w600);
    });

    testWidgets('AppBar language and theme actions share one 40x40 style',
        (tester) async {
      await pumpHome(tester);
      final enButton = find.descendant(
          of: find.byType(AppBar), matching: find.byType(TextButton));
      final themeButton = find.descendant(
          of: find.byType(AppBar), matching: find.byType(IconButton));
      expect(enButton, findsOneWidget);
      expect(themeButton, findsOneWidget);
      expect(tester.getSize(enButton), const Size(40, 40));
      expect(tester.getSize(themeButton), const Size(40, 40));
    });

    for (final brightness in [Brightness.dark, Brightness.light]) {
      testWidgets(
          'stat chips show full short text, no truncation, no Offline chip ($brightness)',
          (tester) async {
        await pumpHome(tester, brightness: brightness);
        expect(find.text('স্বাগতম'), findsOneWidget);
        expect(find.text('আজ কী হিসাব করবেন?'), findsOneWidget);
        expect(find.text('63 ক্যালকু.'), findsOneWidget);
        expect(find.text('12 বিভাগ'), findsOneWidget);
        expect(find.text('অফলাইন'), findsNothing);
        for (final label in ['63 ক্যালকু.', '12 বিভাগ']) {
          final para = tester.renderObject<RenderParagraph>(find.text(label));
          expect(para.didExceedMaxLines, isFalse,
              reason: '$label must not truncate in $brightness');
        }
      });
    }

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

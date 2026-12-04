// Widget tests for the minimal dashboard Home tab: restrained header,
// flat stat strip, quick-access Favorites/History cards, and the compact
// category grid (3 columns on phones, 4 on wide screens) with all 12
// categories. The floating white nav dock is covered by nav_bar_test.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:texcalc/core/providers.dart';
import 'package:texcalc/pages/home_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpHome(
    WidgetTester tester, {
    Size size = const Size(390, 844),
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
          theme: buildTheme(Brightness.dark),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('minimal dashboard home tab', () {
    testWidgets('shows greeting, stat strip and offline chip', (tester) async {
      await pumpHome(tester);
      expect(find.text('স্বাগতম'), findsOneWidget);
      expect(find.text('আজ কী হিসাব করবেন?'), findsOneWidget);
      expect(find.text('63 ক্যালকুলেটর'), findsOneWidget);
      expect(find.text('12 বিভাগসমূহ'), findsOneWidget);
      expect(find.text('অফলাইন'), findsOneWidget);
    });

    testWidgets('compact grid has all 12 categories in 3 columns on phones',
        (tester) async {
      await pumpHome(tester);
      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 3);
      final childDelegate =
          grid.childrenDelegate as SliverChildBuilderDelegate;
      expect(childDelegate.childCount, 12);
      // First row is visible; a bottom-row title renders after scrolling.
      expect(find.text('স্পিনিং'), findsOneWidget);
      await tester.ensureVisible(find.text('আই.ই.'));
      await tester.pumpAndSettle();
      expect(find.text('আই.ই.'), findsOneWidget);
      // Count text in the category hue under each tile.
      expect(find.text('11 ক্যালকুলেটর'), findsWidgets);
    });

    testWidgets('wide screens get a 4-column grid', (tester) async {
      await pumpHome(tester, size: const Size(800, 600));
      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 4);
    });

    testWidgets('tapping a category opens the category page',
        (tester) async {
      await pumpHome(tester);
      await tester.tap(find.text('স্পিনিং'));
      await tester.pumpAndSettle();
      expect(find.text('cat:spinning'), findsOneWidget);
    });

    testWidgets('quick-access Favorites card switches to the Favorites tab',
        (tester) async {
      await pumpHome(tester);
      // The star icon is unique to the quick-access card on the Home tab
      // (the nav bar shows star_border while Home is selected).
      await tester.tap(find.byIcon(Icons.star));
      await tester.pumpAndSettle();
      expect(
        find.text('এখনো কোনো প্রিয় নেই — ক্যালকুলেটরের পাশের তারকা চাপুন'),
        findsOneWidget,
      );
    });

    testWidgets('quick-access cards show live favorite/history counts',
        (tester) async {
      await pumpHome(tester, mockPrefs: {
        'texcalc-favorites': ['sp-count', 'wv-gsm'],
      });
      // Favorites pill shows 2; History pill shows 0.
      expect(find.text('2'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('home search filters inline and clearing restores the grid',
        (tester) async {
      await pumpHome(tester);
      await tester.enterText(
          find.byKey(const ValueKey('homeSearchField')), 'gsm');
      await tester.pumpAndSettle();
      // Grid replaced by results; category tiles are gone.
      expect(find.byType(GridView), findsNothing);
      expect(find.text('স্পিনিং'), findsNothing);
      await tester.tap(find.byTooltip('মুছুন'));
      await tester.pumpAndSettle();
      expect(find.byType(GridView), findsOneWidget);
      expect(find.text('স্পিনিং'), findsOneWidget);
    });
  });
}

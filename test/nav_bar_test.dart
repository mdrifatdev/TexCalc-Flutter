// Widget tests for the floating white nav dock: four tabs (Home /
// Favorites / History / Search — reordered in round 4 so Search is last),
// a white pill-shaped floating bar in both themes, and a live-search
// Search tab that reuses the shared search.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:texcalc/core/providers.dart';
import 'package:texcalc/pages/home_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpHome(WidgetTester tester, Brightness brightness) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: buildTheme(brightness),
          home: const HomePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('floating white nav dock', () {
    testWidgets('shell shows four destinations in order', (tester) async {
      await pumpHome(tester, Brightness.dark);
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.destinations.length, 4);
      expect(
        bar.destinations
            .map((d) => (d as NavigationDestination).label)
            .toList(),
        // Round 4 order: Home, Favorites, History, Search.
        ['হোম', 'প্রিয়', 'ইতিহাস', 'খুঁজুন'],
      );
    });

    testWidgets('each tab tap shows its tab; Search autofocus works at index 3',
        (tester) async {
      await pumpHome(tester, Brightness.dark);
      // Favorites (index 1): friendly empty state.
      await tester.tap(find.text('প্রিয়'));
      await tester.pumpAndSettle();
      expect(find.text('এখনো কোনো প্রিয় নেই — ক্যালকুলেটরের পাশের তারকা চাপুন'),
          findsOneWidget);
      // History (index 2): friendly empty state.
      await tester.tap(find.text('ইতিহাস'));
      await tester.pumpAndSettle();
      expect(find.text('এখনো কোনো হিসাব করা হয়নি'), findsOneWidget);
      // Search (index 3): guidance + the field autofocuses (the
      // autofocus keys off the tab index, so the reorder must move it).
      await tester.tap(find.text('খুঁজুন'));
      await tester.pumpAndSettle();
      expect(find.text('ক্যালকুলেটরের নাম লিখে খুঁজুন'), findsOneWidget);
      expect(find.byKey(const ValueKey('searchTabField')), findsOneWidget);
      final field = tester
          .widget<TextField>(find.byKey(const ValueKey('searchTabField')));
      expect(field.focusNode?.hasFocus, isTrue,
          reason: 'Search must autofocus at its new index 3');
      // Back to Home (index 0): the dashboard greeting returns.
      await tester.tap(find.text('হোম'));
      await tester.pumpAndSettle();
      expect(find.text('স্বাগতম'), findsOneWidget);
    });

    testWidgets('nav bar is a white pill in both themes', (tester) async {
      for (final brightness in [Brightness.dark, Brightness.light]) {
        await pumpHome(tester, brightness);
        // The dock container: white fill, fully rounded (pill), shadow.
        // Round 4: slightly translucent white (0.85) so the blur behind
        // it shows through as frosted glass.
        final dock = find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).color ==
                  Colors.white.withValues(alpha: 0.85) &&
              (w.decoration as BoxDecoration).borderRadius ==
                  BorderRadius.circular(999),
        );
        expect(dock, findsOneWidget,
            reason: 'white pill dock in $brightness theme');
        final decoration =
            (tester.widget<Container>(dock).decoration as BoxDecoration);
        expect(decoration.boxShadow, isNotEmpty);
        // Floating: side + bottom margins around the dock.
        expect(tester.widget<Container>(dock).margin,
            const EdgeInsets.fromLTRB(16, 0, 16, 16));
      }
    });

    testWidgets('tapping Search opens the search tab', (tester) async {
      await pumpHome(tester, Brightness.dark);
      // Guidance empty state is unique to the Search tab.
      expect(find.text('ক্যালকুলেটরের নাম লিখে খুঁজুন'), findsNothing);
      await tester.tap(find.text('খুঁজুন'));
      await tester.pumpAndSettle();
      expect(find.text('ক্যালকুলেটরের নাম লিখে খুঁজুন'), findsOneWidget);
      expect(find.byKey(const ValueKey('searchTabField')), findsOneWidget);
    });

    testWidgets('search tab live-filters calculators as you type',
        (tester) async {
      await pumpHome(tester, Brightness.dark);
      await tester.tap(find.text('খুঁজুন'));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byKey(const ValueKey('searchTabField')), 'gsm');
      await tester.pumpAndSettle();
      // 'GSM' appears in several calculator titles (Bn + En) — but
      // the keyword search now returns more results, so the Latin-GSM
      // titles sit below the fold and only the Bn 'জিএসএম' titles are
      // in the first viewport; scroll to reach a Latin one.
      expect(find.textContaining('জিএসএম'), findsWidgets);
      await tester.dragUntilVisible(
        find.text('স্যাম্পল GSM'),
        find.byType(ListView),
        const Offset(0, -400),
      );
      expect(find.text('স্যাম্পল GSM'), findsOneWidget);
      expect(find.text('কোনো ফলাফল পাওয়া যায়নি'), findsNothing);
    });

    testWidgets('search tab shows guided no-results state', (tester) async {
      await pumpHome(tester, Brightness.dark);
      await tester.tap(find.text('খুঁজুন'));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byKey(const ValueKey('searchTabField')), 'zzzzqqq');
      await tester.pumpAndSettle();
      expect(find.text('কোনো ফলাফল পাওয়া যায়নি'), findsOneWidget);
    });

    testWidgets('clearing the search shows the guidance again',
        (tester) async {
      await pumpHome(tester, Brightness.dark);
      await tester.tap(find.text('খুঁজুন'));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byKey(const ValueKey('searchTabField')), 'gsm');
      await tester.pumpAndSettle();
      // Keyword search returns more results now, so the first viewport
      // shows the Bn 'জিএসএম' titles (Latin-GSM titles are below it).
      expect(find.textContaining('জিএসএম'), findsWidgets);
      await tester.enterText(find.byKey(const ValueKey('searchTabField')), '');
      await tester.pumpAndSettle();
      expect(find.text('ক্যালকুলেটরের নাম লিখে খুঁজুন'), findsOneWidget);
    });

    testWidgets('nav labels are 13sp in both themes', (tester) async {
      for (final brightness in [Brightness.dark, Brightness.light]) {
        await pumpHome(tester, brightness);
        final theme = tester.widget<NavigationBarTheme>(
            find.byType(NavigationBarTheme).first);
        final selectedStyle = theme.data.labelTextStyle!
            .resolve({WidgetState.selected});
        expect(selectedStyle?.fontSize, 13,
            reason: 'nav labels are 13sp in $brightness');
      }
    });
  });
}

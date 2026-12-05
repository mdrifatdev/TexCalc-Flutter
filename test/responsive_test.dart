// Cross-device / responsive UI audit (v1.0.21 → v1.0.22): the UI must
// look good on ANY device. Viewport matrix — small phone 320×640,
// 360×800 (the user's phone class), 390×844, 412×915, small tablet
// 600×1024, tablet 768×1024 and 800×1280, plus landscape 800×360 and
// 1280×800 — over Home (all 4 tabs), a category page, all 4 calculator
// page types and the intro, in both themes and both languages, at
// 1.0×/1.3×/2.0× text scale, with 3-button-nav and notch insets and a
// keyboard-open landscape case. Written test-first: every real break
// below FAILS on the pre-fix tree (see the fix notes at each group).
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:texcalc/core/providers.dart';
import 'package:texcalc/pages/calculator_page.dart';
import 'package:texcalc/pages/category_page.dart';
import 'package:texcalc/pages/home_page.dart';
import 'package:texcalc/pages/intro_page.dart';
import 'package:texcalc/widgets/widgets.dart';

/// Sets the tester viewport (logical size == physical size at DPR 1)
/// and optional system insets (3-button nav, notch). Call inside a
/// pump helper; the tearDowns restore the defaults.
void _setViewport(
  WidgetTester tester,
  Size size, {
  double bottomInset = 0,
  double leftInset = 0,
  double rightInset = 0,
  double topInset = 0,
}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  if (bottomInset > 0 || leftInset > 0 || rightInset > 0 || topInset > 0) {
    final pad = FakeViewPadding(
      bottom: bottomInset,
      left: leftInset,
      right: rightInset,
      top: topInset,
    );
    tester.view.padding = pad;
    tester.view.viewPadding = pad;
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
  }
}

/// Mirrors main(): mock prefs, then load persisted state before the
/// first frame. The offline snackbar is suppressed (seen) so it never
/// covers the list during dragUntilVisible.
Future<ProviderContainer> _container(Map<String, Object> mockPrefs) async {
  SharedPreferences.setMockInitialValues(mockPrefs);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
  );
  await container.read(decimalsProvider.notifier).load(prefs);
  await container.read(localeProvider.notifier).load(prefs);
  await container.read(favoritesProvider.notifier).load(prefs);
  await container.read(historyProvider.notifier).load(prefs);
  return container;
}

/// Wraps [child] with the theme + text scale + keyboard insets the
/// real app gets from the OS.
Widget _themedApp({
  required Widget child,
  required Brightness brightness,
  double textScale = 1.0,
  double keyboardInset = 0,
}) {
  return MaterialApp(
    theme: buildTheme(brightness),
    builder: (context, c) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
        viewInsets: EdgeInsets.only(bottom: keyboardInset),
      ),
      child: c!,
    ),
    home: child,
  );
}

Future<void> pumpHomeResponsive(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  Brightness brightness = Brightness.dark,
  String lang = 'bn',
  double textScale = 1.0,
  double bottomInset = 0,
  double leftInset = 0,
  double rightInset = 0,
  double keyboardInset = 0,
}) async {
  _setViewport(tester, size,
      bottomInset: bottomInset, leftInset: leftInset, rightInset: rightInset);
  final container = await _container({
    'texcalc-lang': lang,
    'texcalc-offline-seen': true,
  });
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
        builder: (context, c) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            viewInsets: EdgeInsets.only(bottom: keyboardInset),
          ),
          child: c!,
        ),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> pumpCalcResponsive(
  WidgetTester tester,
  String calcId, {
  Size size = const Size(390, 844),
  Brightness brightness = Brightness.dark,
  String lang = 'bn',
  double textScale = 1.0,
  double bottomInset = 0,
  double leftInset = 0,
  double rightInset = 0,
  double keyboardInset = 0,
}) async {
  _setViewport(tester, size,
      bottomInset: bottomInset, leftInset: leftInset, rightInset: rightInset);
  final container = await _container({'texcalc-lang': lang});
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: _themedApp(
        brightness: brightness,
        textScale: textScale,
        keyboardInset: keyboardInset,
        child: CalculatorPage(calcId: calcId),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Pumps a calculator page on top of a dummy home route, so the AppBar
/// shows a real back button — a page pumped as `home:` never can pop,
/// so find.byType(BackButton) comes up empty.
Future<void> pumpCalcWithBackStack(
  WidgetTester tester,
  String calcId, {
  Size size = const Size(390, 844),
  Brightness brightness = Brightness.dark,
  String lang = 'bn',
  double leftInset = 0,
}) async {
  _setViewport(tester, size, leftInset: leftInset);
  final container = await _container({'texcalc-lang': lang});
  final router = GoRouter(
    routes: [
      GoRoute(
          path: '/',
          builder: (_, __) => const Scaffold(body: Text('home'))),
      GoRoute(
        path: '/calc/:id',
        builder: (_, s) => CalculatorPage(calcId: s.pathParameters['id']!),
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
  router.push('/calc/$calcId');
  await tester.pumpAndSettle();
}

Future<void> pumpCategoryResponsive(
  WidgetTester tester,
  String categoryId, {
  Size size = const Size(390, 844),
  Brightness brightness = Brightness.dark,
  String lang = 'bn',
  double textScale = 1.0,
}) async {
  _setViewport(tester, size);
  final container = await _container({'texcalc-lang': lang});
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: _themedApp(
        brightness: brightness,
        textScale: textScale,
        child: CategoryPage(categoryId: categoryId),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> pumpIntroResponsive(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  Brightness brightness = Brightness.dark,
  String lang = 'bn',
  double textScale = 1.0,
}) async {
  _setViewport(tester, size);
  final container = await _container({'texcalc-lang': lang});
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: _themedApp(
        brightness: brightness,
        textScale: textScale,
        child: IntroPage(onFinished: () {}),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Drags the first ListView down in steps until [target] is visible,
/// then a few more drags to reach the absolute bottom. Throws if the
/// target never appears (which is itself a failure worth surfacing).
Future<void> scrollToBottom(
  WidgetTester tester,
  Finder target, {
  int extraDrags = 4,
}) async {
  await tester.dragUntilVisible(
    target,
    find.byType(ListView).first,
    const Offset(0, -400),
  );
  await tester.pumpAndSettle();
  for (var i = 0; i < extraDrags; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Fails if any layout exception (RenderFlex overflow, etc.) was
/// thrown while building, scrolling or settling the pumped screen.
void expectNoOverflow(WidgetTester tester, String label) {
  expect(tester.takeException(), isNull, reason: label);
}

/// True when the Text found by [finder] was actually truncated on
/// screen (ellipsis shown) — the widget still carries the full string,
/// so find.text alone cannot see truncation.
bool textTruncated(WidgetTester tester, Finder finder) {
  final obj = tester.renderObject(finder);
  return obj is RenderParagraph && obj.didExceedMaxLines;
}

/// The white pill dock (same predicate as home_dashboard_test.dart).
Finder dockFinder() => find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).color ==
              Colors.white.withValues(alpha: 0.85) &&
          (w.decoration as BoxDecoration).borderRadius ==
              BorderRadius.circular(999),
    );

/// Taps a bottom-nav tab by its label text.
Future<void> tapNavTab(WidgetTester tester, String label) async {
  await tester.tap(find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  ));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const portraitSizes = [
    Size(320, 640),
    Size(360, 800),
    Size(390, 844),
    Size(412, 915),
    Size(600, 1024),
    Size(768, 1024),
    Size(800, 1280),
  ];

  group('size matrix — no overflow (Bangla, dark, 1.0x)', () {
    for (final size in portraitSizes) {
      testWidgets('Home at ${size.width.toInt()}dp', (tester) async {
        await pumpHomeResponsive(tester, size: size);
        await scrollToBottom(tester, find.text('আই.ই.'));
        expectNoOverflow(tester, 'Home ${size.width}dp');
      });

      testWidgets('generic calculator (wv-gsm) at ${size.width.toInt()}dp',
          (tester) async {
        await pumpCalcResponsive(tester, 'wv-gsm', size: size);
        await scrollToBottom(tester, find.text('ফর্মুলা ভুল? জানান'));
        expectNoOverflow(tester, 'wv-gsm ${size.width}dp');
      });

      testWidgets('unit converter at ${size.width.toInt()}dp',
          (tester) async {
        await pumpCalcResponsive(tester, 'co-unit', size: size);
        await scrollToBottom(tester, find.text('ফর্মুলা ভুল? জানান'));
        expectNoOverflow(tester, 'co-unit ${size.width}dp');
      });
    }

    // The remaining screens at a spread of sizes (not every size —
    // the matrix above already covers the shared scaffolding).
    for (final size in [
      const Size(320, 640),
      const Size(360, 800),
      const Size(600, 1024),
      const Size(800, 1280),
    ]) {
      testWidgets('category page at ${size.width.toInt()}dp',
          (tester) async {
        await pumpCategoryResponsive(tester, 'spinning', size: size);
        // Short list (~11 tiles): fixed drags reach the bottom.
        for (var i = 0; i < 8; i++) {
          await tester.drag(find.byType(ListView).first, const Offset(0, -400));
          await tester.pump();
        }
        await tester.pumpAndSettle();
        expectNoOverflow(tester, 'category ${size.width}dp');
      });

      testWidgets('count converter at ${size.width.toInt()}dp',
          (tester) async {
        await pumpCalcResponsive(tester, 'sp-count', size: size);
        await scrollToBottom(tester, find.text('ফর্মুলা ভুল? জানান'));
        expectNoOverflow(tester, 'sp-count ${size.width}dp');
      });

      testWidgets('AQL page at ${size.width.toInt()}dp', (tester) async {
        await pumpCalcResponsive(tester, 'tt-aql', size: size);
        await scrollToBottom(tester, find.text('ফর্মুলা ভুল? জানান'));
        expectNoOverflow(tester, 'tt-aql ${size.width}dp');
      });
    }
  });

  group('tablet / wide — content must not stretch full-width', () {
    testWidgets('Home: grid tiles + dock stay bounded at 800dp', (tester) async {
      await pumpHomeResponsive(tester, size: const Size(800, 1280));
      await scrollToGrid(tester);
      // The category grid must use 4 columns on a wide screen…
      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 4, reason: '800dp grid columns');
      // …and the tiles must not stretch: a tile stays near the
      // max-width column size (~151dp), not the full-width ~183dp.
      // (The first Card in the tree is a Popular row card, not a grid
      // tile — measure a GridView descendant.)
      final tile = tester.getRect(find
          .descendant(of: find.byType(GridView), matching: find.byType(Card))
          .first);
      expect(tile.width, lessThanOrEqualTo(160),
          reason: 'grid tile width at 800dp: ${tile.width}');
      // The floating dock is a centred pill, not a full-width bar.
      final dock = tester.getRect(dockFinder());
      expect(dock.width, lessThanOrEqualTo(560),
          reason: 'dock width at 800dp: ${dock.width}');
      expect(dock.left, greaterThan(100),
          reason: 'dock must be centred, not full-bleed');
      expectNoOverflow(tester, 'Home 800dp wide');
    });

    testWidgets('calculator: content column capped at ~640dp at 800dp',
        (tester) async {
      await pumpCalcResponsive(tester, 'wv-gsm', size: const Size(800, 1280));
      final card = tester.getRect(find.byType(CalculateCard));
      expect(card.width, lessThanOrEqualTo(672),
          reason: 'CalculateCard width at 800dp: ${card.width}');
      expect(card.left, greaterThan(50),
          reason: 'calculator content must be centred');
      expectNoOverflow(tester, 'wv-gsm 800dp wide');
    });

    testWidgets('calculator: content column capped at ~640dp at 768dp',
        (tester) async {
      await pumpCalcResponsive(tester, 'wv-gsm', size: const Size(768, 1024));
      final card = tester.getRect(find.byType(CalculateCard));
      expect(card.width, lessThanOrEqualTo(672),
          reason: 'CalculateCard width at 768dp: ${card.width}');
      expectNoOverflow(tester, 'wv-gsm 768dp wide');
    });

    testWidgets('category page: banner + rows capped at ~640dp at 800dp',
        (tester) async {
      await pumpCategoryResponsive(tester, 'spinning',
          size: const Size(800, 1280));
      final tile = tester.getRect(find.byType(ListTile).first);
      expect(tile.width, lessThanOrEqualTo(672),
          reason: 'category row width at 800dp: ${tile.width}');
      expectNoOverflow(tester, 'category 800dp wide');
    });

    testWidgets('600dp: grid stays 3 columns, dock stays a pill',
        (tester) async {
      await pumpHomeResponsive(tester, size: const Size(600, 1024));
      await scrollToGrid(tester);
      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 3, reason: '600dp grid columns');
      final dock = tester.getRect(dockFinder());
      expect(dock.width, lessThanOrEqualTo(560),
          reason: 'dock width at 600dp: ${dock.width}');
      expectNoOverflow(tester, 'Home 600dp');
    });
  });

  group('landscape', () {
    for (final size in [const Size(800, 360), const Size(1280, 800)]) {
      testWidgets('Home landscape ${size.width.toInt()}x${size.height.toInt()}',
          (tester) async {
        await pumpHomeResponsive(tester, size: size);
        await scrollToBottom(tester, find.text('আই.ই.'));
        expectNoOverflow(tester, 'Home landscape $size');
        // The dock must not cover the last grid row.
        final dockTop = tester.getRect(dockFinder()).top;
        final tileBottom =
            tester.getRect(find.byType(Card).last).bottom;
        expect(tileBottom, lessThan(dockTop),
            reason: 'last tile clears the dock in landscape $size');
      });

      testWidgets(
          'generic calculator landscape ${size.width.toInt()}x${size.height.toInt()}',
          (tester) async {
        await pumpCalcResponsive(tester, 'wv-gsm', size: size);
        await scrollToBottom(tester, find.text('ফর্মুলা ভুল? জানান'));
        expectNoOverflow(tester, 'wv-gsm landscape $size');
      });

      testWidgets(
          'unit converter landscape ${size.width.toInt()}x${size.height.toInt()}',
          (tester) async {
        await pumpCalcResponsive(tester, 'co-unit', size: size);
        await scrollToBottom(tester, find.text('ফর্মুলা ভুল? জানান'));
        expectNoOverflow(tester, 'co-unit landscape $size');
      });
    }

    testWidgets('landscape + keyboard: result visible, inputs reachable',
        (tester) async {
      await pumpCalcResponsive(tester, 'wv-gsm',
          size: const Size(800, 360), keyboardInset: 200);
      // The result card is reachable at the top…
      expect(find.byType(ResultCard), findsOneWidget);
      expect(tester.takeException(), isNull);
      // …and the inputs are reachable by scrolling, with no overflow.
      await tester.dragUntilVisible(
        find.byType(CalculateCard),
        find.byType(ListView),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NumField), findsWidgets);
      expectNoOverflow(tester, 'wv-gsm landscape + keyboard');
    });

    testWidgets('landscape notch: AppBar back button clears the cutout',
        (tester) async {
      await pumpCalcWithBackStack(tester, 'wv-gsm',
          size: const Size(800, 360), leftInset: 44);
      final back = tester.getRect(find.byType(BackButton));
      expect(back.left, greaterThanOrEqualTo(44),
          reason: 'back button under the notch: left=${back.left}');
      expectNoOverflow(tester, 'wv-gsm landscape notch');
    });
  });

  group('text scales — Bangla (longest text)', () {
    for (final size in [const Size(320, 640), const Size(360, 800)]) {
      testWidgets('Home at ${size.width.toInt()}dp, 2.0x', (tester) async {
        await pumpHomeResponsive(tester, size: size, textScale: 2.0);
        await scrollToBottom(tester, find.text('আই.ই.'));
        expectNoOverflow(tester, 'Home ${size.width}dp @2.0x');
        // The nav labels must still fit their destinations.
        final nav = tester.getRect(find.byType(NavigationBar));
        expect(nav.width, lessThanOrEqualTo(size.width));
      });

      testWidgets('generic calculator at ${size.width.toInt()}dp, 2.0x',
          (tester) async {
        await pumpCalcResponsive(tester, 'wv-gsm',
            size: size, textScale: 2.0);
        await scrollToBottom(tester, find.text('ফর্মুলা ভুল? জানান'));
        expectNoOverflow(tester, 'wv-gsm ${size.width}dp @2.0x');
        await expectValueUnitOneLineAt(tester, '146.47', 'g/m²');
      });

      testWidgets('unit converter at ${size.width.toInt()}dp, 2.0x',
          (tester) async {
        await pumpCalcResponsive(tester, 'co-unit',
            size: size, textScale: 2.0);
        await scrollToBottom(tester, find.text('ফর্মুলা ভুল? জানান'));
        expectNoOverflow(tester, 'co-unit ${size.width}dp @2.0x');
      });

      testWidgets('count converter at ${size.width.toInt()}dp, 2.0x',
          (tester) async {
        await pumpCalcResponsive(tester, 'sp-count',
            size: size, textScale: 2.0);
        await scrollToBottom(tester, find.text('ফর্মুলা ভুল? জানান'));
        expectNoOverflow(tester, 'sp-count ${size.width}dp @2.0x');
      });
    }

    testWidgets('Home at 360dp, 1.3x', (tester) async {
      await pumpHomeResponsive(tester,
          size: const Size(360, 800), textScale: 1.3);
      await scrollToBottom(tester, find.text('আই.ই.'));
      expectNoOverflow(tester, 'Home 360dp @1.3x');
    });

    testWidgets('generic calculator at 600dp, 1.3x', (tester) async {
      await pumpCalcResponsive(tester, 'wv-gsm',
          size: const Size(600, 1024), textScale: 1.3);
      await scrollToBottom(tester, find.text('ফর্মুলা ভুল? জানান'));
      expectNoOverflow(tester, 'wv-gsm 600dp @1.3x');
    });

    testWidgets('offline badge never truncates at 320dp, 2.0x',
        (tester) async {
      await pumpHomeResponsive(tester,
          size: const Size(320, 640), textScale: 2.0);
      expect(textTruncated(tester, find.text('অফলাইন')), isFalse,
          reason: 'offline badge truncated at 320dp @2.0x');
      expect(textTruncated(tester, find.text('63 ক্যালকুলেটর')), isFalse,
          reason: 'stat chip truncated at 320dp @2.0x');
      expectNoOverflow(tester, 'chips 320dp @2.0x');
    });

    testWidgets('see-all row never truncates at 320dp, 2.0x',
        (tester) async {
      await pumpHomeResponsive(tester,
          size: const Size(320, 640), textScale: 2.0);
      expect(textTruncated(tester, find.text('সব দেখুন')), isFalse,
          reason: 'see-all truncated at 320dp @2.0x');
      expect(textTruncated(tester, find.text('জনপ্রিয় ক্যালকুলেটর')),
          isFalse,
          reason: 'Popular heading truncated at 320dp @2.0x');
      expectNoOverflow(tester, 'see-all 320dp @2.0x');
    });
  });

  group('small phone 320dp — tightest case', () {
    testWidgets('AppBar title + single menu fit', (tester) async {
      await pumpHomeResponsive(tester, size: const Size(320, 640));
      expect(textTruncated(tester, find.text('টেক্সটাইল ক্যালকুলেটর')),
          isFalse,
          reason: 'tagline truncated at 320dp');
      expect(find.byIcon(Icons.more_vert), findsOneWidget);
      expectNoOverflow(tester, 'AppBar 320dp');
    });

    testWidgets('sticky strip: 52px, label + value fit', (tester) async {
      await pumpCalcResponsive(tester, 'wv-gsm', size: const Size(320, 640));
      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(find.byType(StickyResultStrip), findsOneWidget);
      final strip = tester.getRect(find.byType(StickyResultStrip));
      expect(strip.height, 52, reason: 'strip height at 320dp');
      expect(
          textTruncated(
              tester,
              find.descendant(
                  of: find.byType(StickyResultStrip),
                  matching: find.text('জিএসএম'))),
          isFalse,
          reason: 'strip label truncated at 320dp');
      expectNoOverflow(tester, 'strip 320dp');
    });

    testWidgets('pinned bar: save + reset fit', (tester) async {
      await pumpCalcResponsive(tester, 'wv-gsm', size: const Size(320, 640));
      expect(find.text('ইতিহাসে সংরক্ষণ করুন'), findsOneWidget);
      expect(find.text('রিসেট'), findsOneWidget);
      expectNoOverflow(tester, 'pinned bar 320dp');
    });

    testWidgets('all 4 tabs render at 320dp', (tester) async {
      await pumpHomeResponsive(tester, size: const Size(320, 640));
      await tapNavTab(tester, 'প্রিয়');
      expect(find.text('প্রিয়'), findsWidgets);
      await tapNavTab(tester, 'ইতিহাস');
      expect(find.text('ইতিহাস'), findsWidgets);
      await tapNavTab(tester, 'খুঁজুন');
      expect(find.byType(TextField), findsWidgets);
      await tapNavTab(tester, 'হোম');
      expect(find.text('টেক্সটাইল ক্যালকুলেটর'), findsOneWidget);
      expectNoOverflow(tester, 'tabs 320dp');
    });
  });

  group('light theme + English spot checks', () {
    testWidgets('Home light, English, 768dp', (tester) async {
      await pumpHomeResponsive(tester,
          size: const Size(768, 1024),
          brightness: Brightness.light,
          lang: 'en');
      await scrollToBottom(tester, find.text('IE'));
      expectNoOverflow(tester, 'Home light en 768dp');
    });

    testWidgets('generic light, English, 360dp', (tester) async {
      await pumpCalcResponsive(tester, 'wv-gsm',
          size: const Size(360, 800),
          brightness: Brightness.light,
          lang: 'en');
      await scrollToBottom(tester, find.text('Formula wrong? Let us know'));
      expectNoOverflow(tester, 'wv-gsm light en 360dp');
    });

    testWidgets('unit converter light, English, 360dp, 2.0x', (tester) async {
      await pumpCalcResponsive(tester, 'co-unit',
          size: const Size(360, 800),
          brightness: Brightness.light,
          lang: 'en',
          textScale: 2.0);
      await scrollToBottom(tester, find.text('Formula wrong? Let us know'));
      expectNoOverflow(tester, 'co-unit light en 360dp @2.0x');
      await expectValueUnitOneLineAt(tester, '109.36', 'yd');
    });
  });

  group('density / safe areas — dock clearance on the new page order', () {
    testWidgets('Home: last tile clears the dock at 48dp inset, 360dp',
        (tester) async {
      await pumpHomeResponsive(tester,
          size: const Size(360, 800), bottomInset: 48);
      await scrollToBottom(tester, find.text('আই.ই.'));
      final dockTop = tester.getRect(dockFinder()).top;
      final tileBottom = tester.getRect(find.byType(Card).last).bottom;
      expect(tileBottom, lessThan(dockTop),
          reason: 'last tile under the dock at 48dp inset');
      expectNoOverflow(tester, 'Home 48dp inset');
    });

    testWidgets('Home: last tile clears the dock at 48dp inset, 600dp',
        (tester) async {
      await pumpHomeResponsive(tester,
          size: const Size(600, 1024), bottomInset: 48);
      await scrollToBottom(tester, find.text('আই.ই.'));
      final dockTop = tester.getRect(dockFinder()).top;
      final tileBottom = tester.getRect(find.byType(Card).last).bottom;
      expect(tileBottom, lessThan(dockTop),
          reason: 'last tile under the dock at 600dp 48dp inset');
      expectNoOverflow(tester, 'Home 600dp 48dp inset');
    });

    testWidgets('generic: report link clears the bar at 48dp inset, 600dp',
        (tester) async {
      await pumpCalcResponsive(tester, 'wv-gsm',
          size: const Size(600, 1024), bottomInset: 48);
      await scrollToBottom(tester, find.text('ফর্মুলা ভুল? জানান'));
      final reportBottom =
          tester.getRect(find.text('ফর্মুলা ভুল? জানান')).bottom;
      final resetTop = tester.getRect(find.text('রিসেট')).top;
      expect(reportBottom, lessThan(resetTop),
          reason: 'formula card under the bar at 600dp 48dp inset');
      expectNoOverflow(tester, 'wv-gsm 600dp 48dp inset');
    });
  });

  group('intro page', () {
    for (final size in [
      const Size(320, 640),
      const Size(768, 1024),
      const Size(800, 360),
    ]) {
      testWidgets('intro at ${size.width.toInt()}x${size.height.toInt()}',
          (tester) async {
        await pumpIntroResponsive(tester, size: size);
        expect(find.text('এড়িয়ে যান'), findsOneWidget);
        expectNoOverflow(tester, 'intro $size');
      });
    }

    testWidgets('intro page 2 + 3 at 320dp, 2.0x', (tester) async {
      await pumpIntroResponsive(tester,
          size: const Size(320, 640), textScale: 2.0);
      await tester.tap(find.text('পরেরটি'));
      await tester.pumpAndSettle();
      expectNoOverflow(tester, 'intro p2 320dp @2.0x');
      await tester.tap(find.text('পরেরটি'));
      await tester.pumpAndSettle();
      expectNoOverflow(tester, 'intro p3 320dp @2.0x');
    });
  });
}

/// Scrolls the Home list until the category grid is built (same as
/// home_dashboard_test.dart).
Future<void> scrollToGrid(WidgetTester tester) async {
  await tester.dragUntilVisible(
    find.text('আই.ই.'),
    find.byType(ListView).first,
    const Offset(0, -400),
  );
  await tester.pumpAndSettle();
}

/// The unit sits on the same line as the value: its vertical span is
/// inside the value's vertical span (same check as reorder_test.dart).
/// The caller usually scrolled to the bottom first, which disposes the
/// result card (a ListView drops off-screen children) — scroll it back
/// into view before measuring, or the finders come up empty.
Future<void> expectValueUnitOneLineAt(
    WidgetTester tester, String value, String unit) async {
  await tester.dragUntilVisible(
    find.byType(ResultCard),
    find.byType(ListView).first,
    const Offset(0, 400),
  );
  await tester.pumpAndSettle();
  final card = find.byType(ResultCard);
  final valueRect = tester.getRect(
      find.descendant(of: card, matching: find.text(value)));
  final unitRect = tester.getRect(
      find.descendant(of: card, matching: find.text(unit)));
  expect(unitRect.top, greaterThanOrEqualTo(valueRect.top - 1),
      reason: '$value $unit: unit is above the value');
  expect(unitRect.bottom, lessThanOrEqualTo(valueRect.bottom + 1),
      reason: '$value $unit: unit wrapped below the value');
}

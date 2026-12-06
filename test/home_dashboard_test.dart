// Widget tests for the minimal dashboard Home tab after the 2026-12-04/05
// design-feedback rounds: 24dp header gap, 22px greeting, one-row stat
// strip ("৬৩ ক্যালকুলেটর" chip at its natural width + the compact
// "অফলাইন" badge beside it; the "১২ বিভাগসমূহ" chip was dropped in
// round 3), a single ⋮ AppBar menu holding language + dark mode +
// feedback (the full subtitle never truncates), Popular calculators
// (recently used first, curated fallback) with a "সব দেখুন ›" link
// BESIDE its heading and aligned with the cards' right edge, compact
// category grid (12dp gutters, 56dp glyphs, 0.65 glyph ratio, 22% tile
// tints), bottom padding that clears the floating dock even with a 48dp
// 3-button system nav inset, favourite stars that read at a glance
// (outline when unfavourited, filled cobalt when favourited), a real
// BackdropFilter blur + bottom fade scrim behind the dock, and the
// category filter on the search field. The floating white nav dock itself
// is covered by nav_bar_test.dart.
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

  /// The white pill dock (same predicate as nav_bar_test.dart). Round 4:
  /// slightly translucent white (0.85) so the blur behind it shows
  /// through as frosted glass.
  Finder dockFinder() => find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).color ==
                Colors.white.withValues(alpha: 0.85) &&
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
          'chips: 63 chip + compact offline badge share ONE row ($brightness)',
          (tester) async {
        await pumpHome(tester, brightness: brightness);
        expect(find.text('স্বাগতম'), findsOneWidget);
        expect(find.text('আজ কী হিসাব করবেন?'), findsOneWidget);
        expect(find.text('63 ক্যালকুলেটর'), findsOneWidget);
        expect(find.text('12 বিভাগসমূহ'), findsNothing);
        // Compact badge label (round 4): the full "অফলাইনে কাজ করে"
        // (≈201dp) could never share a row with the chip (≈210dp) on a
        // 360dp phone (418dp vs 328dp), so the badge reads "অফলাইন" now.
        expect(find.text('অফলাইন'), findsOneWidget);
        expect(find.text('অফলাইনে কাজ করে'), findsNothing);
        // Same row: chip and badge share a vertical centre, and the
        // badge sits to the RIGHT of the chip (not below the search bar).
        final chipCenter = tester.getCenter(find.text('63 ক্যালকুলেটর'));
        final badgeCenter = tester.getCenter(find.text('অফলাইন'));
        expect(badgeCenter.dy, closeTo(chipCenter.dy, 2.0),
            reason: 'chip and badge must share one row in $brightness');
        expect(badgeCenter.dx, greaterThan(chipCenter.dx),
            reason: 'badge sits beside the chip, not below it');
        // The chip label fits at its full 12px size: its FittedBox is
        // exactly the text's natural width (171.5dp), i.e. no scale-down.
        final box = find.ancestor(
            of: find.text('63 ক্যালকুলেটর'), matching: find.byType(FittedBox));
        expect(tester.getSize(box).width, closeTo(171.5, 0.5),
            reason: '63 ক্যালকুলেটর must fit at full size in $brightness');
        final badgePara =
            tester.renderObject<RenderParagraph>(find.text('অফলাইন'));
        expect(badgePara.didExceedMaxLines, isFalse,
            reason: 'offline badge must not truncate in $brightness');
      });
    }

    testWidgets(
        'chip + badge row fits on a narrow 360dp phone without truncation',
        (tester) async {
      await pumpHome(tester, size: const Size(360, 800));
      expect(find.text('63 ক্যালকুলেটর'), findsOneWidget);
      expect(find.text('12 বিভাগসমূহ'), findsNothing);
      expect(find.text('অফলাইন'), findsOneWidget);
      expect(find.text('অফলাইনে কাজ করে'), findsNothing);
      // One row at 360dp: same vertical centre, badge right of the chip.
      final chipCenter = tester.getCenter(find.text('63 ক্যালকুলেটর'));
      final badgeCenter = tester.getCenter(find.text('অফলাইন'));
      expect(badgeCenter.dy, closeTo(chipCenter.dy, 2.0));
      expect(badgeCenter.dx, greaterThan(chipCenter.dx));
      final box = find.ancestor(
          of: find.text('63 ক্যালকুলেটর'), matching: find.byType(FittedBox));
      expect(tester.getSize(box).width, closeTo(171.5, 0.5),
          reason: '63 ক্যালকুলেটর must fit at full size at 360dp');
      final badgePara =
          tester.renderObject<RenderParagraph>(find.text('অফলাইন'));
      expect(badgePara.didExceedMaxLines, isFalse,
          reason: 'offline badge must not truncate at 360dp');
      // Popular moved up: nothing sits between the search field and the
      // Popular heading except one gap — the badge no longer lives below
      // the search bar.
      final searchBottom = tester
          .getBottomLeft(find.byKey(const ValueKey('homeSearchField')))
          .dy;
      final popularTop =
          tester.getTopLeft(find.text('জনপ্রিয় ক্যালকুলেটর')).dy;
      expect(popularTop - searchBottom, lessThan(60),
          reason: 'Popular must sit close under the search field');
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
        'popular stars read at a glance: outline when unfavourited, filled cobalt when favourited',
        (tester) async {
      await pumpHome(tester);
      // No bug: the favourites provider starts EMPTY, so on a fresh
      // install every Popular tile shows an OUTLINE star — nothing looks
      // favourited. Round 3 made both states solid filled stars, which
      // is what confused the user; round 4 restores the outline.
      final outlinesBefore = find.byIcon(Icons.star_border);
      expect(outlinesBefore, findsWidgets);
      expect(find.byIcon(Icons.star), findsNothing);
      // The outline is NOT faint (round 2's complaint): full-opacity
      // onSurfaceVariant, 26dp, on a 48×48 tap target.
      final outlineIcon = tester.widget<Icon>(outlinesBefore.first);
      expect(outlineIcon.size, 26);
      expect(outlineIcon.color,
          buildTheme(Brightness.dark).colorScheme.onSurfaceVariant);
      expect(outlineIcon.color!.a, 1.0,
          reason: 'unfavourited outline must be full opacity, not faded');
      final starButton = find.byTooltip('প্রিয়').first;
      final size = tester.getSize(starButton);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
      // Tap ONE star: exactly that tile turns into a filled cobalt
      // star; the others stay outline.
      await tester.tap(starButton);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(
          tester.widget<Icon>(find.byIcon(Icons.star)).color,
          buildTheme(Brightness.dark).colorScheme.primary);
      expect(find.byIcon(Icons.star_border), findsWidgets);
    });

    testWidgets('"সব দেখুন ›" sits beside the Popular heading, right-aligned with the cards, and scrolls to categories',
        (tester) async {
      await pumpHome(tester);
      expect(find.text('সব দেখুন'), findsOneWidget);
      // Beside the heading, not below the list: its top is above the
      // first Popular tile's top (it shares the heading row).
      final seeAllTop = tester.getTopLeft(find.text('সব দেখুন')).dy;
      final firstTileTop =
          tester.getTopLeft(find.text('কাউন্ট কনভার্সন')).dy;
      expect(seeAllTop, lessThan(firstTileTop));
      // Right chevron (round 4): it navigates to the categories, so ›
      // — the down arrow read as download/expand. No down arrow left.
      expect(find.byIcon(Icons.chevron_right), findsWidgets);
      expect(find.byIcon(Icons.arrow_downward), findsNothing);
      // Right edge aligned with the cards' right edge: the chevron's
      // right edge sits at the list content's right edge (390dp viewport
      // − 16dp list padding = 374), exactly where the Popular cards end
      // — the button's right padding is 0, so nothing insets it.
      final chevronRight =
          tester.getBottomRight(find.byIcon(Icons.chevron_right).first).dx;
      expect(chevronRight, closeTo(390 - 16, 1.0),
          reason: 'see-all chevron must align with the cards\' right edge');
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

    testWidgets('real blur sits behind the dock, under the fade scrim',
        (tester) async {
      await pumpHome(tester);
      // Round 4: the fade scrim alone still let scrolling content
      // distract, so a BackdropFilter blurs the bottom 150dp too.
      final blur = find.byKey(const ValueKey('dockBlur'));
      expect(blur, findsOneWidget);
      expect(tester.getSize(blur).height, 150);
      final filter = find.ancestor(
          of: blur, matching: find.byType(BackdropFilter));
      expect(filter, findsOneWidget);
      final imageFilter =
          tester.widget<BackdropFilter>(filter).filter as dynamic;
      // sigma 10 blur (ImageFilter.blur stores it in debug output).
      expect(imageFilter.toString(), contains('10.0'),
          reason: 'dock blur must be sigma 10');
      // The blur is UNDER the fade scrim in the body Stack: the scrim
      // paints after it, so content fades as well as blurs.
      final stack = find
          .ancestor(of: blur, matching: find.byType(Stack))
          .first;
      final stackChildren = tester.widget<Stack>(stack).children;
      final blurIndex = stackChildren.indexWhere((w) =>
          w is Positioned &&
          (w.child as IgnorePointer).child is ClipRect);
      final scrimIndex = stackChildren.indexWhere((w) =>
          w is Positioned &&
          w.child is IgnorePointer &&
          (w.child as IgnorePointer).child is Container);
      expect(blurIndex, greaterThanOrEqualTo(0));
      expect(scrimIndex, greaterThan(blurIndex),
          reason: 'fade scrim must paint above the blur');
      // Taps pass through the blur layer too.
      expect(find.ancestor(of: blur, matching: find.byType(IgnorePointer)),
          findsWidgets);
      // The dock is slightly translucent (0.85 white) so the frosted
      // blur shows through it — the solid white pill hid the blur.
      final dock = dockFinder();
      expect(dock, findsOneWidget);
      expect(
          (tester.widget<Container>(dock).decoration as BoxDecoration)
              .color,
          Colors.white.withValues(alpha: 0.85));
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
      // Round 4: in dark mode the glyph is LIGHTENED by 0.10 instead
      // (a light glyph on the deeper 22% tint); in light mode it stays
      // darkened by 0.10.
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
      // Keyword search returns more results now: the first viewport
      // shows the Bn 'জিএসএম' titles (Latin-GSM titles are below it).
      expect(find.text('জিএসএম ও কভার ফ্যাক্টর'), findsWidgets);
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

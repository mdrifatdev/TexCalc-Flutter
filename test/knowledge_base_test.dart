// Knowledge Base (v1.0.31): offline Bn/En textile glossary — data
// integrity, search, category filter, page rendering at 320/360dp in
// both themes at 1.0x/2.0x, in-place expansion, and the "Open
// calculator" button (only for linked terms, navigating to the right
// calculator). The glossary must stay at 240+ terms and every
// relatedCalcId must resolve to a real calculator id.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:texcalc/core/calculators.dart';
import 'package:texcalc/core/knowledge_base.dart';
import 'package:texcalc/core/providers.dart';
import 'package:texcalc/pages/home_page.dart';
import 'package:texcalc/pages/knowledge_base_page.dart';

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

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

Future<void> _pumpKb(
  WidgetTester tester, {
  Size size = const Size(360, 800),
  Brightness brightness = Brightness.dark,
  String lang = 'bn',
  double textScale = 1.0,
}) async {
  _setViewport(tester, size);
  final container = await _container({
    'texcalc-lang': lang,
    'texcalc-offline-seen': true,
  });
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, __) => const KnowledgeBasePage()),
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
          ),
          child: c!,
        ),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpHome(
  WidgetTester tester, {
  Size size = const Size(360, 800),
  Brightness brightness = Brightness.dark,
  String lang = 'bn',
}) async {
  _setViewport(tester, size);
  final container = await _container({
    'texcalc-lang': lang,
    'texcalc-offline-seen': true,
  });
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, __) => const HomePage()),
      GoRoute(
          path: '/knowledge', builder: (_, __) => const KnowledgeBasePage()),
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

void expectNoOverflow(WidgetTester tester, String label) {
  expect(tester.takeException(), isNull, reason: label);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('data integrity', () {
    test('term count is 240-260', () {
      expect(knowledgeBaseTerms.length, greaterThanOrEqualTo(240));
      expect(knowledgeBaseTerms.length, lessThanOrEqualTo(260));
    });

    test('every term has all fields non-empty', () {
      for (final t in knowledgeBaseTerms) {
        expect(t.id, isNotEmpty, reason: 'empty id');
        expect(t.termBn.trim(), isNotEmpty, reason: 'empty termBn ${t.id}');
        expect(t.termEn.trim(), isNotEmpty, reason: 'empty termEn ${t.id}');
        expect(t.definitionBn.trim(), isNotEmpty,
            reason: 'empty definitionBn ${t.id}');
        expect(t.definitionEn.trim(), isNotEmpty,
            reason: 'empty definitionEn ${t.id}');
        expect(t.category, isNotEmpty, reason: 'empty category ${t.id}');
      }
    });

    test('no duplicate ids and no duplicate (termBn, termEn) pairs', () {
      final ids = <String>{};
      final pairs = <String>{};
      for (final t in knowledgeBaseTerms) {
        expect(ids.add(t.id), isTrue, reason: 'duplicate id ${t.id}');
        expect(pairs.add('${t.termBn}|${t.termEn}'), isTrue,
            reason: 'duplicate term pair ${t.termBn} / ${t.termEn}');
      }
    });

    test('every category is in the allowed set', () {
      final allowed = kbCategories.map((c) => c.id).toSet();
      expect(allowed.length, 12);
      for (final t in knowledgeBaseTerms) {
        expect(allowed, contains(t.category),
            reason: 'bad category ${t.category} on ${t.id}');
      }
      // Every category actually has terms (no empty bucket).
      for (final c in kbCategories) {
        expect(
          knowledgeBaseTerms.any((t) => t.category == c.id),
          isTrue,
          reason: 'empty category ${c.id}',
        );
      }
    });

    test('every relatedCalcId exists in allCalculators', () {
      final calcIds = allCalculators.map((c) => c.id).toSet();
      var linked = 0;
      for (final t in knowledgeBaseTerms) {
        if (t.relatedCalcId.isNotEmpty) {
          linked++;
          expect(calcIds, contains(t.relatedCalcId),
              reason: 'bad relatedCalcId ${t.relatedCalcId} on ${t.id}');
        }
      }
      expect(linked, greaterThan(100),
          reason: 'too few calculator links: $linked');
    });

    test('kbTermById resolves and returns null for unknown ids', () {
      expect(kbTermById('gsm')?.termEn, 'GSM');
      expect(kbTermById('aql')?.relatedCalcId, 'tt-aql');
      expect(kbTermById('no-such-term'), isNull);
    });
  });

  group('search', () {
    test('empty query returns all terms', () {
      expect(searchKbTerms('').length, knowledgeBaseTerms.length);
    });

    test('English query finds English terms', () {
      final results = searchKbTerms('twist');
      expect(results.map((t) => t.id), contains('twist'));
      expect(results.map((t) => t.id), contains('twist-factor'));
      // Every hit actually matches the query somewhere.
      for (final t in results) {
        final hay = '${t.termBn} ${t.termEn} ${t.definitionBn} '
                '${t.definitionEn}'
            .toLowerCase();
        expect(hay, contains('twist'), reason: 'bad hit ${t.id}');
      }
    });

    test('Bangla query finds Bangla terms', () {
      final results = searchKbTerms('জিএসএম');
      expect(results.map((t) => t.id), contains('gsm'));
      expect(results.map((t) => t.id), contains('knit-gsm'));
    });

    test('a word inside a definition matches', () {
      // '840' appears in the English definitions of the Ne count and
      // the hank, not in their term names.
      final results = searchKbTerms('840');
      expect(results.map((t) => t.id), contains('yarn-count-ne'));
      expect(results.map((t) => t.id), contains('hank'));
    });

    test('search is case-insensitive', () {
      expect(
        searchKbTerms('GSM').map((t) => t.id).toSet(),
        searchKbTerms('gsm').map((t) => t.id).toSet(),
      );
    });

    test('category filter returns only that category', () {
      final results = searchKbTerms('', category: 'dyeing');
      expect(results, isNotEmpty);
      expect(results.length, 27);
      for (final t in results) {
        expect(t.category, 'dyeing');
      }
      // Query + category combine.
      final filtered = searchKbTerms('ডাই', category: 'dyeing');
      expect(filtered, isNotEmpty);
      for (final t in filtered) {
        expect(t.category, 'dyeing');
      }
      final wrong = searchKbTerms('জিএসএম', category: 'dyeing');
      expect(wrong.map((t) => t.id), isNot(contains('gsm')));
    });
  });

  group('page renders — no overflow', () {
    for (final size in [const Size(360, 800), const Size(320, 640)]) {
      for (final brightness in [Brightness.light, Brightness.dark]) {
        for (final textScale in [1.0, 2.0]) {
          testWidgets(
              'KB page ${size.width.toInt()}dp '
              '${brightness == Brightness.light ? 'light' : 'dark'} '
              '${textScale}x', (tester) async {
            await _pumpKb(tester,
                size: size, brightness: brightness, textScale: textScale);
            expect(find.text('249 টি শব্দ'), findsOneWidget);
            // Scroll to the very bottom: every card must lay out.
            // (249 cards ≈ 30k px at 1.0x, more at 2.0x — the default
            // 50 drags of 500px fall short, so allow more.)
            await tester.dragUntilVisible(
              find.text('ট্রিমস'),
              find.byType(ListView).first,
              const Offset(0, -500),
              maxIteration: 300,
            );
            await tester.pumpAndSettle();
            for (var i = 0; i < 4; i++) {
              await tester.drag(
                  find.byType(ListView).first, const Offset(0, -500));
              await tester.pump();
            }
            await tester.pumpAndSettle();
            expect(find.text('ট্রিমস'), findsOneWidget);
            expectNoOverflow(
                tester, 'KB ${size.width}dp $brightness ${textScale}x');
          });
        }
      }
    }

    testWidgets('KB page in English, 360dp, light', (tester) async {
      await _pumpKb(tester,
          size: const Size(360, 800), brightness: Brightness.light, lang: 'en');
      expect(find.text('Knowledge Base'), findsOneWidget);
      expect(find.text('249 terms'), findsOneWidget);
      await tester.dragUntilVisible(
        find.text('GSM'),
        find.byType(ListView).first,
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
      expect(find.text('GSM'), findsOneWidget);
      expectNoOverflow(tester, 'KB en 360dp light');
    });
  });

  group('expand + open calculator', () {
    testWidgets('tapping a term expands its full Bn+En definition',
        (tester) async {
      await _pumpKb(tester);
      final gsm = kbTermById('gsm')!;
      // GSM is the 33rd term — scroll it into view first (the list
      // only builds visible cards).
      await tester.dragUntilVisible(
        find.text('জিএসএম'),
        find.byType(ListView).first,
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
      // Collapsed: only the Bangla preview is shown.
      expect(find.text(gsm.definitionEn), findsNothing);
      await tester.tap(find.text('জিএসএম'));
      await tester.pumpAndSettle();
      // Expanded: the full English definition appears too.
      expect(find.text(gsm.definitionEn), findsOneWidget);
      expect(find.text(gsm.definitionBn), findsOneWidget);
      // Tapping again collapses it.
      await tester.tap(find.text('জিএসএম'));
      await tester.pumpAndSettle();
      expect(find.text(gsm.definitionEn), findsNothing);
      expectNoOverflow(tester, 'expand/collapse GSM');
    });

    testWidgets('"Open calculator" appears only for linked terms',
        (tester) async {
      await _pumpKb(tester);
      await tester.dragUntilVisible(
        find.text('জিএসএম'),
        find.byType(ListView).first,
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
      // GSM links to wv-gsm: the button shows once expanded.
      await tester.tap(find.text('জিএসএম'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('kb-open-gsm')), findsOneWidget);
      expect(find.text('ক্যালকুলেটর খুলুন'), findsOneWidget);
      expectNoOverflow(tester, 'open-calculator button on linked term');
    });

    testWidgets('a term with no calculator shows no button', (tester) async {
      await _pumpKb(tester);
      // Cotton has no calculator: no button after expanding it.
      await tester.dragUntilVisible(
        find.text('তুলা'),
        find.byType(ListView).first,
        const Offset(0, -400),
        maxIteration: 200,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('তুলা'));
      await tester.pumpAndSettle();
      expect(find.text('ক্যালকুলেটর খুলুন'), findsNothing);
      expect(find.byKey(const ValueKey('kb-open-cotton')), findsNothing);
      expectNoOverflow(tester, 'no open-calculator button on unlinked term');
    });

    testWidgets('expanded card holds at 320dp, 2.0x', (tester) async {
      await _pumpKb(tester, size: const Size(320, 640), textScale: 2.0);
      await tester.dragUntilVisible(
        find.text('জিএসএম'),
        find.byType(ListView).first,
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('জিএসএম'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('kb-open-gsm')), findsOneWidget);
      expectNoOverflow(tester, 'expanded GSM 320dp @2.0x');
    });

    testWidgets('"Open calculator" navigates to the right calculator',
        (tester) async {
      await _pumpKb(tester);
      await tester.dragUntilVisible(
        find.text('জিএসএম'),
        find.byType(ListView).first,
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('জিএসএম'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('kb-open-gsm')));
      await tester.pumpAndSettle();
      expect(find.text('calc:wv-gsm'), findsOneWidget);
    });

    testWidgets('search field filters the list', (tester) async {
      await _pumpKb(tester);
      await tester.enterText(
          find.byKey(const ValueKey('kbSearchField')), 'জিএসএম');
      await tester.pumpAndSettle();
      // The search field itself shows the typed text, so scope the
      // term check to the results list.
      expect(
        find.descendant(
            of: find.byType(ListView), matching: find.text('জিএসএম')),
        findsOneWidget,
      );
      expect(find.text('তুলা'), findsNothing);
      // Clearing restores the full list.
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pumpAndSettle();
      expect(find.text('249 টি শব্দ'), findsOneWidget);
      expectNoOverflow(tester, 'KB search');
    });

    testWidgets('category chip filters the list', (tester) async {
      await _pumpKb(tester);
      await tester.ensureVisible(find.text('ডাইং').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ডাইং').first);
      await tester.pumpAndSettle();
      expect(find.text('27 টি শব্দ'), findsOneWidget);
      expect(find.text('লিকার রেশিও'), findsOneWidget);
      expect(find.text('জিএসএম'), findsNothing);
      expectNoOverflow(tester, 'KB category chip');
    });
  });

  group('home entry + route', () {
    testWidgets('Home shows the Knowledge Base card and it opens /knowledge',
        (tester) async {
      await _pumpHome(tester);
      await tester.dragUntilVisible(
        find.text('জ্ঞানভাণ্ডার'),
        find.byType(ListView).first,
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      expect(find.text('249 টি শব্দ'), findsNothing,
          reason: 'still on Home, not the KB page');
      await tester.tap(find.text('জ্ঞানভাণ্ডার'));
      await tester.pumpAndSettle();
      expect(find.byType(KnowledgeBasePage), findsOneWidget);
      expect(find.text('249 টি শব্দ'), findsOneWidget);
      expectNoOverflow(tester, 'Home KB card -> /knowledge');
    });
  });
}

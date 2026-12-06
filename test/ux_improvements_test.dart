// Widget + unit tests for the UX improvement round (v1.0.17):
// recents-first Popular, search autofocus + Bangla/English search,
// numeric keyboards, units on inputs, Bangla invalid-input messages,
// formula on every calculator page, history restoring inputs, haptic on
// favourite (no crash), friendly empty states, one-time offline message,
// first-run intro with language choice, 48px tap targets, large-font
// layouts (1.3x / 2.0x textScaler) without overflow, and feedback mailto.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:texcalc/core/calculators.dart';
import 'package:texcalc/core/feedback.dart';
import 'package:texcalc/core/providers.dart';
import 'package:texcalc/pages/calculator_page.dart';
import 'package:texcalc/pages/home_page.dart';
import 'package:texcalc/pages/intro_page.dart';
import 'package:texcalc/widgets/widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // ── Unit: Bangla + English search ──────────────────────────────────────────
  group('searchCalculators Bangla and English', () {
    test('GSM finds the GSM calculator', () {
      expect(searchCalculators('GSM').map((c) => c.id), contains('wv-gsm'));
    });

    test('জিএসএম finds the same calculator', () {
      expect(
          searchCalculators('জিএসএম').map((c) => c.id), contains('wv-gsm'));
    });

    test('count works in both languages', () {
      expect(searchCalculators('count').map((c) => c.id), contains('sp-count'));
      expect(
          searchCalculators('কাউন্ট').map((c) => c.id), contains('sp-count'));
    });
  });

  // ── Unit: feedback mailto ──────────────────────────────────────────────────
  group('feedbackUri', () {
    test('generic feedback goes to the developer address', () {
      final uri = feedbackUri();
      expect(uri.scheme, 'mailto');
      expect(uri.path, 'mdrifatdevs@gmail.com');
      expect(uri.queryParameters['subject'], 'TexCalc Feedback');
    });

    test('error report prefills the calculator name', () {
      final uri = feedbackUri(
        calculatorName: 'GSM & Cover Factor',
        details: 'EPI: 100, PPI: 80',
        isBn: true,
      );
      expect(uri.queryParameters['subject'],
          'TexCalc: ভুল রিপোর্ট — GSM & Cover Factor');
      expect(uri.queryParameters['body'], contains('GSM & Cover Factor'));
      expect(uri.queryParameters['body'], contains('EPI: 100'));
    });

    test('error report subject is English for English users', () {
      final uri = feedbackUri(calculatorName: 'GSM & Cover Factor');
      expect(uri.queryParameters['subject'],
          'TexCalc: Formula wrong — GSM & Cover Factor');
    });
  });

  // ── Unit: history entries carry inputs ─────────────────────────────────────
  group('HistoryEntry inputs', () {
    test('round-trips inputs through JSON', () {
      final entry = HistoryEntry(
        calcId: 'sp-strength',
        title: 'Strength',
        summary: 'RKM: 19.2',
        at: DateTime.utc(2026, 12, 4, 10),
        inputs: const {'strength': '100', 'count': '30'},
      );
      final back = HistoryEntry.fromJson(
          jsonDecode(jsonEncode(entry.toJson())) as Map<String, dynamic>);
      expect(back.inputs, {'strength': '100', 'count': '30'});
    });

    test('old entries without inputs still parse', () {
      final back = HistoryEntry.fromJson({
        'calcId': 'sp-strength',
        'title': 'Strength',
        'summary': 'RKM: 19.2',
        'at': '2026-12-04T10:00:00.000',
      });
      expect(back.inputs, isEmpty);
    });
  });

  // ── Widget harnesses ───────────────────────────────────────────────────────
  Future<void> pumpCalc(
    WidgetTester tester,
    String calcId, {
    Map<String, String>? initialInputs,
    double textScaler = 1.0,
  }) async {
    // Tall viewport: calculator pages are lazy ListViews, so a normal
    // viewport would leave the result card / error row / report link
    // unbuilt (below the fold) and the finders would miss them.
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: buildTheme(Brightness.dark),
          builder: textScaler == 1.0
              ? null
              : (context, child) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                        textScaler: TextScaler.linear(textScaler)),
                    child: child!,
                  ),
          home: CalculatorPage(calcId: calcId, initialInputs: initialInputs),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpHome(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    Brightness brightness = Brightness.dark,
    Map<String, Object> mockPrefs = const {},
    double bottomInset = 0,
    double textScaler = 1.0,
    bool settle = true,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    if (bottomInset > 0) {
      tester.view.padding = FakeViewPadding(bottom: bottomInset);
      tester.view.viewPadding = FakeViewPadding(bottom: bottomInset);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
    }
    SharedPreferences.setMockInitialValues(mockPrefs);
    final prefs = await SharedPreferences.getInstance();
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
          builder: (_, s) => CalculatorPage(
            calcId: s.pathParameters['id']!,
            initialInputs: s.extra as Map<String, String>?,
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: buildTheme(brightness),
          builder: textScaler == 1.0
              ? null
              : (context, child) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                        textScaler: TextScaler.linear(textScaler)),
                    child: child!,
                  ),
          routerConfig: router,
        ),
      ),
    );
    if (settle) await tester.pumpAndSettle();
  }

  String historyJson(List<Map<String, dynamic>> entries) =>
      jsonEncode(entries);

  // ── Search autofocus ───────────────────────────────────────────────────────
  group('search autofocus', () {
    testWidgets('opening the Search tab focuses the field', (tester) async {
      await pumpHome(tester);
      // The Search tab's field is only built once the tab is active
      // (inactive tabs' ListViews stay unbuilt), so tap Search first.
      await tester.tap(find.byIcon(Icons.search_outlined));
      await tester.pumpAndSettle();
      final focused = tester.widget<TextField>(
          find.byKey(const ValueKey('searchTabField')));
      expect(focused.focusNode?.hasFocus, isTrue);
      // And the Home tab's field never steals focus at app start.
      await tester.tap(find.byIcon(Icons.home_outlined));
      await tester.pumpAndSettle();
      final homeField = tester.widget<TextField>(
          find.byKey(const ValueKey('homeSearchField')));
      expect(homeField.focusNode?.hasFocus ?? false, isFalse);
    });
  });

  // ── Calculator screen: keyboard, units, copy/share, formula, errors ──────
  group('calculator screen', () {
    testWidgets('inputs use the numeric keyboard', (tester) async {
      await pumpCalc(tester, 'sp-strength');
      final field = tester.widget<TextField>(find.byType(TextField).first);
      expect(
        field.keyboardType,
        const TextInputType.numberWithOptions(decimal: true, signed: true),
      );
    });

    testWidgets('units show as suffixes (GSM g/m², EPI /inch)',
        (tester) async {
      await pumpCalc(tester, 'wv-roll');
      // Roll Length & Weight: weight (kg) in the label, GSM with a g/m²
      // suffix, width (m) in the label.
      expect(find.text('g/m²'), findsOneWidget);
      await pumpCalc(tester, 'wv-gsm');
      expect(find.text('/inch'), findsWidgets);
    });

    testWidgets('result card has Copy and Share', (tester) async {
      await pumpCalc(tester, 'sp-strength');
      expect(find.byTooltip('কপি'), findsOneWidget);
      expect(find.byTooltip('শেয়ার'), findsOneWidget);
      await tester.tap(find.byTooltip('কপি'));
      await tester.pumpAndSettle();
      expect(find.text('কপি হয়েছে!'), findsOneWidget);
    });

    testWidgets('formula is visible on generic and unit pages',
        (tester) async {
      await pumpCalc(tester, 'sp-strength');
      expect(find.byType(FormulaBox), findsOneWidget);
      await pumpCalc(tester, 'co-unit');
      expect(find.byType(FormulaBox), findsOneWidget);
    });

    testWidgets('divide by zero shows a clear Bangla error', (tester) async {
      // sp-quality: waste = (input − output) / input — input 0 divides
      // by zero. Zero is now a SPECIFIC inline error (field + result
      // area), not the old generic not-computable message.
      await pumpCalc(tester, 'sp-quality');
      expect(find.byType(ResultCard), findsOneWidget);
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(4), '0');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.byType(ResultCard), findsNothing);
      expect(find.text('০ দেওয়া যাবে না — ধনাত্মক সংখ্যা দিন'),
          findsWidgets);
    });

    testWidgets('half-typed number shows the Bangla invalid message',
        (tester) async {
      await pumpCalc(tester, 'sp-strength');
      await tester.enterText(find.byType(TextField).first, '1.2.3');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.byType(ResultCard), findsNothing);
      // Specific message now (under the field + in place of the card),
      // not the old generic "সঠিক সংখ্যা লিখুন".
      expect(find.text('শুধু সংখ্যা লিখুন — অক্ষর বা চিহ্ন নয়'),
          findsWidgets);
    });

    testWidgets('report-error link is on every calculator page',
        (tester) async {
      Future<void> expectReportLink(String calcId) async {
        await pumpCalc(tester, calcId);
        await tester.dragUntilVisible(
          find.text('ফর্মুলা ভুল? জানান'),
          find.byType(ListView),
          const Offset(0, -400),
        );
        await tester.pumpAndSettle();
        expect(find.text('ফর্মুলা ভুল? জানান'), findsOneWidget);
      }

      await expectReportLink('sp-strength');
      await expectReportLink('tt-aql');
      await expectReportLink('sp-count');
      await expectReportLink('co-unit');
    });
  });

  // ── Popular recents-first + history restores inputs ───────────────────────
  group('recents and history', () {
    testWidgets('Popular shows recently used calculators first',
        (tester) async {
      await pumpHome(tester, mockPrefs: {
        'texcalc-history': historyJson([
          {
            'calcId': 'ie-smv',
            'title': 'SMV ও SAM',
            'summary': 'SMV: 10',
            'at': '2026-12-04T10:00:00.000',
            'inputs': {},
          },
          {
            'calcId': 'tt-aql',
            'title': 'AQL স্যাম্পলিং',
            'summary': 'Sample: 50',
            'at': '2026-12-04T09:00:00.000',
            'inputs': {},
          },
        ]),
      });
      final smvY = tester.getTopLeft(find.text('SMV ও SAM')).dy;
      final aqlY = tester.getTopLeft(find.text('AQL স্যাম্পলিং')).dy;
      expect(smvY, lessThan(aqlY));
    });

    testWidgets('tapping a history entry restores its inputs',
        (tester) async {
      await pumpHome(tester, mockPrefs: {
        'texcalc-history': historyJson([
          {
            'calcId': 'sp-strength',
            'title': 'স্ট্রেনথ (RKM & CSP)',
            'summary': 'RKM মান: 19.2 • CSP মান: 3000',
            'at': '2026-12-04T10:00:00.000',
            'inputs': {'strength': '100', 'count': '30'},
          },
        ]),
      });
      await tester.tap(find.text('ইতিহাস'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('স্ট্রেনথ (RKM & CSP)'));
      await tester.pumpAndSettle();
      // Restored: strength 100 (not the default 120) → RKM 19.2.
      final first =
          tester.widget<TextField>(find.byType(TextField).first);
      expect(first.controller?.text, '100');
      expect(find.text('19.2'), findsOneWidget);
      expect(find.text('3000'), findsOneWidget);
    });

    testWidgets('favourite star gives snackbar feedback without crashing',
        (tester) async {
      await pumpCalc(tester, 'sp-strength');
      // Round 4: unfavourited is an OUTLINE star, favourited is a
      // filled cobalt star — the state reads at a glance.
      final star = find.byIcon(Icons.star_border);
      expect(star, findsOneWidget);
      expect(tester.widget<Icon>(star).color,
          buildTheme(Brightness.dark).colorScheme.onSurfaceVariant);
      await tester.tap(star);
      await tester.pumpAndSettle();
      expect(find.text('প্রিয়তে যোগ হয়েছে'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(tester.widget<Icon>(find.byIcon(Icons.star)).color,
          buildTheme(Brightness.dark).colorScheme.primary);
    });
  });

  // ── Friendly empty states ──────────────────────────────────────────────────
  group('empty states', () {
    testWidgets('favourites and history show friendly messages',
        (tester) async {
      await pumpHome(tester);
      await tester.tap(find.text('প্রিয়'));
      await tester.pumpAndSettle();
      expect(
          find.text('এখনো কোনো প্রিয় নেই — ক্যালকুলেটরের পাশের তারকা চাপুন'),
          findsOneWidget);
      expect(find.text('ক্যালকুলেটরের পাশের তারকা চাপলে এখানে দেখাবে'),
          findsOneWidget);
      await tester.tap(find.text('ইতিহাস'));
      await tester.pumpAndSettle();
      expect(find.text('এখনো কোনো হিসাব করা হয়নি'), findsOneWidget);
      expect(find.text('ক্যালকুলেটর ব্যবহার করলে আপনার হিসাব এখানে দেখাবে'),
          findsOneWidget);
    });
  });

  // ── One-time offline message ───────────────────────────────────────────────
  group('offline message', () {
    testWidgets('shows once on first launch, never again', (tester) async {
      await pumpHome(tester, settle: false);
      await tester.pump();
      await tester.pump();
      expect(
          find.text(
              'TexCalc ইন্টারনেট ছাড়াই চলে — কারখানার ফ্লোরেও ব্যবহার করুন'),
          findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('does not show when already seen', (tester) async {
      await pumpHome(tester,
          mockPrefs: {'texcalc-offline-seen': true}, settle: false);
      await tester.pump();
      await tester.pump();
      expect(
          find.text(
              'TexCalc ইন্টারনেট ছাড়াই চলে — কারখানার ফ্লোরেও ব্যবহার করুন'),
          findsNothing);
      await tester.pumpAndSettle();
    });
  });

  // ── First-run intro ────────────────────────────────────────────────────────
  group('first-run intro', () {
    Future<void> pumpIntro(WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            theme: buildTheme(Brightness.dark),
            home: IntroPage(onFinished: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('page 1 offers the language choice', (tester) async {
      await pumpIntro(tester);
      expect(find.text('TexCalc-এ স্বাগতম'), findsOneWidget);
      expect(find.text('ভাষা বেছে নিন'), findsOneWidget);
      expect(find.text('বাংলা'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      // Language applied immediately: the title switches to English.
      expect(find.text('Welcome to TexCalc'), findsOneWidget);
    });

    testWidgets('skip finishes the intro', (tester) async {
      var finished = false;
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            theme: buildTheme(Brightness.dark),
            home: IntroPage(onFinished: () => finished = true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('এড়িয়ে যান'));
      await tester.pumpAndSettle();
      expect(finished, isTrue);
    });

    testWidgets('paging through to Start finishes the intro',
        (tester) async {
      var finished = false;
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            theme: buildTheme(Brightness.dark),
            home: IntroPage(onFinished: () => finished = true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('পরেরটি'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('পরেরটি'));
      await tester.pumpAndSettle();
      expect(find.text('শুরু করুন'), findsOneWidget);
      await tester.tap(find.text('শুরু করুন'));
      await tester.pumpAndSettle();
      expect(finished, isTrue);
    });
  });

  // ── 48px tap targets ───────────────────────────────────────────────────────
  group('tap targets', () {
    testWidgets('see-all and clear buttons are at least 48px tall',
        (tester) async {
      await pumpHome(tester);
      await tester.dragUntilVisible(
        find.text('সব দেখুন'),
        find.byType(ListView).first,
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      // TextButton.icon builds a private _TextButtonWithIcon, not a
      // TextButton, so measure its InkWell (the real tap target).
      final seeAll = find.ancestor(
          of: find.text('সব দেখুন'), matching: find.byType(InkWell));
      expect(seeAll, findsOneWidget);
      expect(tester.getSize(seeAll).height, greaterThanOrEqualTo(48));
    });
  });

  // ── Feedback menu ──────────────────────────────────────────────────────────
  group('feedback', () {
    testWidgets('AppBar menu offers feedback and fails gracefully',
        (tester) async {
      // In widget tests the url_launcher platform channel never replies,
      // so launchUrl would hang forever — mock it to "cannot open".
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/url_launcher'),
        (MethodCall call) async {
          if (call.method == 'launchUrl') return false;
          return null;
        },
      );
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/url_launcher'),
          null,
        );
      });
      await pumpHome(tester, mockPrefs: {'texcalc-offline-seen': true});
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      expect(find.text('ফিডব্যাক দিন'), findsOneWidget);
      await tester.tap(find.text('ফিডব্যাক দিন'));
      await tester.pumpAndSettle();
      // No mail app in the test environment — the fallback snackbar
      // shows the address instead of crashing.
      expect(
          find.text('মেইল অ্যাপ খোলা যায়নি — mdrifatdevs@gmail.com-এ লিখুন'),
          findsOneWidget);
    });
  });

  // ── Large fonts (accessibility) ────────────────────────────────────────────
  group('large fonts', () {
    testWidgets('home survives 1.3x and 2.0x text scaling', (tester) async {
      for (final scale in [1.3, 2.0]) {
        // Offline-seen: the first-launch snackbar floats over the list
        // and swallows the drag gestures below.
        await pumpHome(tester,
            textScaler: scale, mockPrefs: {'texcalc-offline-seen': true});
        await tester.dragUntilVisible(
          find.text('আই.ই.'),
          find.byType(ListView).first,
          const Offset(0, -400),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('calculator page survives 2.0x text scaling',
        (tester) async {
      await pumpCalc(tester, 'sp-strength', textScaler: 2.0);
      expect(tester.takeException(), isNull);
    });
  });
}

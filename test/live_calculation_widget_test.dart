// Widget tests for live auto-calculation: results must appear and update
// as the user types, with no tap on the Calculate button.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:texcalc/core/providers.dart';
import 'package:texcalc/pages/calculator_page.dart';
import 'package:texcalc/widgets/widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpCalc(WidgetTester tester, String calcId) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: buildTheme(Brightness.dark),
          home: CalculatorPage(calcId: calcId),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('live auto-calculation on the calculator page', () {
    testWidgets('results appear without tapping Calculate', (tester) async {
      await pumpCalc(tester, 'sp-strength');
      // Defaults: strength 120 lbs, count 30 Ne → RKM 23.04, CSP 3600.
      expect(find.text('23.04'), findsOneWidget);
      expect(find.text('3600'), findsOneWidget);
      // The save button is still there — now blue and labelled as
      // saving to history (results are live, so that is its job).
      expect(find.text('ইতিহাসে সংরক্ষণ করুন'), findsOneWidget);
    });

    testWidgets('typing a new input updates results live', (tester) async {
      await pumpCalc(tester, 'sp-strength');
      expect(find.text('23.04'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, '100');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      // Strength 100 → RKM 19.2, CSP 3000 — no Calculate tap.
      expect(find.text('19.2'), findsOneWidget);
      expect(find.text('3000'), findsOneWidget);
      expect(find.text('23.04'), findsNothing);
    });

    testWidgets('clearing an input clears results and shows the hint',
        (tester) async {
      await pumpCalc(tester, 'sp-strength');
      expect(find.text('23.04'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, '');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.byType(ResultCard), findsNothing);
      expect(
          find.text(
              'সব ইনপুট দিন — ফলাফল এখানে দেখাবে, Calculate চাপতে হবে না'),
          findsOneWidget);
    });

    testWidgets('AQL shows its result live from defaults', (tester) async {
      await pumpCalc(tester, 'tt-aql');
      expect(find.byType(ResultCard), findsOneWidget);
    });
  });
}

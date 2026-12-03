import 'package:expressive_m3/expressive_m3.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:texcalc/core/providers.dart';

void main() {
  group('Royal Indigo M3 Expressive theme', () {
    test('dark theme uses indigo background and violet primary', () {
      final theme = buildTheme(Brightness.dark);
      expect(theme.scaffoldBackgroundColor, texIndigoBg);
      expect(theme.colorScheme.primary, texVioletLight);
      expect(theme.colorScheme.secondary, texAccent);
      expect(theme.textTheme.bodyMedium!.fontFamily, 'Sora');
      expect(theme.useMaterial3, isTrue);
      expect(theme.pageTransitionsTheme, expressivePageTransitionsTheme);
      final emphasized = theme.extension<EmphasizedTextTheme>();
      expect(emphasized, isNotNull);
      // M3 emphasized scale: headlines medium weight, labels bold.
      expect(emphasized!.headlineMedium.fontWeight, FontWeight.w500);
      expect(emphasized.labelLarge.fontWeight, FontWeight.w700);
      // Main text theme keeps bold headings.
      expect(theme.textTheme.headlineMedium!.fontWeight, FontWeight.w700);
    });

    test('light theme uses lavender background and violet primary', () {
      final theme = buildTheme(Brightness.light);
      expect(theme.scaffoldBackgroundColor, const Color(0xFFF6F4FB));
      expect(theme.colorScheme.primary, const Color(0xFF7C3AED));
      expect(theme.extension<EmphasizedTextTheme>(), isNotNull);
    });

    test('expressive shape scale: cards and inputs are 28', () {
      final theme = buildTheme(Brightness.dark);
      final cardShape = theme.cardTheme.shape as RoundedRectangleBorder;
      expect(cardShape.borderRadius, BorderRadius.circular(28));
      final inputBorder = theme.inputDecorationTheme.focusedBorder as OutlineInputBorder;
      expect(inputBorder.borderRadius, BorderRadius.circular(28));
      expect(inputBorder.borderSide.color, theme.colorScheme.primary);
    });
  });
}

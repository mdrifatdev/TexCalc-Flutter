import 'package:expressive_m3/expressive_m3.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:texcalc/core/providers.dart';
import 'package:texcalc/widgets/widgets.dart';

void main() {
  group('Editorial Ink M3 Expressive theme', () {
    test('dark theme uses ink background and cobalt primary', () {
      final theme = buildTheme(Brightness.dark);
      expect(theme.scaffoldBackgroundColor, texInkBg);
      expect(theme.colorScheme.surface, texInkSurface);
      // Primary is the lighter cobalt for text/icons (contrast); the deep
      // cobalt is the fill colour.
      expect(theme.colorScheme.primary, texCobaltText);
      expect(theme.colorScheme.secondary, texVermilion);
      expect(theme.colorScheme.primaryContainer, texCobaltDeep);
      expect(theme.colorScheme.onPrimaryContainer, const Color(0xFFDBEAFE));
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
      // CTA is flat deep vermilion, never bright vermilion.
      final elevatedBg =
          theme.elevatedButtonTheme.style?.backgroundColor?.resolve({});
      expect(elevatedBg, texVermilion);
      expect(theme.elevatedButtonTheme.style?.foregroundColor?.resolve({}),
          Colors.white);
      // Bottom nav: cobalt indicator pill on primaryContainer.
      expect(theme.navigationBarTheme.indicatorColor,
          theme.colorScheme.primaryContainer);
    });

    test('light theme uses paper background and cobalt primary', () {
      final theme = buildTheme(Brightness.light);
      expect(theme.scaffoldBackgroundColor, texPaperBg);
      expect(theme.colorScheme.primary, texCobaltLight);
      expect(theme.colorScheme.secondary, texVermilion);
      expect(theme.colorScheme.surface, Colors.white);
      expect(theme.colorScheme.primaryContainer, const Color(0xFFDBEAFE));
      expect(theme.extension<EmphasizedTextTheme>(), isNotNull);
    });

    test('expressive shape scale: cards and inputs are 28', () {
      final theme = buildTheme(Brightness.dark);
      final cardShape = theme.cardTheme.shape as RoundedRectangleBorder;
      expect(cardShape.borderRadius, BorderRadius.circular(28));
      final inputBorder =
          theme.inputDecorationTheme.focusedBorder as OutlineInputBorder;
      expect(inputBorder.borderRadius, BorderRadius.circular(28));
      expect(inputBorder.borderSide.color, theme.colorScheme.primary);
    });

    test('category hues are brightness-aware muted editorial tones', () {
      // Harmonized family (2026-12-04): shared saturation/lightness band,
      // near-duplicates spread apart. Count-label contrast verified WCAG AA.
      expect(categoryColor('spinning', true), const Color(0xFF9099D5));
      expect(categoryColor('spinning', false), const Color(0xFF313A77));
      expect(categoryColor('weaving', true), const Color(0xFF90D5CC));
      expect(categoryColor('weaving', false), const Color(0xFF2F746B));
      expect(categoryColor('knitting', true), const Color(0xFFD590A7));
      expect(categoryColor('knitting', false), const Color(0xFF81314C));
      expect(categoryColor('dyeing', true), const Color(0xFFD5C090));
      expect(categoryColor('dyeing', false), const Color(0xFF7A632E));
      expect(categoryColor('garments', true), const Color(0xFFD5AC90));
      expect(categoryColor('garments', false), const Color(0xFF86502D));
      expect(categoryColor('ttqc', true), const Color(0xFF90D599));
      expect(categoryColor('ttqc', false), const Color(0xFF396F40));
      expect(categoryColor('converter', true), const Color(0xFFC2B5A3));
      expect(categoryColor('converter', false), const Color(0xFF6A5E4D));
      expect(categoryColor('finishing', true), const Color(0xFFC090D5));
      expect(categoryColor('finishing', false), const Color(0xFF67377B));
      expect(categoryColor('printing', true), const Color(0xFFD59092));
      expect(categoryColor('printing', false), const Color(0xFF822B2E));
      expect(categoryColor('spinning-prep', true), const Color(0xFFC3D590));
      expect(categoryColor('spinning-prep', false), const Color(0xFF5F6E35));
      expect(categoryColor('weaving-prep', true), const Color(0xFF90B0D5));
      expect(categoryColor('weaving-prep', false), const Color(0xFF2E527A));
      expect(categoryColor('ie', true), const Color(0xFF9990D5));
      expect(categoryColor('ie', false), const Color(0xFF3B3371));
    });
  });
}

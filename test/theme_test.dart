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
      expect(categoryColor('spinning', true), const Color(0xFF8FA3BF));
      expect(categoryColor('spinning', false), const Color(0xFF3B4A63));
      expect(categoryColor('weaving', true), const Color(0xFF6FA8A0));
      expect(categoryColor('weaving', false), const Color(0xFF2F5D57));
      expect(categoryColor('knitting', true), const Color(0xFFD1949A));
      expect(categoryColor('knitting', false), const Color(0xFF8A3B46));
      expect(categoryColor('dyeing', true), const Color(0xFFD9B36A));
      expect(categoryColor('dyeing', false), const Color(0xFF8A6414));
      expect(categoryColor('garments', true), const Color(0xFFD08A6B));
      expect(categoryColor('garments', false), const Color(0xFF96421F));
      expect(categoryColor('ttqc', true), const Color(0xFF93B189));
      expect(categoryColor('ttqc', false), const Color(0xFF4A6B43));
      expect(categoryColor('converter', true), const Color(0xFFA8B0BE));
      expect(categoryColor('converter', false), const Color(0xFF4B5563));
      expect(categoryColor('finishing', true), const Color(0xFFB89AC4));
      expect(categoryColor('finishing', false), const Color(0xFF6B3A7A));
      expect(categoryColor('printing', true), const Color(0xFFD18A7E));
      expect(categoryColor('printing', false), const Color(0xFF8A3324));
      expect(categoryColor('spinning-prep', true), const Color(0xFFA9B078));
      expect(categoryColor('spinning-prep', false), const Color(0xFF5F6B2F));
      expect(categoryColor('weaving-prep', true), const Color(0xFF7E96C4));
      expect(categoryColor('weaving-prep', false), const Color(0xFF2F4A7A));
      expect(categoryColor('ie', true), const Color(0xFFD7DAE0));
      expect(categoryColor('ie', false), const Color(0xFF1F2937));
    });
  });
}

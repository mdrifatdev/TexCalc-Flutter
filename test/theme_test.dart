import 'dart:math' as math;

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
      expect(categoryColor('dyeing', true), const Color(0xFFDDC07C));
      expect(categoryColor('dyeing', false), const Color(0xFF6A5426));
      expect(categoryColor('garments', true), const Color(0xFFDEAC7C));
      expect(categoryColor('garments', false), const Color(0xFF7A4524));
      expect(categoryColor('ttqc', true), const Color(0xFF90D599));
      expect(categoryColor('ttqc', false), const Color(0xFF396F40));
      expect(categoryColor('converter', true), const Color(0xFFD3BE9C));
      expect(categoryColor('converter', false), const Color(0xFF5B4F3E));
      expect(categoryColor('finishing', true), const Color(0xFFC090D5));
      expect(categoryColor('finishing', false), const Color(0xFF67377B));
      expect(categoryColor('printing', true), const Color(0xFFD59092));
      expect(categoryColor('printing', false), const Color(0xFF822B2E));
      expect(categoryColor('spinning-prep', true), const Color(0xFFC3D590));
      expect(categoryColor('spinning-prep', false), const Color(0xFF55622D));
      expect(categoryColor('weaving-prep', true), const Color(0xFF90B0D5));
      expect(categoryColor('weaving-prep', false), const Color(0xFF2E527A));
      expect(categoryColor('ie', true), const Color(0xFF9990D5));
      expect(categoryColor('ie', false), const Color(0xFF3B3371));
    });

    test('darkened glyphs keep 3:1 contrast vs their tint, labels keep AA',
        () {
      // Round 4: the glyph is categoryGlyphColor — darkened by 0.10
      // lightness in light mode, LIGHTENED by 0.10 in dark mode — at
      // 0.65 of the tile, on the accent at 22% alpha blended over the
      // card surface (surfaceContainerLow). Glyphs are non-text UI (3:1
      // required); count labels are text (4.5:1, AA). The 22% tint
      // (was 14%) gives each category a distinct own colour; the
      // dark-mode glyph is lightened so the stronger tint does not
      // collapse its contrast (darkening it in both themes dropped IE
      // dark to 2.73:1 at 22%).
      const ids = [
        'spinning',
        'weaving',
        'knitting',
        'dyeing',
        'garments',
        'ttqc',
        'converter',
        'finishing',
        'printing',
        'spinning-prep',
        'weaving-prep',
        'ie',
      ];
      double luminance(Color c) {
        double channel(double v) =>
            v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4)
                as double;
        final r = channel(c.r);
        final g = channel(c.g);
        final b = channel(c.b);
        return 0.2126 * r + 0.7152 * g + 0.0722 * b;
      }

      double contrast(Color a, Color b) {
        final la = luminance(a);
        final lb = luminance(b);
        return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
      }

      Color blend(Color fg, double alpha, Color bg) {
        int mix(double f, double b) =>
            (f * alpha + b * (1 - alpha)).round();
        return Color.fromARGB(255, mix(fg.r * 255, bg.r * 255),
            mix(fg.g * 255, bg.g * 255), mix(fg.b * 255, bg.b * 255));
      }

      for (final isDark in [true, false]) {
        final surface = isDark
            ? const Color(0xFF12161D)
            : const Color(0xFFF0EDE6);
        for (final id in ids) {
          final accent = categoryColor(id, isDark);
          final tint = blend(accent, 0.22, surface);
          final glyphRatio =
              contrast(categoryGlyphColor(id, isDark), tint);
          expect(glyphRatio, greaterThanOrEqualTo(3.0),
              reason: '$id glyph contrast in ${isDark ? 'dark' : 'light'}');
          final labelRatio = contrast(accent, surface);
          expect(labelRatio, greaterThanOrEqualTo(4.5),
              reason: '$id count-label contrast in ${isDark ? 'dark' : 'light'}');
        }
      }
    });
  });
}

import 'package:expressive_m3/expressive_m3.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/calculators.dart';
import '../core/localization.dart';

IconData categoryIcon(String id) {
  switch (id) {
    case 'spinning':
      return Icons.rotate_right;
    case 'weaving':
      return Icons.grid_4x4;
    case 'knitting':
      return Icons.all_inclusive;
    case 'dyeing':
      return Icons.water_drop;
    case 'garments':
      return Icons.checkroom;
    case 'ttqc':
      return Icons.verified;
    case 'converter':
      return Icons.swap_horiz;
    case 'finishing':
      return Icons.local_laundry_service;
    case 'printing':
      return Icons.print;
    case 'spinning-prep':
      return Icons.layers;
    case 'weaving-prep':
      return Icons.view_module;
    case 'ie':
      return Icons.engineering;
    default:
      return Icons.calculate;
  }
}

/// Per-category accent colour (Editorial Ink: muted editorial set).
/// Brightness-aware: muted hues for dark mode, deeper hues for light mode.
/// Used ONLY for the tile glyph and the count pill — never for titles.
/// Harmonized 2026-12-04: one family — every hue shares a saturation/
/// lightness band (light: S≈0.4, L≈0.33; dark: S≈0.45, L≈0.70) so no
/// colour looks muddy or clashing, and near-duplicates were spread apart
/// (spinning indigo vs weaving-prep azure vs converter warm stone; rose vs
/// red vs orange). Round 2: the faintest hues (converter stone, dyeing
/// amber, garments brown, spinning-prep olive) were darkened in light mode
/// and made warmer/more saturated in dark mode so the small glyphs read
/// clearly. Count-label contrast verified WCAG AA (4.5:1+) vs the card
/// surface (surfaceContainerLow): weakest is weaving light at 4.69:1,
/// weakest dark is ie at 6.31:1; glyph icons sit at 3.9:1+ against their
/// 14% tint (3:1 required).
Color categoryColor(String id, bool isDark) {
  switch (id) {
    case 'spinning': // indigo
      return isDark ? const Color(0xFF9099D5) : const Color(0xFF313A77);
    case 'weaving': // teal
      return isDark ? const Color(0xFF90D5CC) : const Color(0xFF2F746B);
    case 'knitting': // rose
      return isDark ? const Color(0xFFD590A7) : const Color(0xFF81314C);
    case 'dyeing': // amber (darkened/saturated — was faint)
      return isDark ? const Color(0xFFDDC07C) : const Color(0xFF6A5426);
    case 'garments': // burnt orange (darkened/saturated — was faint)
      return isDark ? const Color(0xFFDEAC7C) : const Color(0xFF7A4524);
    case 'ttqc': // forest green
      return isDark ? const Color(0xFF90D599) : const Color(0xFF396F40);
    case 'converter': // warm stone (darkened/saturated — was faint grey)
      return isDark ? const Color(0xFFD3BE9C) : const Color(0xFF5B4F3E);
    case 'finishing': // violet
      return isDark ? const Color(0xFFC090D5) : const Color(0xFF67377B);
    case 'printing': // brick red
      return isDark ? const Color(0xFFD59092) : const Color(0xFF822B2E);
    case 'spinning-prep': // olive (darkened in light mode — was faint)
      return isDark ? const Color(0xFFC3D590) : const Color(0xFF55622D);
    case 'weaving-prep': // azure
      return isDark ? const Color(0xFF90B0D5) : const Color(0xFF2E527A);
    case 'ie': // deep violet-blue
      return isDark ? const Color(0xFF9990D5) : const Color(0xFF3B3371);
    default:
      return isDark ? const Color(0xFF9099D5) : const Color(0xFF313A77);
  }
}

/// Snackbar feedback for favourite toggles (copy/share/history have their
/// own confirmations at their call sites).
void showFavoriteSnackBar(BuildContext context, bool isBn, bool added) {
  // A light haptic runs with the snackbar so the star tap feels confirmed.
  HapticFeedback.lightImpact();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
        content: Text(
            tr(added ? 'addedToFavorites' : 'removedFromFavorites', isBn))),
  );
}

/// Guided empty state (mobile-app-ui-design skill): icon + short text,
/// never a bare blank screen.
class EmptyState extends StatelessWidget {
  const EmptyState(
      {super.key, required this.icon, required this.title, this.subtitle});
  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 40, color: scheme.primary),
          ),
          const SizedBox(height: 16),
          Text(title,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(subtitle!,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).hintColor,
                    height: 1.5)),
          ],
        ],
      ),
    );
  }
}

/// The glyph itself is a DARKER shade of the category hue (round 3: the
/// 14% tint backgrounds looked dull grey-purple/grey-green, so the glyph
/// is darkened by 0.10 lightness and enlarged to read clearly). Count
/// labels keep the plain categoryColor (WCAG AA verified vs the card
/// surface); glyph contrast vs the blended tint is verified in
/// theme_test.dart (≥3:1, non-text requirement).
Color categoryGlyphColor(String id, bool isDark) {
  final hsl = HSLColor.fromColor(categoryColor(id, isDark));
  return hsl
      .withLightness((hsl.lightness - 0.10).clamp(0.0, 1.0))
      .toColor();
}

/// Solid-tint icon tile for categories and calculator rows.
/// Editorial Ink system: flat tint (glyph colour at 14% alpha over the
/// surface) with the category hue as the glyph — no gradient (mockup B).
class CategoryIconTile extends StatelessWidget {
  const CategoryIconTile({super.key, required this.categoryId, this.size = 48});
  final String categoryId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = categoryColor(categoryId, isDark);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      // Glyph is 0.65 of the tile (was 0.55 — too small and faint) in the
      // darker glyph shade.
      child: Icon(categoryIcon(categoryId),
          color: categoryGlyphColor(categoryId, isDark), size: size * 0.65),
    );
  }
}

class FormulaBox extends StatelessWidget {
  const FormulaBox({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            scheme.primary.withValues(alpha: 0.14),
            scheme.primary.withValues(alpha: 0.04),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.30)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 20,
            margin: const EdgeInsets.only(right: 12, top: 2),
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                  fontFamily: 'monospace', fontSize: 13.5, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class ResultCard extends StatelessWidget {
  const ResultCard(
      {super.key,
      required this.results,
      required this.isBn,
      required this.onCopy,
      this.onShare});
  final List<CalcResult> results;
  final bool isBn;
  final void Function(String text) onCopy;

  /// When provided, a Share button appears next to Copy and opens the
  /// system share sheet with the calculation (see buildShareText).
  final void Function()? onShare;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // M3 Expressive emphasized type scale for the hero result value.
    final emphasized = Theme.of(context).extension<EmphasizedTextTheme>();
    final text = results
        .map((r) =>
            '${r.label(isBn)}: ${r.value}${r.unit.isNotEmpty ? ' ${r.unit}' : ''}')
        .join('\n');
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Primary accent strip at 15% alpha (Editorial Ink: flat, no
          // multi-colour gradient).
          Container(
            height: 4,
            color: scheme.primary.withValues(alpha: 0.15),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.analytics_outlined,
                      size: 20, color: scheme.primary),
                ),
                const SizedBox(width: 10),
                Text(isBn ? 'ফলাফল' : 'Result',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const Spacer(),
                if (onShare != null) ...[
                  IconButton(
                    tooltip: isBn ? 'শেয়ার' : 'Share',
                    style: IconButton.styleFrom(
                      backgroundColor: scheme.primary.withValues(alpha: 0.12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: onShare,
                    icon: Icon(Icons.share, size: 18, color: scheme.primary),
                  ),
                  const SizedBox(width: 8),
                ],
                IconButton(
                  tooltip: isBn ? 'কপি' : 'Copy',
                  style: IconButton.styleFrom(
                    backgroundColor: scheme.primary.withValues(alpha: 0.12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: text));
                    onCopy(text);
                  },
                  icon: Icon(Icons.copy, size: 18, color: scheme.primary),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
            child: Column(
              children: [
                for (var i = 0; i < results.length; i++) ...[
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: i == 0 ? 10 : 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Text(
                            results[i].label(isBn),
                            style: TextStyle(
                              color: Theme.of(context).hintColor,
                              fontSize: i == 0 ? 12 : 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            '${results[i].value}${results[i].unit.isNotEmpty ? ' ${results[i].unit}' : ''}',
                            textAlign: TextAlign.end,
                            style: i == 0
                                ? (emphasized?.headlineLarge ??
                                        const TextStyle(
                                            fontSize: 32,
                                            fontWeight: FontWeight.w700))
                                    .copyWith(
                                        color: scheme.primary,
                                        height: 1.1,
                                        fontWeight: FontWeight.w700)
                                : const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    height: 1.1,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < results.length - 1) const Divider(height: 1),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NumField extends StatelessWidget {
  const NumField(
      {super.key,
      required this.label,
      required this.controller,
      this.unit = '',
      this.onChanged});
  final String label;
  final TextEditingController controller;
  final String unit;
  final void Function(String)? onChanged;

  @override
  Widget build(BuildContext context) {
    // Rebuilt on text change so the clear (X) affordance appears only
    // once the field has text.
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        keyboardType:
            const TextInputType.numberWithOptions(decimal: true, signed: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]'))
        ],
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 14),
          suffixText: unit.isEmpty ? null : unit,
          suffixStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear',
                  icon: const Icon(Icons.clear, size: 20),
                  onPressed: () {
                    controller.clear();
                    onChanged?.call('');
                  },
                ),
        ),
      ),
    );
  }
}

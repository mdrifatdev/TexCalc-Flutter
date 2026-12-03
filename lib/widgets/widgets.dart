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
Color categoryColor(String id, bool isDark) {
  switch (id) {
    case 'spinning':
      return isDark ? const Color(0xFF8FA3BF) : const Color(0xFF3B4A63);
    case 'weaving':
      return isDark ? const Color(0xFF6FA8A0) : const Color(0xFF2F5D57);
    case 'knitting':
      return isDark ? const Color(0xFFD1949A) : const Color(0xFF8A3B46);
    case 'dyeing':
      return isDark ? const Color(0xFFD9B36A) : const Color(0xFF8A6414);
    case 'garments':
      return isDark ? const Color(0xFFD08A6B) : const Color(0xFF96421F);
    case 'ttqc':
      return isDark ? const Color(0xFF93B189) : const Color(0xFF4A6B43);
    case 'converter':
      return isDark ? const Color(0xFFA8B0BE) : const Color(0xFF4B5563);
    case 'finishing':
      return isDark ? const Color(0xFFB89AC4) : const Color(0xFF6B3A7A);
    case 'printing':
      return isDark ? const Color(0xFFD18A7E) : const Color(0xFF8A3324);
    case 'spinning-prep':
      return isDark ? const Color(0xFFA9B078) : const Color(0xFF5F6B2F);
    case 'weaving-prep':
      return isDark ? const Color(0xFF7E96C4) : const Color(0xFF2F4A7A);
    case 'ie':
      return isDark ? const Color(0xFFD7DAE0) : const Color(0xFF1F2937);
    default:
      return isDark ? const Color(0xFF8FA3BF) : const Color(0xFF3B4A63);
  }
}

/// Snackbar feedback for favourite toggles (copy/share/history have their
/// own confirmations at their call sites).
void showFavoriteSnackBar(BuildContext context, bool isBn, bool added) {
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
      child: Icon(categoryIcon(categoryId), color: accent, size: size * 0.5),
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

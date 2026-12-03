import 'package:expressive_m3/expressive_m3.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/calculators.dart';
import '../core/providers.dart';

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

/// Per-category accent colour — amber stays the brand colour, each
/// category gets its own jewel tone for its icon tile / badge.
Color categoryColor(String id) {
  switch (id) {
    case 'spinning':
      return texAccent;
    case 'weaving':
      return const Color(0xFF38BDF8);
    case 'knitting':
      return const Color(0xFFF472B6);
    case 'dyeing':
      return const Color(0xFF2DD4BF);
    case 'garments':
      return const Color(0xFFA78BFA);
    case 'ttqc':
      return const Color(0xFF34D399);
    case 'converter':
      return const Color(0xFFFB923C);
    case 'finishing':
      return const Color(0xFFFB7185);
    case 'printing':
      return const Color(0xFFEF4444);
    case 'spinning-prep':
      return const Color(0xFF84CC16);
    case 'weaving-prep':
      return const Color(0xFF6366F1);
    case 'ie':
      return const Color(0xFF22D3EE);
    default:
      return texAccent;
  }
}

/// Gradient icon tile used for categories and calculator rows.
/// Royal Indigo system: uniform violet gradient tile with an amber glyph
/// (mockup C). Per-category accent colours still live on the category
/// banner and chips (see categoryColor) — the home grid stays cohesive.
class CategoryIconTile extends StatelessWidget {
  const CategoryIconTile({super.key, required this.categoryId, this.size = 48});
  final String categoryId;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [texViolet, texVioletDeep],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [
          BoxShadow(
            color: texViolet.withValues(alpha: 0.45),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(categoryIcon(categoryId), color: texGold, size: size * 0.5),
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
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13.5, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class ResultCard extends StatelessWidget {
  const ResultCard({super.key, required this.results, required this.isBn, required this.onCopy, this.onShare});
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
    final text = results.map((r) => '${r.label(isBn)}: ${r.value}${r.unit.isNotEmpty ? ' ${r.unit}' : ''}').join('\n');
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Violet → amber accent strip (M3E expressive colour).
          Container(
            height: 4,
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [texViolet, texVioletDeep, texGold]),
            ),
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
                  child: Icon(Icons.analytics_outlined, size: 20, color: scheme.primary),
                ),
                const SizedBox(width: 10),
                Text(isBn ? 'ফলাফল' : 'Result',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const Spacer(),
                if (onShare != null) ...[
                  IconButton(
                    tooltip: isBn ? 'শেয়ার' : 'Share',
                    style: IconButton.styleFrom(
                      backgroundColor: scheme.primary.withValues(alpha: 0.12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
                              fontSize: i == 0 ? 13 : 14,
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
                                        const TextStyle(fontSize: 32, fontWeight: FontWeight.w700))
                                    .copyWith(
                                        color: scheme.primary,
                                        height: 1.1,
                                        fontWeight: FontWeight.w700)
                                : const TextStyle(
                                    fontSize: 22,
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
  const NumField({super.key, required this.label, required this.controller, this.unit = '', this.onChanged});
  final String label;
  final TextEditingController controller;
  final String unit;
  final void Function(String)? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]'))],
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 14),
        suffixText: unit.isEmpty ? null : unit,
        suffixStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

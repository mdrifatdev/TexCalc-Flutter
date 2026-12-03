import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/calculators.dart';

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
    default:
      return Icons.calculate;
  }
}

class FormulaBox extends StatelessWidget {
  const FormulaBox({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.25)),
      ),
      child: Text(text, style: const TextStyle(fontFamily: 'monospace', fontSize: 13)),
    );
  }
}

class ResultCard extends StatelessWidget {
  const ResultCard({super.key, required this.results, required this.isBn, required this.onCopy});
  final List<CalcResult> results;
  final bool isBn;
  final void Function(String text) onCopy;

  @override
  Widget build(BuildContext context) {
    final text = results.map((r) => '${r.label(isBn)}: ${r.value}${r.unit.isNotEmpty ? ' ${r.unit}' : ''}').join('\n');
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.analytics_outlined, size: 20),
                const SizedBox(width: 8),
                Text(isBn ? 'ফলাফল' : 'Result',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                  tooltip: isBn ? 'কপি' : 'Copy',
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: text));
                    onCopy(text);
                  },
                  icon: const Icon(Icons.copy, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final r in results) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(r.label(isBn), style: TextStyle(color: Theme.of(context).hintColor))),
                    const SizedBox(width: 12),
                    Text(
                      '${r.value}${r.unit.isNotEmpty ? ' ${r.unit}' : ''}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
            ],
          ],
        ),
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
      keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]'))],
      decoration: InputDecoration(labelText: label, suffixText: unit.isEmpty ? null : unit),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/knowledge_base.dart';
import '../core/localization.dart';
import '../core/providers.dart';
import '../widgets/widgets.dart';

/// Knowledge Base (v1.0.31): searchable offline glossary of textile
/// terms in Bangla + English. Tapping a term expands it in place to
/// show the full definition in both languages, and terms that match
/// an existing calculator offer an "Open calculator" button.
///
/// Layout is deliberately shallow and overflow-safe: a search field,
/// one horizontally scrollable chip row, then a plain ListView of
/// cards — every text wraps or ellipsises, so it holds at 320dp in
/// both themes at 1.0x and 2.0x text scale.
class KnowledgeBasePage extends ConsumerStatefulWidget {
  const KnowledgeBasePage({super.key});
  @override
  ConsumerState<KnowledgeBasePage> createState() => _KnowledgeBasePageState();
}

class _KnowledgeBasePageState extends ConsumerState<KnowledgeBasePage> {
  final _queryController = TextEditingController();
  String _query = '';
  String? _category;
  final _expanded = <String>{};

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isBn = ref.watch(isBnProvider);
    final scheme = Theme.of(context).colorScheme;
    final results = searchKbTerms(_query, category: _category);
    final hPad = responsiveHPad(context);

    return Scaffold(
      appBar: AppBar(title: Text(tr('knowledgeBase', isBn))),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 8),
            child: TextField(
              key: const ValueKey('kbSearchField'),
              controller: _queryController,
              onChanged: (v) => setState(() => _query = v),
              style: const TextStyle(fontSize: 16),
              decoration: InputDecoration(
                hintText: tr('kbSearchHint', isBn),
                prefixIcon: Icon(Icons.search, color: scheme.primary),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: tr('clear', isBn),
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _queryController.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
          // Category filter chips — one horizontal scroll row (the same
          // pattern as the home search filter sheet, but inline).
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: hPad),
            child: Row(
              children: [
                _chip(
                  context,
                  label: tr('allCategories', isBn),
                  selected: _category == null,
                  onSelected: () => setState(() => _category = null),
                ),
                for (final cat in kbCategories)
                  _chip(
                    context,
                    label: cat.title(isBn),
                    selected: _category == cat.id,
                    onSelected: () => setState(
                        () => _category = _category == cat.id ? null : cat.id),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: hPad),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${results.length} ${tr('kbTerms', isBn)}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: results.isEmpty
                ? SingleChildScrollView(
                    child: EmptyState(
                      icon: Icons.search_off,
                      title: tr('noResults', isBn),
                      subtitle: tr('kbSearchHint', isBn),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 24),
                    itemCount: results.length,
                    itemBuilder: (context, i) {
                      final term = results[i];
                      final expanded = _expanded.contains(term.id);
                      return _termCard(context, term, isBn, expanded, () {
                        setState(() {
                          if (expanded) {
                            _expanded.remove(term.id);
                          } else {
                            _expanded.add(term.id);
                          }
                        });
                      });
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(
    BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
        selectedColor: scheme.primary,
        labelStyle: TextStyle(
          fontWeight: FontWeight.bold,
          color: selected ? scheme.onPrimary : scheme.onSurface,
        ),
        backgroundColor: scheme.surfaceContainerHighest,
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
        ),
      ),
    );
  }

  Widget _termCard(
    BuildContext context,
    KbTerm term,
    bool isBn,
    bool expanded,
    VoidCallback onTap,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final cat = kbCategories.firstWhere((c) => c.id == term.category);
    return Card(
      key: ValueKey('kb-term-${term.id}'),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      term.term(isBn),
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    expanded ? Icons.expand_less : Icons.expand_more,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              if (!expanded)
                Text(
                  term.definition(isBn),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: Theme.of(context).hintColor,
                  ),
                )
              else ...[
                _definitionBlock(context, 'বাংলা', term.definitionBn),
                const SizedBox(height: 10),
                _definitionBlock(context, 'English', term.definitionEn),
                const SizedBox(height: 10),
                // Wrap, not Row: the button label is long in Bangla
                // and the test fallback font measures it very wide —
                // a Row would overflow (131px at 360dp), and at 2.0x
                // text scale even a short label outgrows one line.
                // Wrap drops the button under the chip instead.
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        cat.title(isBn),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                    if (term.relatedCalcId.isNotEmpty)
                      OutlinedButton.icon(
                        key: ValueKey('kb-open-${term.id}'),
                        onPressed: () =>
                            context.push('/calc/${term.relatedCalcId}'),
                        icon: const Icon(Icons.calculate, size: 18),
                        label: Text(tr('openCalculator', isBn)),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _definitionBlock(
      BuildContext context, String label, String definition) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(definition, style: const TextStyle(fontSize: 14, height: 1.5)),
      ],
    );
  }
}

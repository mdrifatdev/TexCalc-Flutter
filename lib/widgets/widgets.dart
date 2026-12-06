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

/// Favourite star button — ONE shared widget for all three star sites
/// (Home Popular tiles, calculator AppBar, category rows), so the state
/// can never drift between screens. Round 4: the state must read at a
/// glance — unfavourited is an OUTLINE star only, favourited is a FILLED
/// star in cobalt (the palette's blue; no yellow). Round 3 made BOTH
/// states solid filled stars (favourited cobalt, unfavourited filled
/// mid-tone), so every calculator looked favourited on a fresh install —
/// a design bug, not a data bug: the favourites provider starts empty
/// and the wiring was correct. The outline is NOT faint (round 2's
/// complaint): it uses onSurfaceVariant at full opacity, 26dp, on a
/// 48×48 tap target — the shape (outline vs filled) plus the cobalt
/// colour carry the state.
class FavoriteStarButton extends StatelessWidget {
  const FavoriteStarButton({
    super.key,
    required this.isFavorite,
    required this.isBn,
    required this.onPressed,
  });
  final bool isFavorite;
  final bool isBn;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: isBn ? 'প্রিয়' : 'Favourite',
      style: IconButton.styleFrom(
          minimumSize: const Size(48, 48), padding: EdgeInsets.zero),
      icon: Icon(
        isFavorite ? Icons.star : Icons.star_border,
        size: 26,
        // Full-opacity outline: dark grey on light, light grey on dark.
        // Never an alpha-faded colour — the outline must stay visible.
        color: isFavorite ? scheme.primary : scheme.onSurfaceVariant,
      ),
      onPressed: onPressed,
    );
  }
}

/// The glyph is a BRIGHTNESS-AWARE shade of the category hue (round 4):
/// in light mode it is darkened by 0.10 lightness (a dark glyph on a
/// pale tint); in dark mode it is LIGHTENED by 0.10 (a light glyph on a
/// deeper tint). Round 3 darkened it in both themes — that worked at
/// 14% tint, but raising the tint to 22% pulls the dark-mode tint toward
/// the accent and collapses the glyph contrast below 3:1 (IE dark fell
/// to 2.73:1). Lightening the dark-mode glyph instead keeps every
/// category ≥5.6:1 (weakest: weaving light, 5.84:1). Count labels keep
/// the plain categoryColor (WCAG AA verified vs the card surface); glyph
/// contrast vs the blended tint is verified in theme_test.dart (≥3:1,
/// non-text requirement).
Color categoryGlyphColor(String id, bool isDark) {
  final hsl = HSLColor.fromColor(categoryColor(id, isDark));
  final delta = isDark ? 0.10 : -0.10;
  return hsl
      .withLightness((hsl.lightness + delta).clamp(0.0, 1.0))
      .toColor();
}

/// Solid-tint icon tile for categories and calculator rows.
/// Editorial Ink system: flat tint (glyph colour at 22% alpha over the
/// surface) with the category hue as the glyph — no gradient (mockup B).
/// Round 4: the tint was 14% and the tiles read grey-grey; 22% gives
/// each category a clearly distinct own colour while the glyph contrast
/// stays ≥5.6:1 (see categoryGlyphColor — the dark-mode glyph is now
/// lightened, not darkened, so the stronger tint does not eat it).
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
        color: accent.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      // Glyph is 0.65 of the tile (was 0.55 — too small and faint) in the
      // darker glyph shade.
      child: Icon(categoryIcon(categoryId),
          color: categoryGlyphColor(categoryId, isDark), size: size * 0.65),
    );
  }
}

/// Collapsible formula card: default COLLAPSED (saves space — the user
/// asked for it), with a header ("সূত্র" + line count + chevron) that
/// expands on tap. Every formula is on its OWN line (the old single
/// line joined with • broke mid-formula, e.g. "Denier = 5315 / Ne" cut
/// across two lines), each with an optional plain-language explanation
/// underneath it, plus an optional general [note] paragraph. The
/// formulas themselves are presentation-only — values never change here.
class FormulaBox extends StatefulWidget {
  const FormulaBox({
    super.key,
    required this.lines,
    this.notes = const [],
    this.note,
    required this.isBn,
  });
  final List<String> lines;

  /// Per-line explanations, same order as [lines]; an empty/missing
  /// entry renders no note under that line.
  final List<String> notes;

  /// One general explanation shown under all the lines, if provided.
  final String? note;
  final bool isBn;

  @override
  State<FormulaBox> createState() => FormulaBoxState();
}

/// Public state so a calculator page's ⋮ menu ("সূত্র দেখুন") can expand
/// the card and scroll it into view: the page holds a
/// GlobalKey<FormulaBoxState> and calls [expand].
class FormulaBoxState extends State<FormulaBox> {
  bool _expanded = false;

  /// Expands the card (no-op when already open).
  void expand() {
    if (!_expanded) setState(() => _expanded = true);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: always visible, taps to expand/collapse.
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 20,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Text(
                    widget.isBn ? 'সূত্র' : 'Formula',
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  if (widget.lines.length > 1) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${widget.lines.length}',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: scheme.primary),
                      ),
                    ),
                  ],
                  const Spacer(),
                  Icon(
                    _expanded
                        ? Icons.expand_less
                        : Icons.expand_more,
                    color: scheme.primary,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < widget.lines.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    Text(
                      widget.lines[i],
                      style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 13.5,
                          height: 1.5),
                    ),
                    if (i < widget.notes.length &&
                        widget.notes[i].trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.notes[i],
                        style: TextStyle(
                            fontSize: 12.5,
                            height: 1.45,
                            color: Theme.of(context).hintColor),
                      ),
                    ],
                  ],
                  if (widget.note != null &&
                      widget.note!.trim().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      widget.note!,
                      style: TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: Theme.of(context).hintColor),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Sticky result strip: a small (52px) bar pinned directly under the
/// AppBar on single-main-result calculator pages with 3+ inputs (see
/// CalcDef.showStickyStrip). LEFT the main result label, RIGHT the value
/// with its unit in small type (so it never wraps). It is NEVER hidden
/// once shown — before any result exists it shows "—" so the layout
/// never jumps. Round 5: the background is FULLY OPAQUE (primaryContainer,
/// no alpha) with a clear bottom border — the old 45% alpha tint let
/// scrolled content show through the bar, so the formula card under it
/// looked half-cut. The number fades (AnimatedSwitcher) when the result
/// changes. It sits above the scrollable inputs in the page Column, so
/// the keyboard opening never covers it. Multi-result calculators
/// (count conversion) and short 1–2-input pages get no strip — only the
/// detailed result card.
/// v1.0.21: with the result card now at the TOP of the page, the strip
/// would duplicate it at scroll position 0 — so the page shows the
/// strip only once the result card has scrolled out of view (see
/// _CalculatorPageState._updateStripVisibility, with hysteresis so the
/// strip appearing — which shifts the list down by its own height —
/// can never flip-flop).
class StickyResultStrip extends StatelessWidget {
  const StickyResultStrip({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
  });
  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 52,
      decoration: BoxDecoration(
        // Opaque: scrolled content must never show through the bar.
        color: scheme.primaryContainer,
        border: Border(bottom: BorderSide(color: scheme.outline)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      // spaceBetween keeps the value pinned to the right edge even
      // when both sides shrink. Each side is a loose Flexible capped
      // at half the strip, and the value scales down (FittedBox)
      // instead of overflowing — at 2.0x on a 320dp phone the value
      // alone ("146.47 g/m²") is ~319dp wide, wider than the whole
      // strip, so the old Expanded-label + fixed value Row overflowed
      // by 43px. The 8dp gap is the minimum between label and value.
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) =>
                    FadeTransition(opacity: animation, child: child),
                // The number fades when the result changes, so a live
                // update reads as an update rather than a jump.
                child: Row(
                  key: ValueKey(value),
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: scheme.primary,
                        height: 1.1,
                      ),
                    ),
                    if (unit.isNotEmpty) ...[
                      const SizedBox(width: 4),
                      Text(
                        unit,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal gutter for a full-width ListView so its content caps at
/// ~640dp and centres on tablets, while phones keep the 16dp gutter:
/// (viewport − 640) / 2 once the viewport exceeds 672dp, else 16.
/// Use it in the ListView's padding — NOT a Center+ConstrainedBox
/// around the ListView's children, which would collapse the list to a
/// single child that Flutter disposes wholesale at max scroll (the
/// list goes blank at the bottom). Keeping the children direct also
/// keeps the ListView's lazy building.
double responsiveHPad(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width;
  return w > 672 ? (w - 640) / 2 : 16;
}

/// "Related calculators" section for the bottom of a calculator page:
/// the hand-picked cross-links first, then same-category calculators,
/// max 4, never the current one. Tapping one navigates via [onTap].
class RelatedCalculators extends StatelessWidget {
  const RelatedCalculators({
    super.key,
    required this.currentId,
    required this.isBn,
    required this.onTap,
  });
  final String currentId;
  final bool isBn;
  final void Function(String calcId) onTap;

  @override
  Widget build(BuildContext context) {
    final related = relatedCalculators(currentId);
    if (related.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(2),
                )),
            const SizedBox(width: 8),
            // Bangla heading is long: at 2.0x text scale it overflows
            // a plain Row (wv-roll @2.0x: +331px). Scale it down instead.
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(tr('relatedCalculators', isBn),
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final calc in related) ...[
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onTap(calc.id),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Row(
                  children: [
                    CategoryIconTile(categoryId: calc.category, size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        calc.title(isBn),
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Icon(Icons.chevron_right,
                        size: 20, color: scheme.onSurfaceVariant),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The calculator page ⋮ menu (round 5): one clear menu instead of a
/// decimals-only popup — Share, Show formula (expands the formula card
/// and scrolls it into view), Report a wrong formula, then the decimal
/// places setting (2 / 3 / 4, checked). [decimals] null means the page
/// has no decimal setting (AQL results are integers) and the section is
/// omitted. Share is disabled while there is no result to share.
class CalculatorMenu extends StatelessWidget {
  const CalculatorMenu({
    super.key,
    required this.isBn,
    required this.onShare,
    required this.onShowFormula,
    required this.onReportError,
    this.shareEnabled = true,
    this.decimals,
    this.onDecimalsSelected,
  });
  final bool isBn;
  final VoidCallback onShare;
  final VoidCallback onShowFormula;
  final VoidCallback onReportError;
  final bool shareEnabled;

  /// Null hides the decimals section.
  final int? decimals;
  final void Function(int decimals)? onDecimalsSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PopupMenuButton<String>(
      tooltip: tr('menu', isBn),
      icon: const Icon(Icons.more_vert),
      onSelected: (value) {
        switch (value) {
          case 'share':
            onShare();
          case 'formula':
            onShowFormula();
          case 'report':
            onReportError();
          case 'dec-2':
            onDecimalsSelected?.call(2);
          case 'dec-3':
            onDecimalsSelected?.call(3);
          case 'dec-4':
            onDecimalsSelected?.call(4);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: 'share',
          enabled: shareEnabled,
          child: _menuLabel(tr('share', isBn)),
        ),
        PopupMenuItem<String>(
          value: 'formula',
          child: _menuLabel(tr('showFormula', isBn)),
        ),
        PopupMenuItem<String>(
          value: 'report',
          child: _menuLabel(tr('reportError', isBn)),
        ),
        if (decimals != null) ...[
          const PopupMenuDivider(),
          PopupMenuItem<String>(
            enabled: false,
            child: Text(
              tr('decimals', isBn),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final d in const [2, 3, 4])
            CheckedPopupMenuItem<String>(
              value: 'dec-$d',
              checked: decimals == d,
              child: Text('$d ${tr('decimalPlaces', isBn)}'),
            ),
        ],
      ],
    );
  }

  // Plain text items (no leading icon): the Material popup menu is
  // capped at 280dp wide, and the Bangla report label
  // 'ফর্মুলা ভুল? জানান' is 254px at 14px — with an icon + 12px gap
  // the row needs 286px and overflows by 30px. Single-line +
  // ellipsis also keeps the menu safe at large text scales, where
  // the label can only be cut, never crash.
  Widget _menuLabel(String label) => Text(
        label,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
      );
}

/// "Calculate" card: the inputs of a calculator, grouped in one card
/// under the result card (layout reorder, v1.0.21 — Results first, then
/// this card, then related calculators, formula last). The header is the
/// calculator's action ("হিসাব করুন" / "Calculate"); [trailing] is an
/// optional small chip (the generic page puts the category chip here).
/// Children are laid out as given — the page controls the spacing
/// between fields — so the card works for plain inputs, dropdowns and
/// the bidirectional count fields alike.
class CalculateCard extends StatelessWidget {
  const CalculateCard({
    super.key,
    required this.title,
    this.trailing,
    required this.children,
  });
  final String title;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        // v1.0.30 (screenshot feedback, item 3): the old 16dp card
        // padding plus the list's own 16dp gutter narrowed the fields
        // for no reason — 12dp keeps the fields near full-width.
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 18,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: trailing!,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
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
            '${r.label(isBn)}: ${r.displayValue(isBn)}${r.unit.isNotEmpty ? ' ${r.unit}' : ''}')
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
                // v1.0.30 (screenshot feedback, item 1): this MUST be
                // Expanded, not Flexible — Flexible sizes to the title's
                // intrinsic width, so the Share/Copy buttons sat ~60dp
                // short of the card's right edge with dead space after
                // them. Expanded takes all remaining space and pins the
                // buttons to the right edge; the FittedBox still scales
                // the title down at 2.0x instead of pushing them off.
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(isBn ? 'ফলাফল' : 'Result',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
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
              crossAxisAlignment: CrossAxisAlignment.start,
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
                        // The value and its unit are separate widgets on
                        // ONE line — the old single Text ('109.36 yd' at
                        // 32px) wrapped the unit onto a second line (the
                        // user's screenshot). The unit is smaller, and
                        // FittedBox scales long values down instead of
                        // wrapping them.
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment:
                                  CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  results[i].displayValue(isBn),
                                  style: i == 0
                                      ? (emphasized?.headlineLarge ??
                                              const TextStyle(
                                                  fontSize: 32,
                                                  fontWeight:
                                                      FontWeight.w700))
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
                                if (results[i].unit.isNotEmpty) ...[
                                  const SizedBox(width: 6),
                                  Text(
                                    results[i].unit,
                                    style: TextStyle(
                                      fontSize: i == 0 ? 16 : 13,
                                      fontWeight: FontWeight.w600,
                                      color: scheme.primary,
                                      height: 1.1,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < results.length - 1) const Divider(height: 1),
                ],
                // UX Phase 1, item 4: the primary result is the biggest
                // number (first row, headline size above); the caption
                // says what the numbers are — live values for the
                // inputs currently on screen.
                const SizedBox(height: 8),
                Text(
                  tr('basedOnInputs', isBn),
                  style: TextStyle(
                      fontSize: 12, color: Theme.of(context).hintColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NumField extends StatelessWidget {
  const NumField({
    super.key,
    required this.label,
    required this.controller,
    this.unit = '',
    this.onChanged,
    this.isComputed = false,
    this.onCopy,
    this.isBn = false,
    this.errorText,
  });
  final String label;
  final TextEditingController controller;
  final String unit;
  final void Function(String)? onChanged;

  /// True for fields whose value was CALCULATED from another field
  /// (converter pages): a light-blue tint marks them apart from the
  /// fields the user types into (see the "গণনা করা" legend on those
  /// pages). Typed inputs keep the normal surface fill.
  final bool isComputed;

  /// When provided, a copy icon appears in the field so the value can
  /// be copied straight from the field itself.
  final VoidCallback? onCopy;
  final bool isBn;

  /// UX Phase 1, item 2: the field's SPECIFIC inline error, shown
  /// under the field by the standard InputDecoration (never only the
  /// generic "সঠিক সংখ্যা লিখুন"). Null means no error.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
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
          // Labels were 14px and faint — now 15px semibold in the
          // on-surface colour, with the full name + unit in the label
          // text itself (e.g. "Ne (English count)").
          labelText: label,
          labelStyle: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
          errorText: errorText,
          fillColor: isComputed
              ? scheme.primary.withValues(alpha: 0.10)
              : null,
          suffixText: unit.isEmpty ? null : unit,
          suffixStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: scheme.primary,
          ),
          suffixIcon: onCopy == null && value.text.isEmpty
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onCopy != null)
                      IconButton(
                        tooltip: isBn ? 'কপি' : 'Copy',
                        icon: const Icon(Icons.copy, size: 18),
                        onPressed: onCopy,
                      ),
                    if (value.text.isNotEmpty)
                      IconButton(
                        tooltip: 'Clear',
                        icon: const Icon(Icons.clear, size: 20),
                        onPressed: () {
                          controller.clear();
                          onChanged?.call('');
                        },
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

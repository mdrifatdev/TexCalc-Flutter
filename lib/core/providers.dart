// Riverpod state: theme, language, favourites, history.
// Persisted with SharedPreferences (keys match the React app's
// localStorage keys where possible: texcalc-theme, texcalc-lang,
// texcalc-history, texcalc-favorites).

import 'dart:convert';

import 'package:expressive_m3/expressive_m3.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';


// ─── Theme ──────────────────────────────────────────────────────────────────
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.dark;

  Future<void> load(SharedPreferences prefs) async {
    state = prefs.getString('texcalc-theme') == 'light' ? ThemeMode.light : ThemeMode.dark;
  }

  Future<void> toggle(SharedPreferences prefs) async {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await prefs.setString('texcalc-theme', state == ThemeMode.light ? 'light' : 'dark');
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

// ─── Language (Bangla default, like the React app) ──────────────────────────
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => const Locale('bn');

  Future<void> load(SharedPreferences prefs) async {
    final code = prefs.getString('texcalc-lang');
    if (code != null) state = Locale(code);
  }

  Future<void> toggle(SharedPreferences prefs) async {
    state = state.languageCode == 'bn' ? const Locale('en') : const Locale('bn');
    await prefs.setString('texcalc-lang', state.languageCode);
  }

  /// Sets the locale explicitly (first-run intro language choice).
  Future<void> setLocale(Locale locale, SharedPreferences prefs) async {
    state = locale;
    await prefs.setString('texcalc-lang', locale.languageCode);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);
final isBnProvider = Provider<bool>((ref) => ref.watch(localeProvider).languageCode == 'bn');

// ─── SharedPreferences handle ───────────────────────────────────────────────
final sharedPrefsProvider = Provider<SharedPreferences>((_) => throw UnimplementedError('prefs not loaded'));

// ─── Decimal places (result formatting, 2 / 3 / 4) ────────────────────────
/// How many decimal places results show. Default 2 (19.68); the user can
/// pick 3 (19.683) or 4 in the calculator page's ⋮ menu. Persisted as
/// 'texcalc-decimals'. The formatting itself lives in calculators.dart
/// (setResultDecimals / formatDecimal) because the registry's `r()`
/// helper formats values without a BuildContext.
class DecimalsNotifier extends Notifier<int> {
  @override
  int build() => 2;

  Future<void> load(SharedPreferences prefs) async {
    final v = prefs.getInt('texcalc-decimals');
    if (v != null && v >= 2 && v <= 4) state = v;
  }

  Future<void> set(int decimals, SharedPreferences prefs) async {
    state = decimals.clamp(2, 4);
    await prefs.setInt('texcalc-decimals', state);
  }
}

final decimalsProvider =
    NotifierProvider<DecimalsNotifier, int>(DecimalsNotifier.new);

// ─── Favourites ─────────────────────────────────────────────────────────────
class FavoritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  Future<void> load(SharedPreferences prefs) async {
    state = prefs.getStringList('texcalc-favorites')?.toSet() ?? {};
  }

  Future<void> toggle(String id, SharedPreferences prefs) async {
    final next = {...state};
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    state = next;
    await prefs.setStringList('texcalc-favorites', next.toList());
  }

  bool isFavorite(String id) => state.contains(id);
}

final favoritesProvider = NotifierProvider<FavoritesNotifier, Set<String>>(FavoritesNotifier.new);

// ─── History (last 10, like the React app) ──────────────────────────────────
class HistoryEntry {
  const HistoryEntry(
      {required this.calcId,
      required this.title,
      required this.summary,
      required this.at,
      this.inputs = const {}});
  final String calcId;
  final String title;
  final String summary;
  final DateTime at;
  /// The input values used for this calculation, so tapping the entry
  /// can reopen the calculator with the same inputs prefilled.
  final Map<String, String> inputs;

  Map<String, dynamic> toJson() => {
        'calcId': calcId,
        'title': title,
        'summary': summary,
        'at': at.toIso8601String(),
        'inputs': inputs,
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
        calcId: j['calcId'] as String,
        title: j['title'] as String,
        summary: j['summary'] as String,
        at: DateTime.parse(j['at'] as String),
        // Old entries (saved before v1.0.17) have no inputs — they still
        // open the calculator, just with its defaults.
        inputs: (j['inputs'] as Map?)?.map(
              (k, v) => MapEntry(k as String, v as String),
            ) ??
            const {},
      );
}

class HistoryNotifier extends Notifier<List<HistoryEntry>> {
  @override
  List<HistoryEntry> build() => [];

  Future<void> load(SharedPreferences prefs) async {
    final raw = prefs.getString('texcalc-history');
    if (raw == null) return;
    try {
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      // Bug 7: one corrupt entry must not wipe the whole history —
      // skip the bad entries and keep the good ones.
      final entries = <HistoryEntry>[];
      for (final item in list) {
        try {
          entries.add(HistoryEntry.fromJson(item));
        } catch (_) {
          // Skip this entry; the rest still load.
        }
      }
      state = entries;
    } catch (_) {
      state = [];
    }
  }

  Future<void> add(HistoryEntry entry, SharedPreferences prefs) async {
    final next = [entry, ...state].take(10).toList();
    state = next;
    await prefs.setString('texcalc-history', jsonEncode(next.map((e) => e.toJson()).toList()));
  }

  Future<void> clear(SharedPreferences prefs) async {
    state = [];
    await prefs.remove('texcalc-history');
  }

  /// Removes a single entry (per-item delete on the History tab).
  Future<void> removeAt(int index, SharedPreferences prefs) async {
    if (index < 0 || index >= state.length) return;
    final next = [...state]..removeAt(index);
    state = next;
    await prefs.setString('texcalc-history', jsonEncode(next.map((e) => e.toJson()).toList()));
  }
}

final historyProvider = NotifierProvider<HistoryNotifier, List<HistoryEntry>>(HistoryNotifier.new);

// ─── Recent searches ────────────────────────────────────────────────────────
/// The user's recent calculator searches, most recent first, kept
/// LOCAL ONLY in SharedPreferences (no analytics, no network — Phase 1
/// item 5). Shown as chips on the Search tab when the field is empty.
class RecentSearchesNotifier extends Notifier<List<String>> {
  static const int maxRecent = 8;
  static const String prefsKey = 'texcalc-recent-searches';

  @override
  List<String> build() => [];

  Future<void> load(SharedPreferences prefs) async {
    final raw = prefs.getStringList(prefsKey);
    if (raw != null) state = raw.take(maxRecent).toList();
  }

  /// Records a search: deduped, most recent first, capped at 8.
  /// Blank queries and one-letter queries are not stored.
  Future<void> add(String query, SharedPreferences prefs) async {
    final q = query.trim();
    if (q.length < 2) return;
    final next = [q, ...state.where((s) => s.toLowerCase() != q.toLowerCase())]
        .take(maxRecent)
        .toList();
    state = next;
    await prefs.setStringList(prefsKey, next);
  }

  Future<void> clear(SharedPreferences prefs) async {
    state = [];
    await prefs.remove(prefsKey);
  }
}

final recentSearchesProvider =
    NotifierProvider<RecentSearchesNotifier, List<String>>(
        RecentSearchesNotifier.new);

// ─── Theme ──────────────────────────────────────────────────────────────────
// Editorial Ink design system (Material 3 Expressive): paper + ink
// neutrals, cobalt primary, vermilion reserved for the single most
// important action (Calculate) and favourite stars. Dark primary is a
// lighter cobalt (#93C5FD) so small cobalt text/icons keep 4.5:1+
// contrast on the ink background; the deeper #2563EB is used for fills.
// Bright vermilion (#EF4444) is never a CTA fill — white on it is only
// ~3.9:1; the deep #B91C1C is the CTA fill.
const Color texCobalt = Color(0xFF2563EB); // cobalt fill (dark theme)
const Color texCobaltLight = Color(0xFF1D4ED8); // cobalt fill (light theme)
const Color texCobaltText = Color(0xFF93C5FD); // dark-theme primary (text/icons)
const Color texCobaltDeep = Color(0xFF1E3A8A); // primaryContainer (dark)
const Color texVermilion = Color(0xFFB91C1C); // CTA (both themes)
const Color texInkBg = Color(0xFF0E1116); // dark background
const Color texInkSurface = Color(0xFF161A21); // dark surface
const Color texPaperBg = Color(0xFFF7F5F0); // light background (paper)

/// Editorial Ink + Material 3 Expressive theme (expressive_m3 package):
/// expressive shape scale (xs 4 / s 8 / m 12 / l 16 / xl 28 / xl+ 32 / pill),
/// 8-point spacing, surface-container tiers, emphasized type scale, and
/// shared-axis page transitions. Dark is the ink theme; light is a genuine
/// paper design (warm off-white, white cards, ink text), not an inverted
/// dark theme. Sora stays the bundled offline font.
ThemeData buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;

  // ── Colour scheme ────────────────────────────────────────────────────────
  // Explicit Editorial Ink tokens (contrast-measured, WCAG AA). fromSeed
  // only supplies the fields copyWith does not override.
  final scheme = ColorScheme.fromSeed(
    seedColor: texCobalt,
    brightness: brightness,
  ).copyWith(
    primary: isDark ? texCobaltText : texCobaltLight,
    onPrimary: isDark ? texInkBg : Colors.white,
    primaryContainer: isDark ? texCobaltDeep : const Color(0xFFDBEAFE),
    onPrimaryContainer: isDark ? const Color(0xFFDBEAFE) : texCobaltDeep,
    secondary: texVermilion,
    onSecondary: Colors.white,
    secondaryContainer: isDark ? const Color(0xFF450A0A) : const Color(0xFFFECACA),
    onSecondaryContainer: isDark ? const Color(0xFFFECACA) : const Color(0xFF450A0A),
    tertiary: isDark ? const Color(0xFFD6CDB8) : const Color(0xFF57534E),
    onTertiary: isDark ? texInkBg : Colors.white,
    error: isDark ? const Color(0xFFF87171) : texVermilion,
    onError: isDark ? texInkBg : Colors.white,
    // Surface-container tiers (dark-mode-design skill: elevation through
    // lighter shades, not shadows).
    surface: isDark ? texInkSurface : Colors.white,
    surfaceContainerLowest: isDark ? const Color(0xFF0A0D12) : Colors.white,
    surfaceContainerLow: isDark ? const Color(0xFF12161D) : const Color(0xFFF0EDE6),
    surfaceContainer: isDark ? const Color(0xFF1C212B) : const Color(0xFFE7E2D6),
    surfaceContainerHigh: isDark ? const Color(0xFF262C38) : const Color(0xFFDCD5C6),
    surfaceContainerHighest: isDark ? const Color(0xFF313947) : const Color(0xFFC9C0AD),
    onSurface: isDark ? const Color(0xFFE8EAF0) : const Color(0xFF14171C),
    onSurfaceVariant: isDark ? const Color(0xFFA7AEC0) : const Color(0xFF4B5563),
    outline: isDark ? const Color(0xFF2E3542) : const Color(0xFFD9D4C7),
    outlineVariant: isDark ? const Color(0xFF232936) : const Color(0xFFE7E2D6),
    surfaceTint: isDark ? texCobaltText : texCobaltLight,
  );

  final borderColor =
      isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.07);
  final bgColor = isDark ? texInkBg : texPaperBg;
  final onBg = isDark ? const Color(0xFFE8EAF0) : const Color(0xFF14171C);

  // ── Emphasized type scale (M3 Expressive): bolder headings, tighter
  // tracking on labels — built on Sora (static bundled font, no ROND axis).
  final textTheme = TextTheme(
    displayLarge: TextStyle(fontSize: 40, fontWeight: FontWeight.w700, height: 1.15, letterSpacing: -0.5, color: onBg),
    headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, height: 1.2, letterSpacing: -0.25, color: onBg),
    headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, height: 1.2, color: onBg),
    headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 1.25, color: onBg),
    titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, height: 1.3, color: onBg),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.4, letterSpacing: 0.15, color: onBg),
    titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, height: 1.4, letterSpacing: 0.1, color: onBg),
    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, height: 1.5, letterSpacing: 0.15, color: onBg),
    bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.5, letterSpacing: 0.25, color: onBg),
    bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, height: 1.5, letterSpacing: 0.4, color: onBg),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, height: 1.4, letterSpacing: 0.1, color: onBg),
    labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, height: 1.35, letterSpacing: 0.5, color: onBg),
    labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, height: 1.35, letterSpacing: 0.5, color: onBg),
  );

  final cardBorder = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(28),
    side: BorderSide(color: borderColor, width: 1),
  );

  return ThemeData(
    colorScheme: scheme,
    brightness: brightness,
    useMaterial3: true,
    // Bundled Sora font (assets/fonts/) — works fully offline.
    fontFamily: 'Sora',
    textTheme: textTheme,
    // M3 Expressive: emphasized type scale as a ThemeExtension, and
    // shared-axis page transitions (no black flash between screens).
    extensions: [EmphasizedTextTheme.of(textTheme)],
    pageTransitionsTheme: expressivePageTransitionsTheme,
    scaffoldBackgroundColor: bgColor,
    cardColor: isDark ? texInkSurface : Colors.white,
    dividerColor: borderColor,
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: cardBorder,
      color: isDark ? texInkSurface : Colors.white,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: bgColor,
      foregroundColor: onBg,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: onBg),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      // v1.0.30 (screenshot feedback, item 3 — card-in-card): the old
      // light fill was plain white, exactly the card surface, so the
      // pill fields melted into the CalculateCard with only a faint
      // 7%-black hairline between them. The fill is now a warm grey
      // (light) / a lighter ink (dark) that always differs from the
      // card surface, and the border is a visible warm grey / slate
      // instead of a near-invisible alpha hairline. Contrast checked:
      // light border vs fill 1.54:1, vs card 1.81:1; dark border vs
      // fill 1.78:1, vs card 2.22:1 — a clear boundary in both themes.
      fillColor: isDark ? const Color(0xFF262C38) : const Color(0xFFF0EDE6),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(
            color: isDark
                ? const Color(0xFF4A5262)
                : const Color(0xFFC9C0AD),
            width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(
            color: isDark
                ? const Color(0xFF4A5262)
                : const Color(0xFFC9C0AD),
            width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: scheme.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: scheme.error, width: 2),
      ),
      // v1.0.30 (screenshot feedback, item 4): floating labels were
      // small + faint wherever a field relied on the theme default
      // (dropdowns, count fields) — the label is now 15px semibold in
      // the full on-surface colour, floating and resting alike, so it
      // never reads as a faded hint. NumField sets the same style
      // explicitly; this is the fallback that makes it app-wide.
      labelStyle: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      floatingLabelStyle: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        // Flat deep vermilion CTA (Editorial Ink) — white on #B91C1C is
        // 6.47:1. Never bright vermilion (#EF4444, ~3.9:1).
        backgroundColor: texVermilion,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: isDark ? texCobalt : texCobaltLight,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: onBg,
        side: BorderSide(color: borderColor, width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: scheme.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      side: BorderSide(color: borderColor),
      labelStyle: const TextStyle(fontWeight: FontWeight.bold),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      backgroundColor: isDark ? texInkSurface : Colors.white,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      backgroundColor: isDark ? texInkSurface : Colors.white,
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 0,
      backgroundColor: isDark ? texInkSurface : Colors.white,
      indicatorColor: isDark ? texCobaltDeep : const Color(0xFFDBEAFE),
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant,
            size: 24,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
            fontSize: 13,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w400,
            color: states.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant,
          )),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark ? const Color(0xFF262C38) : const Color(0xFF14171C),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    ),
  );
}

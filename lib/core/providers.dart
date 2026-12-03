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
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);
final isBnProvider = Provider<bool>((ref) => ref.watch(localeProvider).languageCode == 'bn');

// ─── SharedPreferences handle ───────────────────────────────────────────────
final sharedPrefsProvider = Provider<SharedPreferences>((_) => throw UnimplementedError('prefs not loaded'));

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
  const HistoryEntry({required this.calcId, required this.title, required this.summary, required this.at});
  final String calcId;
  final String title;
  final String summary;
  final DateTime at;

  Map<String, dynamic> toJson() => {
        'calcId': calcId,
        'title': title,
        'summary': summary,
        'at': at.toIso8601String(),
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
        calcId: j['calcId'] as String,
        title: j['title'] as String,
        summary: j['summary'] as String,
        at: DateTime.parse(j['at'] as String),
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
      state = list.map(HistoryEntry.fromJson).toList();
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
}

final historyProvider = NotifierProvider<HistoryNotifier, List<HistoryEntry>>(HistoryNotifier.new);

// ─── Theme ──────────────────────────────────────────────────────────────────
// Royal Indigo design system (Material 3 Expressive):
// violet primary + amber/gold secondary (brand continuity with the React
// app's amber accent). Dark primary is a lighter violet (#A78BFA) so small
// violet text/icons keep 4.5:1+ contrast on the indigo background; the
// deeper #8B5CF6 is used for fills and gradients.
const Color texAccent = Color(0xFFF59E0B); // amber — brand secondary
const Color texAccentDeep = Color(0xFFD97706);
const Color texGold = Color(0xFFFBBF24);

const Color texViolet = Color(0xFF8B5CF6); // M3E primary (fills/gradients)
const Color texVioletLight = Color(0xFFA78BFA); // dark-theme primary (text/icons)
const Color texVioletDeep = Color(0xFF6D28D9);
const Color texVioletDark = Color(0xFF4C1D95);
const Color texIndigoBg = Color(0xFF14101F);
const Color texIndigoSurface = Color(0xFF1E1830);
const Color texIndigoSurfaceHigh = Color(0xFF2D2547);

/// Royal Indigo + Material 3 Expressive theme (expressive_m3 package):
/// expressive shape scale (xs 4 / s 8 / m 12 / l 16 / xl 28 / xl+ 32 / pill),
/// 8-point spacing, surface-container tiers, emphasized type scale, and
/// shared-axis page transitions. Dark is the default premium look; light is
/// a soft lavender-white. Sora stays the bundled offline font.
ThemeData buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;

  // ── Colour scheme ────────────────────────────────────────────────────────
  final scheme = ColorScheme.fromSeed(
    seedColor: texViolet,
    brightness: brightness,
    primary: isDark ? texVioletLight : const Color(0xFF7C3AED),
    // Amber secondary is darker in light mode so bold amber text keeps
    // 4.5:1 contrast on white surfaces.
    secondary: isDark ? texAccent : const Color(0xFFB45309),
    tertiary: isDark ? texGold : const Color(0xFF92400E),
  ).copyWith(
    // Surface-container tiers (dark-mode-design skill: elevation through
    // lighter shades, not shadows).
    surface: isDark ? texIndigoSurface : Colors.white,
    surfaceContainerLowest: isDark ? const Color(0xFF100C1A) : Colors.white,
    surfaceContainerLow: isDark ? texIndigoSurface : const Color(0xFFF1EDFB),
    surfaceContainer: isDark ? const Color(0xFF251F3D) : const Color(0xFFEAE4F8),
    surfaceContainerHigh: isDark ? texIndigoSurfaceHigh : const Color(0xFFE2D9F5),
    surfaceContainerHighest: isDark ? const Color(0xFF372E55) : const Color(0xFFD8CDEF),
    onSurface: isDark ? const Color(0xFFEDEAF6) : const Color(0xFF1A1626),
    onSurfaceVariant: isDark ? const Color(0xFFC9C3DE) : const Color(0xFF5B5470),
    outline: isDark ? const Color(0xFF4A4364) : const Color(0xFFC9C0DD),
    outlineVariant: isDark ? const Color(0xFF352E4E) : const Color(0xFFE0D8F0),
    primaryContainer: isDark ? texVioletDeep : const Color(0xFFE9DFFF),
    onPrimaryContainer: isDark ? const Color(0xFFE9DFFF) : const Color(0xFF2E1065),
    secondaryContainer: isDark ? const Color(0xFF4A2C00) : const Color(0xFFFFEDC2),
    onSecondaryContainer: isDark ? const Color(0xFFFFD98A) : const Color(0xFF4A2C00),
  );

  final borderColor =
      isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.07);
  final bgColor = isDark ? texIndigoBg : const Color(0xFFF6F4FB);
  final onBg = isDark ? const Color(0xFFEDEAF6) : const Color(0xFF1A1626);

  // ── Emphasized type scale (M3 Expressive): bolder headings, tighter
  // tracking on labels — built on Sora (static bundled font, no ROND axis).
  final textTheme = TextTheme(
    displayLarge: TextStyle(fontSize: 40, fontWeight: FontWeight.w700, height: 1.15, letterSpacing: -0.5, color: onBg),
    headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, height: 1.2, letterSpacing: -0.25, color: onBg),
    headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, height: 1.2, color: onBg),
    headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 1.25, color: onBg),
    titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, height: 1.3, color: onBg),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.4, letterSpacing: 0.15, color: onBg),
    titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.4, letterSpacing: 0.1, color: onBg),
    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, height: 1.5, letterSpacing: 0.15, color: onBg),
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
    cardColor: isDark ? texIndigoSurface : Colors.white,
    dividerColor: borderColor,
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: cardBorder,
      color: isDark ? texIndigoSurface : Colors.white,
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
      fillColor: isDark ? texIndigoSurfaceHigh : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: borderColor, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: borderColor, width: 1),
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: texAccent,
        foregroundColor: Colors.black,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: isDark ? const Color(0xFF1A1030) : Colors.white,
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
      backgroundColor: isDark ? texIndigoSurface : Colors.white,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      backgroundColor: isDark ? texIndigoSurface : Colors.white,
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark ? texIndigoSurfaceHigh : const Color(0xFF2A2140),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    ),
  );
}

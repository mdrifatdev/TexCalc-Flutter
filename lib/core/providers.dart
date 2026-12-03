// Riverpod state: theme, language, favourites, history.
// Persisted with SharedPreferences (keys match the React app's
// localStorage keys where possible: texcalc-theme, texcalc-lang,
// texcalc-history, texcalc-favorites).

import 'dart:convert';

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
const Color texAccent = Color(0xFFF59E0B); // same accent as the React app
const Color texAccentDeep = Color(0xFFD97706);
const Color texGold = Color(0xFFFBBF24);

/// Premium dark/light theme: deep layered backgrounds, subtle hairline
/// borders on cards, warm light theme, larger radii, amber/gold brand.
ThemeData buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: texAccent,
    brightness: brightness,
    primary: texAccent,
    secondary: texGold,
  );
  final borderColor =
      isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.07);
  final cardBorder = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(20),
    side: BorderSide(color: borderColor, width: 1),
  );
  return ThemeData(
    colorScheme: scheme,
    brightness: brightness,
    useMaterial3: true,
    // Bundled Sora font (assets/fonts/) — works fully offline.
    fontFamily: 'Sora',
    scaffoldBackgroundColor: isDark ? const Color(0xFF0A0C11) : const Color(0xFFFAF7F2),
    cardColor: isDark ? const Color(0xFF14171F) : Colors.white,
    dividerColor: borderColor,
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: cardBorder,
      color: isDark ? const Color(0xFF14171F) : Colors.white,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? const Color(0xFF0A0C11) : const Color(0xFFFAF7F2),
      foregroundColor: isDark ? Colors.white : const Color(0xFF1A1A1A),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white : const Color(0xFF1A1A1A),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? const Color(0xFF1C2029) : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: borderColor, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: borderColor, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: texAccent, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: texAccent,
        foregroundColor: Colors.black,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: isDark ? Colors.white : const Color(0xFF1A1A1A),
        side: BorderSide(color: borderColor, width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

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

ThemeData buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: texAccent,
    brightness: brightness,
    primary: texAccent,
  );
  return ThemeData(
    colorScheme: scheme,
    brightness: brightness,
    useMaterial3: true,
    scaffoldBackgroundColor: isDark ? const Color(0xFF0F1117) : const Color(0xFFF8F9FC),
    cardColor: isDark ? const Color(0xFF1A1D27) : Colors.white,
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? const Color(0xFF0F1117) : const Color(0xFFF8F9FC),
      foregroundColor: isDark ? Colors.white : Colors.black87,
      elevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? const Color(0xFF232635) : const Color(0xFFEFF1F6),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: texAccent,
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    ),
  );
}

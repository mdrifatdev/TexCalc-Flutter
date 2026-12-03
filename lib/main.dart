import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/providers.dart';
import 'pages/calculator_page.dart';
import 'pages/category_page.dart';
import 'pages/home_page.dart';

final _router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomePage()),
    GoRoute(
      path: '/category/:id',
      builder: (context, state) => CategoryPage(categoryId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/calc/:id',
      builder: (context, state) => CalculatorPage(calcId: state.pathParameters['id']!),
    ),
  ],
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  final container = ProviderContainer(overrides: [
    sharedPrefsProvider.overrideWithValue(prefs),
  ]);
  // Load persisted state before the first frame.
  await container.read(themeModeProvider.notifier).load(prefs);
  await container.read(localeProvider.notifier).load(prefs);
  await container.read(favoritesProvider.notifier).load(prefs);
  await container.read(historyProvider.notifier).load(prefs);

  runApp(UncontrolledProviderScope(container: container, child: const TexCalcApp()));
}

class TexCalcApp extends ConsumerWidget {
  const TexCalcApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    return MaterialApp.router(
      title: 'TexCalc',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: buildTheme(Brightness.light).copyWith(
        textTheme: GoogleFonts.soraTextTheme(buildTheme(Brightness.light).textTheme),
      ),
      darkTheme: buildTheme(Brightness.dark).copyWith(
        textTheme: GoogleFonts.soraTextTheme(buildTheme(Brightness.dark).textTheme),
      ),
      locale: locale,
      supportedLocales: const [Locale('bn'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: _router,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/providers.dart';
import 'pages/calculator_page.dart';
import 'pages/category_page.dart';
import 'pages/costing_pages.dart';
import 'pages/home_page.dart';
import 'pages/intro_page.dart';
import 'pages/knowledge_base_page.dart';

/// Router: '/' is the 4-tab home shell. First launch shows the intro
/// ('/intro', gated on the 'texcalc-intro-seen' flag); the calc route
/// accepts saved history inputs via [GoRouterState.extra] so a tapped
/// history entry reopens with its values prefilled.
GoRouter buildRouter(
    {required bool showIntro, required SharedPreferences prefs}) {
  late final GoRouter router;
  router = GoRouter(
    initialLocation: showIntro ? '/intro' : '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomePage()),
      GoRoute(
        path: '/intro',
        builder: (context, state) => IntroPage(onFinished: () async {
          await prefs.setBool('texcalc-intro-seen', true);
          router.go('/');
        }),
      ),
      GoRoute(
        path: '/knowledge',
        builder: (context, state) => const KnowledgeBasePage(),
      ),
      GoRoute(
        path: '/smv-ops',
        builder: (context, state) => SmvBreakdownPage(
          initialInputs: state.extra as Map<String, String>?,
        ),
      ),
      GoRoute(
        path: '/cost-sheet',
        builder: (context, state) => CostSheetPage(
          initialInputs: state.extra as Map<String, String>?,
        ),
      ),
      GoRoute(
        path: '/category/:id',
        builder: (context, state) =>
            CategoryPage(categoryId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/calc/:id',
        builder: (context, state) => CalculatorPage(
          calcId: state.pathParameters['id']!,
          initialInputs: state.extra as Map<String, String>?,
        ),
      ),
    ],
  );
  return router;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  final container = ProviderContainer(overrides: [
    sharedPrefsProvider.overrideWithValue(prefs),
  ]);
  // Load persisted state before the first frame.
  await container.read(themeModeProvider.notifier).load(prefs);
  await container.read(localeProvider.notifier).load(prefs);
  await container.read(decimalsProvider.notifier).load(prefs);
  await container.read(favoritesProvider.notifier).load(prefs);
  await container.read(historyProvider.notifier).load(prefs);
  await container.read(recentSearchesProvider.notifier).load(prefs);

  runApp(UncontrolledProviderScope(
    container: container,
    child: TexCalcApp(
      router: buildRouter(
        showIntro: prefs.getBool('texcalc-intro-seen') != true,
        prefs: prefs,
      ),
    ),
  ));
}

class TexCalcApp extends ConsumerWidget {
  const TexCalcApp({super.key, required this.router});
  final GoRouter router;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    return MaterialApp.router(
      title: 'TexCalc',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      locale: locale,
      supportedLocales: const [Locale('bn'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }
}

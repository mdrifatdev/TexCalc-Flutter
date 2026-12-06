// First-run intro: 3 small screens shown ONCE on first launch, skippable.
// Page 1 welcomes and offers the LANGUAGE choice (Bangla/English —
// applied immediately). Page 2 shows what the app does (63 calculators,
// live results, works offline). Page 3 shows how to use it (search, star,
// history) and a "শুরু করুন" button. The parent (main.dart) gates it on
// the 'texcalc-intro-seen' flag and calls [onFinished] to mark it seen
// and navigate home.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/localization.dart';
import '../core/providers.dart';

class IntroPage extends ConsumerStatefulWidget {
  const IntroPage({super.key, required this.onFinished});
  final VoidCallback onFinished;

  @override
  ConsumerState<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends ConsumerState<IntroPage> {
  final _pageController = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onFinished();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBn = ref.watch(isBnProvider);
    final prefs = ref.read(sharedPrefsProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip (pages 1–2 only).
            Align(
              alignment: Alignment.centerRight,
              child: _page < 2
                  ? TextButton(
                      style: TextButton.styleFrom(
                          minimumSize: const Size(64, 48)),
                      onPressed: widget.onFinished,
                      child: Text(tr('introSkip', isBn)),
                    )
                  : const SizedBox(height: 48),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  _introPage(
                    context: context,
                    icon: Icons.calculate,
                    title: tr('introTitle1', isBn),
                    body: tr('introBody1', isBn),
                    child: Column(
                      children: [
                        const SizedBox(height: 24),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(tr('introLanguage', isBn),
                              style: Theme.of(context).textTheme.titleMedium),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _languageButton(
                                context: context,
                                label: 'বাংলা',
                                selected: isBn,
                                onTap: () => ref
                                    .read(localeProvider.notifier)
                                    .setLocale(const Locale('bn'), prefs),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _languageButton(
                                context: context,
                                label: 'English',
                                selected: !isBn,
                                onTap: () => ref
                                    .read(localeProvider.notifier)
                                    .setLocale(const Locale('en'), prefs),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _introPage(
                    context: context,
                    icon: Icons.bolt,
                    title: tr('introTitle2', isBn),
                    body: tr('introBody2', isBn),
                    child: Column(
                      children: [
                        const SizedBox(height: 24),
                        _featureRow(context, Icons.calculate,
                            '${isBn ? '৬৩' : '63'} ${tr('calculators', isBn)}'),
                        const SizedBox(height: 12),
                        _featureRow(
                            context,
                            Icons.bolt,
                            isBn
                                ? 'টাইপ করলেই লাইভ ফলাফল'
                                : 'Live results as you type'),
                        const SizedBox(height: 12),
                        _featureRow(context, Icons.wifi_off,
                            tr('offlineWorks', isBn)),
                      ],
                    ),
                  ),
                  _introPage(
                    context: context,
                    icon: Icons.search,
                    title: tr('introTitle3', isBn),
                    body: tr('introBody3', isBn),
                    child: Column(
                      children: [
                        const SizedBox(height: 24),
                        _featureRow(
                            context,
                            Icons.search,
                            isBn
                                ? 'সার্চ ট্যাবে লিখে খুঁজুন'
                                : 'Search from the Search tab'),
                        const SizedBox(height: 12),
                        _featureRow(
                            context,
                            Icons.star,
                            isBn
                                ? 'তারকা চাপলে প্রিয়তে যাবে'
                                : 'Tap the star to favourite'),
                        const SizedBox(height: 12),
                        _featureRow(
                            context,
                            Icons.history,
                            isBn
                                ? 'ইতিহাস থেকে আবার খুলুন'
                                : 'Reopen from history'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Dots + Next / Start.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    width: i == _page ? 24 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: i == _page
                          ? scheme.primary
                          : scheme.onSurfaceVariant.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _next,
                  child: Text(
                      _page < 2 ? tr('introNext', isBn) : tr('introStart', isBn)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _introPage({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String body,
    required Widget child,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Icon(icon, size: 44, color: scheme.primary),
        ),
        const SizedBox(height: 24),
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        Text(body,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: scheme.onSurfaceVariant, height: 1.6)),
        child,
      ],
    );
  }

  Widget _languageButton({
    required BuildContext context,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 56,
      child: FilledButton.tonal(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: selected
              ? scheme.primary
              : scheme.primary.withValues(alpha: 0.10),
          foregroundColor:
              selected ? scheme.onPrimary : scheme.onSurface,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
        ),
        child: Text(label,
            style:
                const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _featureRow(BuildContext context, IconData icon, String text) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: scheme.primary, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w600, height: 1.4)),
        ),
      ],
    );
  }
}

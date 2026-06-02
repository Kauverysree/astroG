import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/i18n/app_lang.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_provider.dart';

/// Fixed global top bar shown above every main screen. Hosts the global
/// EN/தமிழ் language toggle, the light/dark toggle and notifications.
class GlobalHeader extends ConsumerWidget {
  const GlobalHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final scheme = context.scheme;
    final lang = ref.watch(langProvider);
    final l = L10n.of(lang);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final location = GoRouterState.of(context).matchedLocation;

    final isDashboard = location == AppRoutes.dashboard;
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? l.goodMorning : hour < 17 ? l.goodAfternoon : l.goodEvening;

    final title = switch (location) {
      AppRoutes.bookings  => l.bookings,
      AppRoutes.customers => l.customers,
      AppRoutes.payments  => l.payments,
      AppRoutes.analytics => l.insights,
      AppRoutes.settings  => l.settings,
      _ => greeting,
    };

    return Container(
      color: t.card,
      padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 8, 12, 10),
      child: Row(
        children: [
          if (isDashboard)
            Container(
              width: 40, height: 40,
              margin: const EdgeInsets.only(right: 10),
              decoration: const BoxDecoration(gradient: AppColors.brandGradient, shape: BoxShape.circle),
              child: const Center(child: Text('ॐ', style: TextStyle(color: Colors.white, fontSize: 20))),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isDashboard)
                  Text(greeting, style: TextStyle(fontSize: 12, color: t.muted)),
                Text(
                  isDashboard ? l.astrologer : title,
                  style: GoogleFonts.notoSerif(
                    fontSize: 18, fontWeight: FontWeight.bold, color: scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          _LangToggle(lang: lang, onTap: () => ref.read(langProvider.notifier).toggle()),
          const SizedBox(width: 6),
          _IconBtn(
            icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            onTap: () => ref.read(themeModeProvider.notifier).toggle(),
          ),
          _IconBtn(
            icon: location == AppRoutes.settings ? Icons.settings_rounded : Icons.settings_outlined,
            onTap: () => context.go(AppRoutes.settings),
          ),
        ],
      ),
    );
  }
}

class _LangToggle extends StatelessWidget {
  const _LangToggle({required this.lang, required this.onTap});
  final String lang;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ta = lang == 'ta';
    final t = context.tokens;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.saffron.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.saffron.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.translate_rounded, size: 13, color: AppColors.saffron),
            const SizedBox(width: 5),
            const Text('Translate',
                style: TextStyle(
                    fontSize: 11,
                    color: AppColors.saffron,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, color: context.scheme.onSurface, size: 22),
      visualDensity: VisualDensity.compact,
    );
  }
}

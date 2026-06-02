import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/router/app_router.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../features/auth/application/auth_provider.dart';
import '../../../../../core/theme/theme_provider.dart';

/// Separate shell for master_admin. Deep-indigo premium look (spec §7.1).
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.child});
  final Widget child;

  static const _tabs = [
    (icon: Icons.dashboard_rounded,    label: 'Platform',  route: AppRoutes.admin),
    (icon: Icons.store_rounded,        label: 'Tenants',   route: AppRoutes.adminTenants),
    (icon: Icons.person_add_rounded,   label: 'Add User',  route: AppRoutes.adminUsers),
  ];

  int _idx(BuildContext ctx) {
    final loc = GoRouterState.of(ctx).matchedLocation;
    final i = _tabs.indexWhere((t) => t.route == loc);
    return i == -1 ? 0 : i;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final idx = _idx(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0820),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: Container(
          color: const Color(0xFF1A0F2E),
          padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 8, 12, 10),
          child: Row(
            children: [
              Container(
                width: 36, height: 36,
                decoration: const BoxDecoration(gradient: AppColors.brandGradient, shape: BoxShape.circle),
                child: const Center(child: Text('ॐ', style: TextStyle(color: Colors.white, fontSize: 18))),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text('ASTRO-G Admin',
                    style: GoogleFonts.notoSerif(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              IconButton(
                icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, color: Colors.white70),
                onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
              ),
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: Colors.white70),
                onPressed: () async {
                  await ref.read(authStateProvider.notifier).logout();
                  if (context.mounted) context.go(AppRoutes.login);
                },
              ),
            ],
          ),
        ),
      ),
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A0F2E),
          border: const Border(top: BorderSide(color: Color(0xFF2D1B69))),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 12)],
        ),
        child: NavigationBar(
          selectedIndex: idx,
          height: 64,
          backgroundColor: Colors.transparent,
          indicatorColor: AppColors.gold.withValues(alpha: 0.22),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (i) => context.go(_tabs[i].route),
          destinations: [
            for (final t in _tabs)
              NavigationDestination(
                icon: Icon(t.icon, color: Colors.white38),
                selectedIcon: Icon(t.icon, color: AppColors.gold),
                label: t.label,
              ),
          ],
        ),
      ),
    );
  }
}

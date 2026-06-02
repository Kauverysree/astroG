import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/i18n/app_lang.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import 'global_header.dart';
import 'muhurtham_banner.dart';

/// App scaffold: fixed global header + scrolling panchang banner on top of the
/// current screen, with a bottom navigation bar.
class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.child});
  final Widget child;

  static const _routes = [
    (icon: Icons.dashboard_outlined,      active: Icons.dashboard_rounded,      route: AppRoutes.dashboard),
    (icon: Icons.calendar_month_outlined, active: Icons.calendar_month_rounded, route: AppRoutes.bookings),
    (icon: Icons.people_alt_outlined,     active: Icons.people_alt_rounded,     route: AppRoutes.customers),
    (icon: Icons.payments_outlined,       active: Icons.payments_rounded,       route: AppRoutes.payments),
    (icon: Icons.bar_chart_outlined,      active: Icons.bar_chart_rounded,      route: AppRoutes.analytics),
  ];

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final idx = _routes.indexWhere((d) => d.route == location);
    return idx == -1 ? 0 : idx;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = _currentIndex(context);
    final t = context.tokens;
    final l = L10n.of(ref.watch(langProvider));
    final labels = [l.dashboard, l.bookings, l.customers, l.payments, l.insights];

    return Scaffold(
      body: Column(
        children: [
          const GlobalHeader(),
          const MuhurthamBanner(),
          Expanded(child: child),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: t.card,
          border: Border(top: BorderSide(color: t.cardBorder)),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, -2)),
          ],
        ),
        child: NavigationBar(
          selectedIndex: current,
          height: 64,
          backgroundColor: Colors.transparent,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (i) => context.go(_routes[i].route),
          destinations: [
            for (var i = 0; i < _routes.length; i++)
              NavigationDestination(
                icon: Icon(_routes[i].icon),
                selectedIcon: Icon(_routes[i].active),
                label: labels[i],
              ),
          ],
        ),
      ),
    );
  }
}

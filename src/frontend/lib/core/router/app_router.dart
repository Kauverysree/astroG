import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/application/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/onboarding/presentation/screens/splash_screen.dart';
import '../../features/bookings/presentation/screens/bookings_screen.dart';
import '../../features/customers/presentation/screens/customers_screen.dart';
import '../../features/calendar/presentation/screens/calendar_screen.dart';
import '../../features/payments/presentation/screens/payments_screen.dart';
import '../../features/analytics/presentation/screens/analytics_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/admin_tenants_screen.dart';
import '../../features/admin/presentation/screens/admin_users_screen.dart';
import '../../features/admin/presentation/widgets/admin_shell.dart';
import '../../features/services/presentation/screens/services_screen.dart';
import '../../shared/widgets/main_shell.dart';

class AppRoutes {
  static const splash         = '/';
  static const onboarding     = '/onboarding';
  static const login          = '/login';
  static const dashboard      = '/dashboard';
  static const bookings       = '/bookings';
  static const customers      = '/customers';
  static const calendar       = '/calendar';
  static const payments       = '/payments';
  static const analytics      = '/analytics';
  static const settings       = '/settings';
  static const services       = '/services';
  // Admin (master_admin only)
  static const admin          = '/admin';
  static const adminTenants   = '/admin/tenants';
  static const adminUsers     = '/admin/users';
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: _AuthNotifier(ref),
    redirect: (context, state) {
      final auth        = ref.read(authStateProvider);
      final isLoggedIn  = auth.isLoggedIn;
      final isAdmin     = auth.role == 'master_admin';
      final loc         = state.matchedLocation;

      final onSplash    = loc == AppRoutes.splash;
      final onPublic    = onSplash || loc == AppRoutes.onboarding || loc == AppRoutes.login;
      final onAdmin     = loc.startsWith('/admin');

      if (onSplash) return null;
      if (!isLoggedIn && !onPublic) return AppRoutes.login;

      if (isLoggedIn && loc == AppRoutes.login) {
        return isAdmin ? AppRoutes.admin : AppRoutes.dashboard;
      }
      // Keep admin users inside the admin shell
      if (isLoggedIn && isAdmin && !onAdmin) return AppRoutes.admin;
      // Keep regular users out of admin
      if (isLoggedIn && !isAdmin && onAdmin) return AppRoutes.dashboard;

      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.splash,     builder: (_, _) => const SplashScreen()),
      GoRoute(path: AppRoutes.onboarding, builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: AppRoutes.login,      builder: (_, _) => const LoginScreen()),

      // ── Regular user shell ─────────────────────────────────────────
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(path: AppRoutes.dashboard,  builder: (_, _) => const DashboardScreen()),
          GoRoute(path: AppRoutes.bookings,   builder: (_, _) => const BookingsScreen()),
          GoRoute(path: AppRoutes.customers,  builder: (_, _) => const CustomersScreen()),
          GoRoute(path: AppRoutes.calendar,   builder: (_, _) => const CalendarScreen()),
          GoRoute(path: AppRoutes.payments,   builder: (_, _) => const PaymentsScreen()),
          GoRoute(path: AppRoutes.analytics,  builder: (_, _) => const AnalyticsScreen()),
          GoRoute(path: AppRoutes.settings,   builder: (_, _) => const SettingsScreen()),
          GoRoute(path: AppRoutes.services,   builder: (_, _) => const ServicesScreen()),
        ],
      ),

      // ── Admin shell ────────────────────────────────────────────────
      ShellRoute(
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(path: AppRoutes.admin,        builder: (_, _) => const AdminDashboardScreen()),
          GoRoute(path: AppRoutes.adminTenants, builder: (_, _) => const AdminTenantsScreen()),
          GoRoute(path: AppRoutes.adminUsers,   builder: (_, _) => const AdminUsersScreen()),
        ],
      ),
    ],
  );
});

class _AuthNotifier extends ChangeNotifier {
  _AuthNotifier(this._ref) {
    _ref.listen(authStateProvider, (_, _) => notifyListeners());
  }
  final Ref _ref;
}

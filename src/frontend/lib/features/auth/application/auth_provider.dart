import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_repository.dart';
import '../../../core/storage/app_storage.dart';
import '../../../core/network/dio_client.dart';

// ── DEV AUTH ───────────────────────────────────────────────────────────────
// kBypassAuth: when true, the splash skips straight to the dashboard without
//   ever showing the login screen. Keep false so the login UI is visible.
// kDevAuth:    when true, login works fully offline — any input (or the
//   "Skip for now" button) signs you in without hitting the backend.
// Flip both to false to restore the real backend-backed auth gate.
const bool kBypassAuth = false;
const bool kDevAuth    = true;

// ── Providers ────────────────────────────────────────────────────────────
final dioProvider = Provider((_) => createDio());

final authRepositoryProvider = Provider(
  (ref) => AuthRepository(ref.watch(dioProvider)),
);

// ── Auth State ────────────────────────────────────────────────────────────
class AuthState {
  const AuthState({
    this.isLoggedIn = false,
    this.isLoading  = false,
    this.role,
    this.tenantId,
    this.error,
  });

  final bool    isLoggedIn;
  final bool    isLoading;
  final String? role;
  final String? tenantId;
  final String? error;

  AuthState copyWith({
    bool?   isLoggedIn,
    bool?   isLoading,
    String? role,
    String? tenantId,
    String? error,
  }) => AuthState(
    isLoggedIn: isLoggedIn ?? this.isLoggedIn,
    isLoading:  isLoading  ?? this.isLoading,
    role:       role       ?? this.role,
    tenantId:   tenantId   ?? this.tenantId,
    error:      error,
  );
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._repo) : super(const AuthState());

  final AuthRepository _repo;

  Future<void> checkSession() async {
    if (kBypassAuth) {
      state = const AuthState(
        isLoggedIn: true,
        role: 'owner',
        tenantId: 'dev-tenant',
      );
      return;
    }
    final hasToken = await AppStorage.hasValidTokens();
    if (!hasToken) {
      state = const AuthState(isLoggedIn: false);
      return;
    }
    final role     = await AppStorage.getUserRole();
    final tenantId = await AppStorage.getTenantId();
    state = AuthState(isLoggedIn: true, role: role, tenantId: tenantId);
  }

  /// Offline dev sign-in. Enter 9999999999 as identifier → master_admin role.
  void devSignIn({String identifier = ''}) {
    final isAdmin = identifier.trim() == '9999999999';
    state = AuthState(
      isLoggedIn: true,
      role: isAdmin ? 'master_admin' : 'astrologer',
      tenantId: isAdmin ? null : 'dev-tenant',
    );
  }

  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    if (kDevAuth) {
      devSignIn(identifier: identifier);
      return true;
    }
    state = state.copyWith(isLoading: true, error: null);
    try {
      final resp = await _repo.login(identifier: identifier, password: password);
      state = AuthState(
        isLoggedIn: true,
        role:       resp.userRole,
        tenantId:   resp.tenantId,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Connection failed. Check your network.');
      return false;
    }
  }

  void devSignUp({required String role}) {
    state = AuthState(
      isLoggedIn: true,
      role: role,
      tenantId: role == 'master_admin' ? null : 'dev-tenant',
    );
  }

  Future<void> logout() async {
    if (kDevAuth) {
      await AppStorage.clearTokens();
    } else {
      await _repo.logout();
    }
    state = const AuthState();
  }
}

final authStateProvider =
    StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref.watch(authRepositoryProvider)),
);

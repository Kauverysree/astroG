import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../auth/application/auth_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/storage/app_storage.dart';
import '../../../../core/theme/app_theme.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _enter;
  late final AnimationController _spin; // continuous 3D tilt

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))
      ..forward();
    _spin = AnimationController(vsync: this, duration: const Duration(milliseconds: 3000))
      ..repeat(reverse: true);
    // Minimum 2.5 s on screen; then check session
    Future.delayed(const Duration(milliseconds: 2500), _navigate);
  }

  @override
  void dispose() {
    _enter.dispose();
    _spin.dispose();
    super.dispose();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    await ref.read(authStateProvider.notifier).checkSession();
    if (!mounted) return;

    if (ref.read(authStateProvider).isLoggedIn) {
      context.go(AppRoutes.dashboard);
      return;
    }
    final onboardingSeen = await AppStorage.isOnboardingSeen();
    if (!mounted) return;
    context.go(onboardingSeen ? AppRoutes.login : AppRoutes.onboarding);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final scheme = context.scheme;

    return Scaffold(
      body: Stack(
        children: [
          // Subtle ambient glow behind the emblem (depth, not full-bleed orange)
          Positioned(
            top: -80,
            right: -60,
            child: _Glow(color: AppColors.saffron.withValues(alpha: 0.18), size: 280),
          ),
          Positioned(
            bottom: -90,
            left: -70,
            child: _Glow(color: AppColors.gold.withValues(alpha: 0.14), size: 300),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── 3D animated emblem ──────────────────────────────────
                AnimatedBuilder(
                  animation: Listenable.merge([_enter, _spin]),
                  builder: (context, _) {
                    final entrance = Curves.easeOutBack.transform(_enter.value);
                    final tilt = (math.sin(_spin.value * math.pi * 2)) * 0.22;
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0012)
                        ..scaleByDouble(0.55 + 0.45 * entrance, 0.55 + 0.45 * entrance, 0.55 + 0.45 * entrance, 1.0)
                        ..rotateY(tilt)
                        ..rotateX(tilt * 0.2),
                      child: Opacity(opacity: (0.2 + 0.8 * _enter.value).clamp(0, 1), child: const _Emblem()),
                    );
                  },
                ),
                const SizedBox(height: 32),
                ShaderMask(
                  shaderCallback: (b) => AppColors.brandGradient.createShader(b),
                  child: Text(
                    'ASTRO-G',
                    style: GoogleFonts.notoSerif(
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 6,
                    ),
                  ),
                ).animate().fadeIn(delay: 350.ms, duration: 600.ms).slideY(begin: 0.3, end: 0),
                const SizedBox(height: 10),
                Text(
                  'Astrologer CRM Platform',
                  style: GoogleFonts.notoSans(fontSize: 13, color: t.muted, letterSpacing: 2),
                ).animate().fadeIn(delay: 600.ms, duration: 500.ms),
                const SizedBox(height: 44),
                SizedBox(
                  width: 26, height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    valueColor: const AlwaysStoppedAnimation(AppColors.saffron),
                    backgroundColor: scheme.onSurface.withValues(alpha: 0.08),
                  ),
                ).animate().fadeIn(delay: 800.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Layered "3D" brand emblem — soft depth shadows + glossy highlight + Om mark.
class _Emblem extends StatelessWidget {
  const _Emblem();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 148,
      height: 148,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF6A23C), AppColors.saffron, Color(0xFFB85F0E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(34),
        boxShadow: [
          BoxShadow(
            color: AppColors.saffron.withValues(alpha: 0.45),
            blurRadius: 32,
            spreadRadius: 2,
            offset: const Offset(0, 14),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Glossy top highlight for the 3D feel
          Positioned(
            top: 6, left: 10, right: 10,
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: LinearGradient(
                  colors: [Colors.white.withValues(alpha: 0.45), Colors.white.withValues(alpha: 0.0)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          const Center(
            child: Text('ॐ', style: TextStyle(fontSize: 60, color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    );
  }
}

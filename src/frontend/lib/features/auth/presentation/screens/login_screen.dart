import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../auth/application/auth_provider.dart';
import '../../../../core/theme/app_theme.dart';
import 'signup_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _identCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure = true;
  bool _isTamil = false;

  @override
  void dispose() {
    _identCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    // Login sets state; router redirect handles navigation (admin vs regular).
    await ref.read(authStateProvider.notifier).login(
      identifier: _identCtrl.text.trim(),
      password: _passCtrl.text,
    );
  }

  void _skip() {
    // Pass identifier so admin phone (9999999999) gets master_admin role.
    ref.read(authStateProvider.notifier).devSignIn(identifier: _identCtrl.text.trim());
    // Router redirect handles navigation.
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider);
    final t = context.tokens;
    final scheme = context.scheme;
    final size = MediaQuery.sizeOf(context);
    final isTablet = size.width >= 600;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? size.width * 0.2 : 24,
              vertical: 24,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Brand hero ──────────────────────────────────────────
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      gradient: t.heroGradient,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.saffron.withValues(alpha: 0.35),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text('ॐ', style: TextStyle(fontSize: 44, color: Colors.white)),
                    ),
                  ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),

                  const SizedBox(height: 20),
                  ShaderMask(
                    shaderCallback: (b) => AppColors.brandGradient.createShader(b),
                    child: Text(
                      'ASTRO-G',
                      style: GoogleFonts.notoSerif(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 4,
                      ),
                    ),
                  ).animate().fade(duration: 600.ms),
                  const SizedBox(height: 6),
                  Text(
                    _isTamil ? 'ஜோதிட CRM தளம்' : 'Astrologer CRM Platform',
                    style: GoogleFonts.notoSans(
                      fontSize: 13,
                      color: t.muted,
                      letterSpacing: 1.2,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // ── Card ────────────────────────────────────────────────
                  Container(
                    decoration: BoxDecoration(
                      color: t.card,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: t.cardBorder),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _isTamil ? 'உள்நுழைக' : 'Sign In',
                              style: GoogleFonts.notoSerif(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: scheme.onSurface,
                              ),
                            ),
                            _LanguageToggle(
                              isTamil: _isTamil,
                              onToggle: () => setState(() => _isTamil = !_isTamil),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _identCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: _isTamil ? 'மொபைல் / மின்னஞ்சல்' : 'Mobile / Email',
                            prefixIcon: const Icon(Icons.person_outline, color: AppColors.saffron),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? (_isTamil ? 'தேவை' : 'Required')
                              : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _passCtrl,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: _isTamil ? 'கடவுச்சொல்' : 'Password',
                            prefixIcon: const Icon(Icons.lock_outline, color: AppColors.saffron),
                            suffixIcon: IconButton(
                              icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility,
                                  color: t.muted),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                          validator: (v) => (v == null || v.isEmpty)
                              ? (_isTamil ? 'தேவை' : 'Required')
                              : null,
                        ),
                        if (auth.error != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.danger.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.danger.withValues(alpha: 0.35)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline, color: AppColors.danger, size: 16),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(auth.error!,
                                      style: const TextStyle(color: AppColors.danger, fontSize: 13)),
                                ),
                              ],
                            ),
                          ).animate().shake(),
                        ],
                        const SizedBox(height: 22),
                        SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            onPressed: auth.isLoading ? null : _submit,
                            child: auth.isLoading
                                ? const SizedBox(
                                    width: 22, height: 22,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                  )
                                : Text(_isTamil ? 'உள்நுழைக' : 'Sign In'),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 50,
                          child: OutlinedButton.icon(
                            onPressed: _skip,
                            icon: const Icon(Icons.fast_forward_rounded, size: 20),
                            label: Text(_isTamil ? 'இப்போதைக்கு தவிர்' : 'Skip for now'),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fade(delay: 150.ms, duration: 500.ms).slideY(begin: 0.08),

                  const SizedBox(height: 16),
                  Text(
                    _isTamil
                        ? 'கடவுச்சொல் மறந்துவிட்டீர்களா? நிர்வாகியை தொடர்பு கொள்ளுங்கள்.'
                        : 'Forgot password? Contact your administrator.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.notoSans(fontSize: 12, color: t.muted),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _isTamil ? 'புதிய கணக்கா?' : 'New to ASTRO-G?',
                        style: GoogleFonts.notoSans(fontSize: 13, color: t.muted),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const SignUpScreen()),
                        ),
                        child: Text(
                          _isTamil ? 'கணக்கு உருவாக்கு' : 'Create Account',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle({required this.isTamil, required this.onToggle});
  final bool isTamil;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
            Text('Translate',
                style: TextStyle(
                  color: AppColors.saffron,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                )),
          ],
        ),
      ),
    );
  }
}

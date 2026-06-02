import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../auth/application/auth_provider.dart';
import '../../../../core/theme/app_theme.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey      = GlobalKey<FormState>();
  final _nameCtrl     = TextEditingController();
  final _identCtrl    = TextEditingController();
  final _passCtrl     = TextEditingController();
  final _confirmCtrl  = TextEditingController();
  bool _obscure        = true;
  bool _obscureConfirm = true;
  bool _isTamil        = false;

  // 'astrologer' | 'master_admin'
  String _role = 'astrologer';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _identCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(authStateProvider.notifier).devSignUp(role: _role);
    // Router redirect handles navigation to the right shell
  }

  @override
  Widget build(BuildContext context) {
    final t      = context.tokens;
    final scheme = context.scheme;
    final size   = MediaQuery.sizeOf(context);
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
                    width: 84, height: 84,
                    decoration: BoxDecoration(
                      gradient: t.heroGradient,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [BoxShadow(
                          color: AppColors.saffron.withValues(alpha: 0.35),
                          blurRadius: 24, offset: const Offset(0, 8))],
                    ),
                    child: const Center(
                      child: Text('ॐ', style: TextStyle(fontSize: 44, color: Colors.white)),
                    ),
                  ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),

                  const SizedBox(height: 20),
                  ShaderMask(
                    shaderCallback: (b) => AppColors.brandGradient.createShader(b),
                    child: Text('ASTRO-G',
                        style: GoogleFonts.notoSerif(
                            fontSize: 34, fontWeight: FontWeight.bold,
                            color: Colors.white, letterSpacing: 4)),
                  ).animate().fade(duration: 600.ms),
                  const SizedBox(height: 6),
                  Text(
                    _isTamil ? 'புதிய கணக்கு' : 'Create Account',
                    style: GoogleFonts.notoSans(fontSize: 13, color: t.muted, letterSpacing: 1.2),
                  ),

                  const SizedBox(height: 32),

                  // ── Card ────────────────────────────────────────────────
                  Container(
                    decoration: BoxDecoration(
                      color: t.card,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: t.cardBorder),
                      boxShadow: [BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 20, offset: const Offset(0, 8))],
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _isTamil ? 'பதிவு செய்' : 'Sign Up',
                              style: GoogleFonts.notoSerif(
                                  fontSize: 22, fontWeight: FontWeight.bold,
                                  color: scheme.onSurface),
                            ),
                            GestureDetector(
                              onTap: () => setState(() => _isTamil = !_isTamil),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.saffron.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                      color: AppColors.saffron.withValues(alpha: 0.4)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.translate_rounded, size: 13, color: AppColors.saffron),
                                    const SizedBox(width: 5),
                                    const Text('Translate',
                                        style: TextStyle(
                                          color: AppColors.saffron,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        )),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 22),

                        // ── Account-type selector ──────────────────────────
                        Text(
                          _isTamil ? 'கணக்கு வகை தேர்ந்தெடுக்கவும்' : 'Choose account type',
                          style: GoogleFonts.notoSans(
                              fontSize: 13, fontWeight: FontWeight.w600,
                              color: scheme.onSurface),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _RoleCard(
                                icon: Icons.person_outline_rounded,
                                title: _isTamil ? 'ஜோதிடர்' : 'Astrologer',
                                subtitle: _isTamil
                                    ? 'பதிவுகள் & வாடிக்கையாளர்கள்'
                                    : 'Manage bookings & clients',
                                selected: _role == 'astrologer',
                                onTap: () => setState(() => _role = 'astrologer'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _RoleCard(
                                icon: Icons.admin_panel_settings_outlined,
                                title: _isTamil ? 'நிர்வாகி' : 'Admin',
                                subtitle: _isTamil
                                    ? 'முழு தளம் அணுகல்'
                                    : 'Full platform access',
                                selected: _role == 'master_admin',
                                onTap: () => setState(() => _role = 'master_admin'),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // ── Fields ─────────────────────────────────────────
                        TextFormField(
                          controller: _nameCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            labelText: _isTamil ? 'முழு பெயர்' : 'Full name',
                            prefixIcon: const Icon(Icons.badge_outlined,
                                color: AppColors.saffron),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? (_isTamil ? 'தேவை' : 'Required')
                              : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _identCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: _isTamil ? 'மொபைல் / மின்னஞ்சல்' : 'Mobile / Email',
                            prefixIcon: const Icon(Icons.person_outline,
                                color: AppColors.saffron),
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
                            prefixIcon: const Icon(Icons.lock_outline,
                                color: AppColors.saffron),
                            suffixIcon: IconButton(
                              icon: Icon(
                                  _obscure ? Icons.visibility_off : Icons.visibility,
                                  color: t.muted),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                          validator: (v) => (v == null || v.length < 6)
                              ? (_isTamil ? 'குறைந்தது 6 எழுத்துகள்' : 'Min 6 characters')
                              : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _confirmCtrl,
                          obscureText: _obscureConfirm,
                          decoration: InputDecoration(
                            labelText: _isTamil
                                ? 'கடவுச்சொல் உறுதிப்படுத்து'
                                : 'Confirm password',
                            prefixIcon: const Icon(Icons.lock_outline,
                                color: AppColors.saffron),
                            suffixIcon: IconButton(
                              icon: Icon(
                                  _obscureConfirm
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: t.muted),
                              onPressed: () =>
                                  setState(() => _obscureConfirm = !_obscureConfirm),
                            ),
                          ),
                          validator: (v) => v != _passCtrl.text
                              ? (_isTamil
                                  ? 'கடவுச்சொற்கள் பொருந்தவில்லை'
                                  : 'Passwords do not match')
                              : null,
                        ),

                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _submit,
                            child: Text(_isTamil ? 'கணக்கு உருவாக்கு' : 'Create Account'),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fade(delay: 150.ms, duration: 500.ms).slideY(begin: 0.08),

                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _isTamil ? 'ஏற்கனவே கணக்கு உள்ளதா?' : 'Already have an account?',
                        style: GoogleFonts.notoSans(fontSize: 13, color: t.muted),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          _isTamil ? 'உள்நுழைக' : 'Sign In',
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

// ── Role selection card ───────────────────────────────────────────────────────
class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String title, subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.saffron.withValues(alpha: 0.10) : t.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.saffron : t.cardBorder,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.saffron.withValues(alpha: 0.15)
                    : t.cardBorder.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon,
                  color: selected ? AppColors.saffron : t.muted, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: selected ? AppColors.saffron : context.scheme.onSurface,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: t.muted, height: 1.3),
            ),
          ],
        ),
      ),
    );
  }
}

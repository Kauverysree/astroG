import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';

/// Generic placeholder for screens under construction
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.description,
  });

  final String   title;
  final IconData icon;
  final String   description;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final t = context.tokens;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.saffron.withValues(alpha: 0.1),
                  border: Border.all(
                    color: AppColors.saffron.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
                child: Icon(icon, size: 48, color: AppColors.saffron),
              )
              .animate().scale(duration: 400.ms, curve: Curves.easeOutBack),

              const SizedBox(height: 24),

              Text(
                title,
                style: GoogleFonts.notoSerif(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: scheme.onSurface,
                ),
              ).animate(delay: 100.ms).fade().slideY(begin: 0.2),

              const SizedBox(height: 12),

              Text(
                description,
                textAlign: TextAlign.center,
                style: GoogleFonts.notoSans(
                  fontSize: 14,
                  color: t.muted,
                  height: 1.6,
                ),
              ).animate(delay: 200.ms).fade().slideY(begin: 0.2),

              const SizedBox(height: 32),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.saffron.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.saffron.withValues(alpha: 0.3)),
                ),
                child: Text(
                  'Coming in next build',
                  style: GoogleFonts.notoSans(
                    fontSize: 12,
                    color: AppColors.saffron,
                  ),
                ),
              ).animate(delay: 300.ms).fade(),
            ],
          ),
        ),
      ),
    );
  }
}

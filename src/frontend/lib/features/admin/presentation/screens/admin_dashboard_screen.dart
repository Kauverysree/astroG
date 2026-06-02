import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/router/app_router.dart';
import '../../../../../core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0820),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 96),
        children: [
          // Hero stats row
          Text('Platform Overview',
              style: GoogleFonts.notoSerif(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white))
              .animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 4),
          Text('Master Admin Console  ·  ASTRO-G SaaS',
              style: TextStyle(fontSize: 12, color: Colors.white38, letterSpacing: 0.5)),
          const SizedBox(height: 20),

          Wrap(
            spacing: 12, runSpacing: 12,
            children: const [
              _Stat(label: 'Total Tenants', value: '—', icon: Icons.store_rounded, color: AppColors.saffron),
              _Stat(label: 'Active', value: '—', icon: Icons.check_circle_rounded, color: Color(0xFF1D9E75)),
              _Stat(label: 'Trial', value: '—', icon: Icons.hourglass_top_rounded, color: AppColors.gold),
              _Stat(label: 'MRR (₹)', value: '—', icon: Icons.currency_rupee_rounded, color: Color(0xFF7C5CFF)),
            ],
          ),

          const SizedBox(height: 28),
          _SectionLabel('Quick Actions'),
          const SizedBox(height: 12),
          _ActionCard(
            icon: Icons.person_add_rounded,
            title: 'Add New Astrologer',
            subtitle: 'Onboard a new tenant with plan assignment',
            color: AppColors.saffron,
            onTap: () => context.go(AppRoutes.adminUsers),
          ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.1),
          const SizedBox(height: 10),
          _ActionCard(
            icon: Icons.store_outlined,
            title: 'Manage Tenants',
            subtitle: 'View, activate, or suspend astrologer accounts',
            color: const Color(0xFF1D9E75),
            onTap: () => context.go(AppRoutes.adminTenants),
          ).animate(delay: 160.ms).fadeIn().slideY(begin: 0.1),
          const SizedBox(height: 10),
          _ActionCard(
            icon: Icons.campaign_rounded,
            title: 'Announcements',
            subtitle: 'Send platform-wide or targeted messages',
            color: const Color(0xFF7C5CFF),
            onTap: () {},
          ).animate(delay: 220.ms).fadeIn().slideY(begin: 0.1),
          const SizedBox(height: 10),
          _ActionCard(
            icon: Icons.verified_rounded,
            title: 'Subscription Approvals',
            subtitle: 'Review pending manual payment requests',
            color: AppColors.gold,
            onTap: () {},
          ).animate(delay: 280.ms).fadeIn().slideY(begin: 0.1),

          const SizedBox(height: 28),
          _SectionLabel('Expiring Soon'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF1A0F2E),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF2D1B69)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, color: Colors.white38, size: 28),
                const SizedBox(width: 14),
                Text('Connect the backend to see live data.\nAPI: localhost:8000',
                    style: TextStyle(color: Colors.white38, fontSize: 13, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.icon, required this.color});
  final String label, value;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final w = (MediaQuery.sizeOf(context).width - 44) / 2;
    return Container(
      width: w,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF1A0F2E), color.withValues(alpha: 0.12)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(value, style: GoogleFonts.notoSerif(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 11, color: Colors.white38)),
        ],
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.15);
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.icon, required this.title, required this.subtitle, required this.color, required this.onTap});
  final IconData icon;
  final String title, subtitle;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A0F2E),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF2D1B69)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                    const SizedBox(height: 3),
                    Text(subtitle, style: TextStyle(color: Colors.white38, fontSize: 12)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: Colors.white24),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(),
      style: const TextStyle(fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.w700, color: AppColors.gold));
}

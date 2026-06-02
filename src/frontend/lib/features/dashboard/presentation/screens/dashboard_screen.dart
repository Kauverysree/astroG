import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../bookings/application/bookings_provider.dart';
import '../../../bookings/data/booking_model.dart';
import '../../../bookings/presentation/screens/new_booking_screen.dart';
import '../../../../core/i18n/app_lang.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';

// ── Dashboard quick-access service tiles ─────────────────────────────────────
class _DashSvc {
  const _DashSvc(this.label, this.labelTa, this.icon, this.color);
  final String label, labelTa;
  final IconData icon;
  final Color color;
}

const _kDashServices = <_DashSvc>[
  _DashSvc('Jadhagam',   'ஜாதகம்',      Icons.auto_awesome_rounded,       AppColors.saffron),
  _DashSvc('Numerology', 'எண் கணிதம்',  Icons.looks_one_rounded,          Color(0xFF7C5CFF)),
  _DashSvc('Vastu',      'வாஸ்து',       Icons.home_work_rounded,          Color(0xFF2E9E6B)),
  _DashSvc('Marriage',   'திருமணம்',     Icons.favorite_rounded,           Color(0xFFE0457B)),
  _DashSvc('Prasnam',    'பிரசன்னம்',    Icons.help_center_rounded,        Color(0xFF2D8FE0)),
  _DashSvc('Muhurtham',  'முகூர்த்தம்',  Icons.event_rounded,              AppColors.gold),
  _DashSvc('Palm Read',  'கைரேகை',       Icons.back_hand_rounded,          Color(0xFFFF7B54)),
  _DashSvc('More',       'மேலும்',        Icons.apps_rounded,               Color(0xFF6B7280)),
];

String money(num v) => '₹${v.toStringAsFixed(0)}';

void openNewBooking(BuildContext context, {String? service}) {
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute(builder: (_) => NewBookingScreen(preselectedService: service)),
  );
}

// ── Screen ────────────────────────────────────────────────────────────────────
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n.of(ref.watch(langProvider));
    final today    = ref.watch(todaysBookingsProvider);
    final upcoming = ref.watch(upcomingBookingsProvider);
    final revenue  = ref.watch(todayRevenueProvider);
    final dues     = ref.watch(pendingDuesProvider);
    final clients  = ref.watch(customersProvider).length;
    final lang     = ref.watch(langProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Promo card ─────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: _PromoCard(l: l, onTap: () => openNewBooking(context)),
            ),
          ),

          // ── KPI row ────────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12,
                childAspectRatio: 1.55,
              ),
              delegate: SliverChildListDelegate([
                _Kpi(title: l.todaysBookings, value: '${today.length}',
                    icon: Icons.event_available_rounded, color: AppColors.saffron)
                    .animate(delay: 60.ms).fadeIn().slideY(begin: 0.15),
                _Kpi(title: l.todayRevenue, value: money(revenue),
                    icon: Icons.currency_rupee_rounded, color: context.tokens.positive)
                    .animate(delay: 120.ms).fadeIn().slideY(begin: 0.15),
                _Kpi(title: l.pendingDues, value: money(dues),
                    icon: Icons.pending_actions_rounded, color: context.tokens.warning)
                    .animate(delay: 180.ms).fadeIn().slideY(begin: 0.15),
                _Kpi(title: l.totalClients, value: '$clients',
                    icon: Icons.groups_rounded, color: AppColors.gold)
                    .animate(delay: 240.ms).fadeIn().slideY(begin: 0.15),
              ]),
            ),
          ),

          // ── Services header ────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l.services,
                      style: GoogleFonts.notoSerif(
                          fontSize: 17, fontWeight: FontWeight.bold,
                          color: context.scheme.onSurface)),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.services),
                    child: Text(l.seeAll),
                  ),
                ],
              ),
            ),
          ),

          // ── Services — horizontal scroll row with circular icons ───────
          SliverToBoxAdapter(
            child: SizedBox(
              height: 92,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                itemCount: _kDashServices.length,
                itemBuilder: (ctx, i) {
                  // Capture svc directly — no index closure issue
                  final svc = _kDashServices[i];
                  return Padding(
                    padding: EdgeInsets.only(
                        right: i < _kDashServices.length - 1 ? 10 : 0),
                    child: _ServiceTile(
                      s: svc,
                      lang: lang,
                      delay: 40 + i * 28,
                      onTap: () {
                        if (svc.label == 'More') {
                          context.go(AppRoutes.services);
                        } else {
                          openNewBooking(context, service: svc.label);
                        }
                      },
                    ),
                  );
                },
              ),
            ),
          ),

          // ── Upcoming header ────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l.upcoming,
                      style: GoogleFonts.notoSerif(
                          fontSize: 17, fontWeight: FontWeight.bold,
                          color: context.scheme.onSurface)),
                  if (upcoming.isNotEmpty)
                    TextButton(
                        onPressed: () => context.go(AppRoutes.bookings),
                        child: Text(l.seeAll)),
                ],
              ),
            ),
          ),
          if (upcoming.isEmpty)
            SliverToBoxAdapter(child: _EmptyUpcoming(l: l))
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ApptCard(b: upcoming[i])
                        .animate(delay: (50 * i).ms).fadeIn().slideX(begin: 0.06),
                  ),
                  childCount: upcoming.length > 4 ? 4 : upcoming.length,
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

// ── Promo card ────────────────────────────────────────────────────────────────
class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.l, required this.onTap});
  final L10n l;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 96,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF231B3E), Color(0xFF3E2A52), Color(0xFF8A3F10)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF8A3F10).withValues(alpha: 0.28),
              blurRadius: 18, offset: const Offset(0, 8)),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(
              child: CustomPaint(painter: _StarfieldPainter(seed: 11, stars: 18))),
          Positioned(
            right: -12, bottom: -8,
            child: Icon(Icons.auto_awesome, size: 80,
                color: Colors.white.withValues(alpha: 0.06)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          '✦ ${l.pick('Daily Consultations', 'இன்றைய ஆலோசனைகள்')}',
                          style: GoogleFonts.notoSans(
                              fontSize: 11, color: const Color(0xFFE9D9B5),
                              letterSpacing: 0.4)),
                      const SizedBox(height: 4),
                      Text(
                          l.pick('Book, track & grow your practice',
                              'பதிவு செய்து உங்கள் தொழிலை வளர்க்கவும்'),
                          style: GoogleFonts.notoSerif(
                              fontSize: 14.5, fontWeight: FontWeight.bold,
                              color: Colors.white, height: 1.2)),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: onTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: AppColors.brandGradient,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                            color: AppColors.saffron.withValues(alpha: 0.4),
                            blurRadius: 12, offset: const Offset(0, 4))
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.add_rounded, color: Colors.white, size: 16),
                        const SizedBox(width: 5),
                        Text(l.newBooking,
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.w800,
                                fontSize: 12.5)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Service tile — circular icon for horizontal scroll ────────────────────────
class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.s, required this.lang, required this.delay, required this.onTap,
  });
  final _DashSvc s;
  final String lang;
  final int delay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label  = lang == 'ta' ? s.labelTa : s.label;
    final isMore = s.label == 'More';
    final lighter = Color.lerp(s.color, Colors.white, 0.40)!;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 68,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 54, height: 54,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: isMore
                      ? [const Color(0xFF8B94A6), const Color(0xFF5B6475)]
                      : [lighter, s.color],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                      color: s.color.withValues(alpha: 0.30),
                      blurRadius: 9, offset: const Offset(0, 4)),
                ],
              ),
              child: Icon(s.icon, color: Colors.white, size: isMore ? 22 : 24),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                height: 1.2,
                color: context.scheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ).animate(delay: Duration(milliseconds: delay)).fadeIn().slideX(begin: 0.12);
  }
}

// ── KPI card ──────────────────────────────────────────────────────────────────
class _Kpi extends StatelessWidget {
  const _Kpi({required this.title, required this.value, required this.icon, required this.color});
  final String title, value;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: t.card, borderRadius: BorderRadius.circular(18),
          border: Border.all(color: t.cardBorder)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: GoogleFonts.notoSerif(
                        fontSize: 18, fontWeight: FontWeight.bold,
                        color: context.scheme.onSurface),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(title,
                    style: TextStyle(fontSize: 11, color: t.muted),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Appointment card ──────────────────────────────────────────────────────────
class _ApptCard extends StatelessWidget {
  const _ApptCard({required this.b});
  final Booking b;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = switch (b.status) {
      BookingStatus.confirmed => t.positive,
      BookingStatus.pending   => t.warning,
      BookingStatus.completed => const Color(0xFF2D8FE0),
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: t.card, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: t.cardBorder)),
      child: Row(
        children: [
          Container(
            width: 56, padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
                color: AppColors.saffron.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12)),
            child: Center(
              child: Text(TimeOfDay.fromDateTime(b.dateTime).format(context),
                  style: const TextStyle(
                      color: AppColors.saffron, fontWeight: FontWeight.bold,
                      fontSize: 12),
                  textAlign: TextAlign.center),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(b.name,
                    style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14,
                        color: context.scheme.onSurface)),
                const SizedBox(height: 2),
                Text(b.service, style: TextStyle(fontSize: 12, color: t.muted)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
                color: c.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20)),
            child: Text(b.status.label,
                style: TextStyle(fontSize: 11, color: c, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _EmptyUpcoming extends StatelessWidget {
  const _EmptyUpcoming({required this.l});
  final L10n l;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.saffron.withValues(alpha: 0.2)),
      ),
      child: Column(children: [
        Icon(Icons.event_note_rounded, size: 42, color: t.muted),
        const SizedBox(height: 10),
        Text(l.noBookings,
            style: TextStyle(color: context.scheme.onSurface, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(l.noBookingsHint, style: TextStyle(color: t.muted, fontSize: 12)),
      ]),
    ).animate().fadeIn(duration: 300.ms);
  }
}

class _StarfieldPainter extends CustomPainter {
  const _StarfieldPainter({required this.seed, required this.stars});
  final int seed, stars;
  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed);
    for (var i = 0; i < stars; i++) {
      canvas.drawCircle(
        Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height),
        rnd.nextDouble() * 1.0 + 0.3,
        Paint()..color = Colors.white.withValues(alpha: rnd.nextDouble() * 0.45 + 0.1),
      );
    }
  }
  @override
  bool shouldRepaint(_) => false;
}

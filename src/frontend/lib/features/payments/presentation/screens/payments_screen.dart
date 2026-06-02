import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/i18n/app_lang.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../dashboard/presentation/screens/dashboard_screen.dart' show money;
import '../../../bookings/application/bookings_provider.dart';

class PaymentsScreen extends ConsumerWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = L10n.of(ref.watch(langProvider));
    final all = [...ref.watch(bookingsProvider)]..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    final collected = ref.watch(monthRevenueProvider);
    final pending = ref.watch(pendingDuesProvider);

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(gradient: t.heroGradient, borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.pick('Collected this month', 'இந்த மாதம் வசூல்'), style: GoogleFonts.notoSans(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 4),
                Text(money(collected), style: GoogleFonts.notoSerif(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _Mini(label: l.pendingDues, value: money(pending)),
                    Container(width: 1, height: 32, color: Colors.white24, margin: const EdgeInsets.symmetric(horizontal: 16)),
                    _Mini(label: l.pick('Transactions', 'பரிவர்த்தனைகள்'), value: '${all.length}'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(l.pick('Recent Transactions', 'சமீபத்திய பரிவர்த்தனைகள்'), style: GoogleFonts.notoSerif(fontSize: 17, fontWeight: FontWeight.bold, color: context.scheme.onSurface)),
          const SizedBox(height: 12),
          if (all.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.receipt_long_outlined, size: 52, color: t.muted),
                    const SizedBox(height: 10),
                    Text(l.pick('No transactions yet', 'பரிவர்த்தனைகள் இல்லை'), style: TextStyle(color: t.muted)),
                  ],
                ),
              ),
            )
          else
            for (var i = 0; i < all.length; i++) ...[
              Builder(builder: (context) {
                final b = all[i];
                final c = b.paid ? t.positive : t.warning;
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.cardBorder)),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: c.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
                        child: Icon(b.paid ? Icons.check_rounded : Icons.hourglass_bottom_rounded, color: c, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(b.name, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: context.scheme.onSurface)),
                            const SizedBox(height: 2),
                            Text('${b.service} · ${b.dateTime.day}/${b.dateTime.month}', style: TextStyle(fontSize: 12, color: t.muted)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(money(b.fee), style: TextStyle(fontWeight: FontWeight.bold, color: context.scheme.onSurface)),
                          const SizedBox(height: 2),
                          Text(b.paid ? l.pick('Paid', 'செலுத்தியது') : l.pick('Pending', 'நிலுவை'), style: TextStyle(fontSize: 11, color: c, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                );
              }),
              if (i != all.length - 1) const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _Mini extends StatelessWidget {
  const _Mini({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

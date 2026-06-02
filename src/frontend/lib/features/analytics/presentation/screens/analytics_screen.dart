import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/i18n/app_lang.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../dashboard/presentation/screens/dashboard_screen.dart' show money;
import '../../../bookings/application/bookings_provider.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = L10n.of(ref.watch(langProvider));
    final all = ref.watch(bookingsProvider);
    final monthRev = ref.watch(monthRevenueProvider);
    final clients = ref.watch(customersProvider).length;
    final services = ref.watch(serviceCountsProvider);
    final avgFee = all.isEmpty ? 0.0 : all.fold(0.0, (s, b) => s + b.fee) / all.length;

    // Revenue per day, last 7 days (live).
    final now = DateTime.now();
    final days = List.generate(7, (i) => DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - i)));
    final perDay = days.map((d) {
      return all.where((b) => b.dateTime.year == d.year && b.dateTime.month == d.month && b.dateTime.day == d.day)
          .fold(0.0, (s, b) => s + b.fee);
    }).toList();
    final maxDay = perDay.fold(0.0, (m, v) => v > m ? v : m);
    final maxSvc = services.isEmpty ? 1 : services.first.value;

    if (all.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.insights_outlined, size: 56, color: t.muted),
              const SizedBox(height: 12),
              Text(l.pick('No insights yet', 'தரவு இல்லை'), style: GoogleFonts.notoSerif(fontSize: 18, color: context.scheme.onSurface)),
              const SizedBox(height: 4),
              Text(l.pick('Create bookings to see trends', 'பதிவுகளை உருவாக்குங்கள்'), style: TextStyle(color: t.muted)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          Row(children: [
            Expanded(child: _Stat(label: l.pick('This month', 'இந்த மாதம்'), value: money(monthRev))),
            const SizedBox(width: 12),
            Expanded(child: _Stat(label: l.pick('Consultations', 'ஆலோசனைகள்'), value: '${all.length}')),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _Stat(label: l.pick('Clients', 'வாடிக்கையாளர்கள்'), value: '$clients')),
            const SizedBox(width: 12),
            Expanded(child: _Stat(label: l.pick('Avg. fee', 'சராசரி கட்டணம்'), value: money(avgFee))),
          ]),
          const SizedBox(height: 24),
          Text(l.pick('Revenue · last 7 days', 'வருவாய் · 7 நாட்கள்'), style: GoogleFonts.notoSerif(fontSize: 17, fontWeight: FontWeight.bold, color: context.scheme.onSurface)),
          const SizedBox(height: 12),
          Container(
            height: 170,
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
            decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.cardBorder)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < 7; i++)
                  _Bar(label: _dow(days[i].weekday), frac: maxDay == 0 ? 0 : perDay[i] / maxDay),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(l.pick('Top Services', 'முதன்மை சேவைகள்'), style: GoogleFonts.notoSerif(fontSize: 17, fontWeight: FontWeight.bold, color: context.scheme.onSurface)),
          const SizedBox(height: 12),
          for (final s in services) ...[
            _SvcBar(name: s.key, frac: s.value / maxSvc, count: s.value),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  static String _dow(int wd) => const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][wd - 1];
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.cardBorder)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: t.muted)),
          const SizedBox(height: 6),
          Text(value, style: GoogleFonts.notoSerif(fontSize: 20, fontWeight: FontWeight.bold, color: context.scheme.onSurface)),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.label, required this.frac});
  final String label;
  final double frac;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 22,
          height: (110 * frac).clamp(4, 110),
          decoration: BoxDecoration(gradient: AppColors.brandGradient, borderRadius: BorderRadius.circular(6)),
        ),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(fontSize: 10, color: t.muted)),
      ],
    );
  }
}

class _SvcBar extends StatelessWidget {
  const _SvcBar({required this.name, required this.frac, required this.count});
  final String name;
  final double frac;
  final int count;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(name, style: TextStyle(fontSize: 13, color: context.scheme.onSurface, fontWeight: FontWeight.w600)),
            Text('$count', style: TextStyle(fontSize: 12, color: t.muted)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(value: frac.clamp(0, 1), minHeight: 8, backgroundColor: t.cardBorder, valueColor: const AlwaysStoppedAnimation(AppColors.saffron)),
        ),
      ],
    );
  }
}

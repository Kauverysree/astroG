import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/i18n/app_lang.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../dashboard/presentation/screens/dashboard_screen.dart' show openNewBooking, money;
import '../../application/bookings_provider.dart';
import '../../data/booking_model.dart';

class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen> {
  int _filter = 0; // 0 All, 1 Today, 2 Upcoming, 3 Pending, 4 Completed

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(ref.watch(langProvider));
    final all = ref.watch(bookingsProvider);
    final filters = [l.pick('All', 'அனைத்தும்'), l.pick('Today', 'இன்று'), l.pick('Upcoming', 'வரவிருக்கும்'), l.pick('Pending', 'நிலுவை'), l.pick('Completed', 'முடிந்தது')];

    final list = <Booking>[
      ...switch (_filter) {
        1 => all.where((b) => b.isToday),
        2 => all.where((b) => b.isUpcoming),
        3 => all.where((b) => b.status == BookingStatus.pending || !b.paid),
        4 => all.where((b) => b.status == BookingStatus.completed),
        _ => all,
      }
    ]..sort((a, b) => b.dateTime.compareTo(a.dateTime));

    return Scaffold(
      body: Column(
        children: [
          SizedBox(
            height: 50,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ChoiceChip(
                label: Text(filters[i]),
                selected: i == _filter,
                onSelected: (_) => setState(() => _filter = i),
              ),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? _Empty(l: l)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _BookingCard(b: list[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openNewBooking(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(l.newBooking, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.b});
  final Booking b;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = switch (b.status) {
      BookingStatus.confirmed => t.positive,
      BookingStatus.pending => t.warning,
      BookingStatus.completed => const Color(0xFF2D8FE0),
    };
    final time = TimeOfDay.fromDateTime(b.dateTime).format(context);
    final date = '${b.dateTime.day}/${b.dateTime.month}';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.cardBorder)),
      child: Row(
        children: [
          Container(
            width: 46, height: 46,
            decoration: BoxDecoration(color: AppColors.saffron.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: Center(child: Text(b.name.isEmpty ? '?' : b.name[0].toUpperCase(), style: const TextStyle(color: AppColors.saffron, fontWeight: FontWeight.bold, fontSize: 18))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(b.name, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: context.scheme.onSurface)),
                const SizedBox(height: 3),
                Text('${b.service} · $date $time', style: TextStyle(fontSize: 12, color: t.muted)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(money(b.fee), style: TextStyle(fontWeight: FontWeight.bold, color: context.scheme.onSurface)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: c.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(20)),
                child: Text(b.paid ? 'Paid' : b.status.label, style: TextStyle(fontSize: 11, color: c, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.l});
  final L10n l;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.event_busy_rounded, size: 56, color: t.muted),
          const SizedBox(height: 12),
          Text(l.noBookings, style: GoogleFonts.notoSerif(fontSize: 18, color: context.scheme.onSurface)),
          const SizedBox(height: 4),
          Text(l.noBookingsHint, style: TextStyle(color: t.muted)),
        ],
      ),
    );
  }
}

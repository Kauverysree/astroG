import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/booking_model.dart';

/// In-memory bookings store. Starts EMPTY — every entry comes from the user
/// creating a booking, so there is no dummy/seed data. Swap this notifier for
/// a backend-backed repository when the API is available.
class BookingsNotifier extends StateNotifier<List<Booking>> {
  BookingsNotifier() : super(const []);

  void add(Booking b) {
    state = [b, ...state];
  }

  void markPaid(String id) {
    state = [
      for (final b in state)
        if (b.id == id)
          Booking(
            id: b.id, name: b.name, phone: b.phone, service: b.service,
            mode: b.mode, dateTime: b.dateTime, fee: b.fee, notes: b.notes,
            status: b.status, paid: true,
          )
        else
          b,
    ];
  }
}

final bookingsProvider =
    StateNotifierProvider<BookingsNotifier, List<Booking>>((ref) => BookingsNotifier());

// ── Derived selectors (all computed live from bookings) ─────────────────────
final todaysBookingsProvider = Provider<List<Booking>>((ref) {
  final all = ref.watch(bookingsProvider);
  final list = all.where((b) => b.isToday).toList()
    ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  return list;
});

final upcomingBookingsProvider = Provider<List<Booking>>((ref) {
  final all = ref.watch(bookingsProvider);
  final list = all.where((b) => b.isUpcoming).toList()
    ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  return list;
});

final todayRevenueProvider = Provider<double>((ref) {
  return ref.watch(bookingsProvider)
      .where((b) => b.isToday && b.paid)
      .fold(0.0, (sum, b) => sum + b.fee);
});

final pendingDuesProvider = Provider<double>((ref) {
  return ref.watch(bookingsProvider)
      .where((b) => !b.paid)
      .fold(0.0, (sum, b) => sum + b.fee);
});

final monthRevenueProvider = Provider<double>((ref) {
  final n = DateTime.now();
  return ref.watch(bookingsProvider)
      .where((b) => b.paid && b.dateTime.year == n.year && b.dateTime.month == n.month)
      .fold(0.0, (sum, b) => sum + b.fee);
});

/// Customers derived from bookings — unique by phone, with visit counts.
class CustomerSummary {
  CustomerSummary(this.name, this.phone, this.visits, this.lastService);
  final String name;
  final String phone;
  final int visits;
  final String lastService;
}

final customersProvider = Provider<List<CustomerSummary>>((ref) {
  final all = ref.watch(bookingsProvider);
  final byPhone = <String, List<Booking>>{};
  for (final b in all) {
    byPhone.putIfAbsent(b.phone, () => []).add(b);
  }
  final list = byPhone.entries.map((e) {
    final sorted = [...e.value]..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return CustomerSummary(sorted.first.name, e.key, e.value.length, sorted.first.service);
  }).toList()
    ..sort((a, b) => a.name.compareTo(b.name));
  return list;
});

/// Service -> count, sorted desc (for analytics).
final serviceCountsProvider = Provider<List<MapEntry<String, int>>>((ref) {
  final all = ref.watch(bookingsProvider);
  final counts = <String, int>{};
  for (final b in all) {
    counts[b.service] = (counts[b.service] ?? 0) + 1;
  }
  final list = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  return list;
});

import 'package:flutter/material.dart';

enum BookingStatus { pending, confirmed, completed }

extension BookingStatusX on BookingStatus {
  String get label {
    switch (this) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.completed:
        return 'Completed';
    }
  }
}

@immutable
class Booking {
  const Booking({
    required this.id,
    required this.name,
    required this.phone,
    required this.service,
    required this.mode,
    required this.dateTime,
    required this.fee,
    this.notes = '',
    this.status = BookingStatus.confirmed,
    this.paid = false,
  });

  final String id;
  final String name;
  final String phone;
  final String service;
  final String mode;
  final DateTime dateTime;
  final double fee;
  final String notes;
  final BookingStatus status;
  final bool paid;

  bool get isToday {
    final n = DateTime.now();
    return dateTime.year == n.year && dateTime.month == n.month && dateTime.day == n.day;
  }

  bool get isUpcoming => dateTime.isAfter(DateTime.now());
}

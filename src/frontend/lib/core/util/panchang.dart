import 'package:flutter/material.dart';

class Panchang {
  Panchang(this.date);
  final DateTime date;
  factory Panchang.today() => Panchang(DateTime.now());

  static const _weekdaysEn = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'];
  static const _weekdaysTa = ['திங்கள்','செவ்வாய்','புதன்','வியாழன்','வெள்ளி','சனி','ஞாயிறு'];

  String weekday(bool en) => (en ? _weekdaysEn : _weekdaysTa)[date.weekday - 1];

  /// Tamil solar month (Thirukanitha Panchangam approximation).
  /// Each Gregorian month has two Tamil months split ~around the 15th.
  String get tamilMonth {
    const pairs = [
      ('மார்கழி', 'தை'),        // Jan before/after 15
      ('தை',      'மாசி'),       // Feb
      ('மாசி',    'பங்குனி'),    // Mar
      ('பங்குனி', 'சித்திரை'),   // Apr
      ('சித்திரை','வைகாசி'),     // May
      ('வைகாசி',  'ஆனி'),        // Jun
      ('ஆனி',     'ஆடி'),         // Jul
      ('ஆடி',     'ஆவணி'),       // Aug
      ('ஆவணி',    'புரட்டாசி'),  // Sep
      ('புரட்டாசி','ஐப்பசி'),    // Oct
      ('ஐப்பசி',  'கார்த்திகை'),// Nov
      ('கார்த்திகை','மார்கழி'),  // Dec
    ];
    final (before, after) = pairs[date.month - 1];
    return date.day < 15 ? before : after;
  }

  /// "2 Jun · வைகாசி 2026"
  String get fullDateStr {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${date.day} ${months[date.month - 1]} · $tamilMonth ${date.year}';
  }

  ({TimeOfDay start, TimeOfDay end}) get rahuKalam {
    const seg = {
      DateTime.monday: 2, DateTime.tuesday: 7, DateTime.wednesday: 5,
      DateTime.thursday: 6, DateTime.friday: 4, DateTime.saturday: 3, DateTime.sunday: 8,
    };
    final s = seg[date.weekday]!;
    final start = 6 * 60 + (s - 1) * 90;
    return (start: _tod(start), end: _tod(start + 90));
  }

  ({TimeOfDay start, TimeOfDay end}) get abhijit =>
      (start: _tod(11 * 60 + 48), end: _tod(12 * 60 + 36));

  ({TimeOfDay start, TimeOfDay end}) get goodTime {
    final r = rahuKalam;
    final morning = (start: _tod(7 * 60 + 30), end: _tod(9 * 60));
    final overlaps = r.start.hour <= 8 && r.end.hour >= 8;
    return overlaps ? (start: _tod(6 * 60), end: _tod(7 * 60 + 30)) : morning;
  }

  static TimeOfDay _tod(int m) => TimeOfDay(hour: m ~/ 60, minute: m % 60);
}

String fmtTod(TimeOfDay t) {
  final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
  final m = t.minute.toString().padLeft(2, '0');
  return '$h:$m ${t.period == DayPeriod.am ? 'AM' : 'PM'}';
}

String fmtRange(({TimeOfDay start, TimeOfDay end}) r) => '${fmtTod(r.start)}–${fmtTod(r.end)}';

import 'package:flutter/material.dart';
import '../../../../shared/widgets/placeholder_screen.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Calendar',
      icon: Icons.calendar_view_month_rounded,
      description: 'View your daily, weekly and monthly appointment schedule.',
    );
  }
}

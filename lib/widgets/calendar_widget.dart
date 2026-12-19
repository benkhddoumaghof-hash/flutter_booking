import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/reservation.dart';

class CalendarWidget extends StatelessWidget {
  final DateTime focusedDay;
  final DateTime? selectedDay;
  final List<Reservation> reservations;
  final void Function(DateTime selected, DateTime focused) onDaySelected;

  const CalendarWidget({
    super.key,
    required this.focusedDay,
    required this.selectedDay,
    required this.reservations,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    return TableCalendar<Reservation>(
      firstDay: DateTime.now().subtract(const Duration(days: 1)),
      lastDay: DateTime.now().add(const Duration(days: 365)),
      focusedDay: focusedDay,
      startingDayOfWeek: StartingDayOfWeek.monday,
      selectedDayPredicate: (d) => isSameDay(d, selectedDay),
      eventLoader: (day) =>
          reservations.where((r) => isSameDay(r.start, day)).toList(),
      onDaySelected: onDaySelected,
      calendarFormat: CalendarFormat.month,
      availableCalendarFormats: const {CalendarFormat.month: 'Mois'},
    );
  }
}
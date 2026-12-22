import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../models/resource.dart';
import '../../providers/calendar_provider.dart';
import '../../widgets/calendar_widget.dart';
import '../../widgets/reservation_modal.dart';

/// Agenda d'une ressource : calendrier + créneaux déjà pris + bouton de réservation.
class CalendarScreen extends ConsumerStatefulWidget {
  final Resource resource;
  const CalendarScreen({super.key, required this.resource});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _focused = DateTime.now();
  DateTime? _selected = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final reservations = ref.watch(resourceReservationsProvider(widget.resource.id));
    final timeFmt = DateFormat('HH:mm');

    return Scaffold(
      appBar: AppBar(title: Text(widget.resource.name)),
      body: reservations.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur : $e')),
        data: (list) {
          final dayList = list
              .where((r) =>
                  _selected != null &&
                  r.start.year == _selected!.year &&
                  r.start.month == _selected!.month &&
                  r.start.day == _selected!.day)
              .toList()
            ..sort((a, b) => a.start.compareTo(b.start));
          return Column(children: [
            CalendarWidget(
              focusedDay: _focused,
              selectedDay: _selected,
              reservations: list,
              onDaySelected: (s, f) => setState(() {
                _selected = s;
                _focused = f;
              }),
            ),
            const Divider(),
            Expanded(
              child: dayList.isEmpty
                  ? const Center(child: Text('Aucune réservation ce jour-là.'))
                  : ListView(children: [
                      for (final r in dayList)
                        ListTile(
                          leading: const Icon(Icons.lock_clock),
                          title: Text('${timeFmt.format(r.start)} - ${timeFmt.format(r.end)}'),
                          subtitle: Text(r.status.name == 'pending' ? 'En attente de validation' : 'Réservé'),
                        ),
                    ]),
            ),
          ]);
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Réserver'),
        onPressed: _selected == null
            ? null
            : () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => ReservationModal(
                    resource: widget.resource,
                    day: _selected!,
                    existing: reservations.valueOrNull ?? [],
                  ),
                ),
      ),
    );
  }
}
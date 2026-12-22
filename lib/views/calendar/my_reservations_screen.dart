import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../models/reservation.dart';
import '../../providers/calendar_provider.dart';
import '../../services/reservation_service.dart';

class MyReservationsScreen extends ConsumerWidget {
  const MyReservationsScreen({super.key});

  static const _labels = {
    ReservationStatus.pending: 'En attente',
    ReservationStatus.confirmed: 'Confirmée',
    ReservationStatus.cancelled: 'Annulée',
    ReservationStatus.rejected: 'Refusée',
  };

  Future<void> _modify(BuildContext context, WidgetRef ref, Reservation r) async {
    final date = await showDatePicker(
      context: context,
      initialDate: r.start,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
        context: context, initialTime: TimeOfDay.fromDateTime(r.start));
    if (time == null) return;
    final duration = r.end.difference(r.start);
    final newStart = DateTime(date.year, date.month, date.day, time.hour);
    try {
      await ref.read(reservationServiceProvider).modify(
            r, newStart: newStart, newEnd: newStart.add(duration));
    } on SlotConflictException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(myReservationsProvider);
    final fmt = DateFormat('EEE dd/MM HH:mm', 'fr_FR');
    return Scaffold(
      appBar: AppBar(title: const Text('Mes réservations')),
      body: list.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur : $e')),
        data: (items) => items.isEmpty
            ? const Center(child: Text('Aucune réservation.'))
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final r = items[i];
                  return ListTile(
                    title: Text(r.resourceName),
                    subtitle: Text('${fmt.format(r.start)} → ${DateFormat('HH:mm').format(r.end)}\n${_labels[r.status]}'),
                    isThreeLine: true,
                    trailing: r.isActive
                        ? Row(mainAxisSize: MainAxisSize.min, children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _modify(context, ref, r),
                            ),
                            IconButton(
                              icon: const Icon(Icons.cancel),
                              onPressed: () => ref.read(reservationServiceProvider).cancel(r),
                            ),
                          ])
                        : null,
                  );
                },
              ),
      ),
    );
  }
}
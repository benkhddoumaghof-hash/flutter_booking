import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/reservation.dart';
import '../models/resource.dart';
import '../providers/auth_provider.dart';
import '../providers/calendar_provider.dart';
import '../services/reservation_service.dart';

/// Sélection d'un créneau horaire pour un jour donné + réservation.
class ReservationModal extends ConsumerStatefulWidget {
  final Resource resource;
  final DateTime day;
  final List<Reservation> existing;
  const ReservationModal({
    super.key,
    required this.resource,
    required this.day,
    required this.existing,
  });

  @override
  ConsumerState<ReservationModal> createState() => _ReservationModalState();
}

class _ReservationModalState extends ConsumerState<ReservationModal> {
  static const openHour = 8, closeHour = 20;
  int? _startHour;
  int _duration = 1;
  bool _loading = false;

  bool _isTaken(int hour) {
    final s = DateTime(widget.day.year, widget.day.month, widget.day.day, hour);
    final e = s.add(const Duration(hours: 1));
    return widget.existing.any((r) => r.start.isBefore(e) && r.end.isAfter(s));
  }

  bool _isPast(int hour) => DateTime(
          widget.day.year, widget.day.month, widget.day.day, hour)
      .isBefore(DateTime.now());

  Future<void> _confirm() async {
    final user = ref.read(currentUserProvider).valueOrNull;
    if (user == null || _startHour == null) return;
    final d = widget.day;
    final start = DateTime(d.year, d.month, d.day, _startHour!);
    final end = start.add(Duration(hours: _duration));
    setState(() => _loading = true);
    try {
      await ref.read(reservationServiceProvider).book(
            resource: widget.resource, userId: user.uid, start: start, end: end);
      if (mounted) Navigator.pop(context);
    } on SlotConflictException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Choisir un créneau', style: Theme.of(context).textTheme.titleLarge),
        if (widget.resource.requiresApproval)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text('Cette ressource nécessite la validation d\'un manager.'),
          ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (var h = openHour; h < closeHour; h++)
            ChoiceChip(
              label: Text('${h.toString().padLeft(2, '0')}:00'),
              selected: _startHour == h,
              onSelected: (_isTaken(h) || _isPast(h))
                  ? null
                  : (_) => setState(() => _startHour = h),
            ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          const Text('Durée : '),
          DropdownButton<int>(
            value: _duration,
            items: [for (var i = 1; i <= 4; i++) DropdownMenuItem(value: i, child: Text('$i h'))],
            onChanged: (v) => setState(() => _duration = v ?? 1),
          ),
        ]),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: (_startHour == null || _loading) ? null : _confirm,
            child: _loading
                ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Réserver'),
          ),
        ),
      ]),
    );
  }
}
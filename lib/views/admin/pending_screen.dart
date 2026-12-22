import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../providers/calendar_provider.dart';

/// Validation des réservations en attente (manager / admin).
class PendingScreen extends ConsumerWidget {
  const PendingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingReservationsProvider);
    final service = ref.read(reservationServiceProvider);
    final fmt = DateFormat('dd/MM HH:mm');
    return Scaffold(
      appBar: AppBar(title: const Text('Réservations à valider')),
      body: pending.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur : $e')),
        data: (items) => items.isEmpty
            ? const Center(child: Text('Rien à valider.'))
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final r = items[i];
                  return ListTile(
                    title: Text(r.resourceName),
                    subtitle: Text('${fmt.format(r.start)} → ${fmt.format(r.end)}'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(
                        icon: const Icon(Icons.check, color: Colors.green),
                        onPressed: () => service.approve(r),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () => service.reject(r),
                      ),
                    ]),
                  );
                },
              ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';
import '../../providers/calendar_provider.dart';
import '../../providers/resource_provider.dart';
import '../../widgets/resource_card.dart';
import '../admin/admin_screen.dart';
import '../admin/pending_screen.dart';
import '../calendar/calendar_screen.dart';
import '../calendar/my_reservations_screen.dart';
import 'notifications_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final resources = ref.watch(filteredResourcesProvider);
    final all = ref.watch(resourcesProvider).valueOrNull ?? [];
    final types = all.map((r) => r.type).toSet().toList()..sort();
    final filter = ref.watch(typeFilterProvider);
    final unread = ref.watch(unreadCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ressources'),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text('$unread'),
              child: const Icon(Icons.notifications),
            ),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const NotificationsScreen())),
          ),
          IconButton(
            tooltip: 'Mes réservations',
            icon: const Icon(Icons.event_note),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const MyReservationsScreen())),
          ),
          if (user?.isManager ?? false)
            IconButton(
              tooltip: 'Validations',
              icon: const Icon(Icons.fact_check),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const PendingScreen())),
            ),
          if (user?.isAdmin ?? false)
            IconButton(
              tooltip: 'Administration',
              icon: const Icon(Icons.admin_panel_settings),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AdminScreen())),
            ),
          IconButton(
            tooltip: 'Déconnexion',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authServiceProvider).signOut(),
          ),
        ],
      ),
      body: Column(children: [
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              Padding(
                padding: const EdgeInsets.all(4),
                child: ChoiceChip(
                  label: const Text('Tous'),
                  selected: filter == null,
                  onSelected: (_) => ref.read(typeFilterProvider.notifier).state = null,
                ),
              ),
              for (final t in types)
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: ChoiceChip(
                    label: Text(t),
                    selected: filter == t,
                    onSelected: (_) => ref.read(typeFilterProvider.notifier).state = t,
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: resources.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Erreur : $e')),
            data: (list) => list.isEmpty
                ? const Center(child: Text('Aucune ressource.'))
                : ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (_, i) => ResourceCard(
                      resource: list[i],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => CalendarScreen(resource: list[i])),
                      ),
                    ),
                  ),
          ),
        ),
      ]),
    );
  }
}
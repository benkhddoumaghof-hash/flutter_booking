import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/resource.dart';
import '../../providers/resource_provider.dart';

/// CRUD des ressources (admin uniquement).
class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  Future<void> _edit(BuildContext context, WidgetRef ref, [Resource? existing]) async {
    final name = TextEditingController(text: existing?.name);
    final type = TextEditingController(text: existing?.type);
    final desc = TextEditingController(text: existing?.description);
    final cap = TextEditingController(text: '${existing?.capacity ?? 1}');
    final img = TextEditingController(text: existing?.imageUrl);
    var approval = existing?.requiresApproval ?? false;

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(existing == null ? 'Nouvelle ressource' : 'Modifier'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'Nom')),
              TextField(controller: type, decoration: const InputDecoration(labelText: 'Type (salle, véhicule, matériel…)')),
              TextField(controller: desc, decoration: const InputDecoration(labelText: 'Description')),
              TextField(controller: cap, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Capacité')),
              TextField(controller: img, decoration: const InputDecoration(labelText: 'URL de l\'image')),
              SwitchListTile(
                title: const Text('Validation manager requise'),
                value: approval,
                onChanged: (v) => setState(() => approval = v),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Enregistrer')),
          ],
        ),
      ),
    );
    if (ok != true) return;

    final r = Resource(
      id: existing?.id ?? '',
      name: name.text.trim(),
      type: type.text.trim().toLowerCase(),
      description: desc.text.trim(),
      capacity: int.tryParse(cap.text) ?? 1,
      imageUrl: img.text.trim(),
      requiresApproval: approval,
    );
    final service = ref.read(resourceServiceProvider);
    existing == null ? await service.create(r) : await service.update(r);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resources = ref.watch(resourcesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Gestion des ressources')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _edit(context, ref),
        child: const Icon(Icons.add),
      ),
      body: resources.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur : $e')),
        data: (list) => ListView.builder(
          itemCount: list.length,
          itemBuilder: (_, i) => ListTile(
            title: Text(list[i].name),
            subtitle: Text('${list[i].type} · ${list[i].capacity} pers.'
                '${list[i].requiresApproval ? ' · validation requise' : ''}'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(icon: const Icon(Icons.edit), onPressed: () => _edit(context, ref, list[i])),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => ref.read(resourceServiceProvider).delete(list[i].id),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
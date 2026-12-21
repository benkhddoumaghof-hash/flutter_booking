import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/resource.dart';
import '../services/resource_service.dart';

final resourceServiceProvider = Provider((ref) => ResourceService());

final resourcesProvider = StreamProvider<List<Resource>>(
    (ref) => ref.watch(resourceServiceProvider).watchAll());

/// Filtre par type ; null = tous.
final typeFilterProvider = StateProvider<String?>((ref) => null);

final filteredResourcesProvider = Provider<AsyncValue<List<Resource>>>((ref) {
  final filter = ref.watch(typeFilterProvider);
  return ref.watch(resourcesProvider).whenData(
        (list) => filter == null ? list : list.where((r) => r.type == filter).toList(),
      );
});
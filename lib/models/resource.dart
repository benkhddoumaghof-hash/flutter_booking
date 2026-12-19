import 'package:cloud_firestore/cloud_firestore.dart';

class Resource {
  final String id;
  final String name;
  final String type; // salle, vehicule, materiel...
  final String description;
  final int capacity;
  final String imageUrl;
  final bool requiresApproval;

  const Resource({
    required this.id,
    required this.name,
    required this.type,
    this.description = '',
    this.capacity = 1,
    this.imageUrl = '',
    this.requiresApproval = false,
  });

  factory Resource.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Resource(
      id: doc.id,
      name: d['name'] ?? '',
      type: d['type'] ?? '',
      description: d['description'] ?? '',
      capacity: (d['capacity'] ?? 1) as int,
      imageUrl: d['imageUrl'] ?? '',
      requiresApproval: d['requiresApproval'] ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'type': type,
        'description': description,
        'capacity': capacity,
        'imageUrl': imageUrl,
        'requiresApproval': requiresApproval,
      };
}
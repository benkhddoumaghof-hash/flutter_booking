import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/resource.dart';

class ResourceService {
  final FirebaseFirestore _db;
  ResourceService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('resources');

  Stream<List<Resource>> watchAll() => _col
      .orderBy('name')
      .snapshots()
      .map((s) => s.docs.map(Resource.fromDoc).toList());

  // CRUD : réservé aux admins (appliqué aussi par les règles Firestore).
  Future<void> create(Resource r) => _col.add(r.toMap());
  Future<void> update(Resource r) => _col.doc(r.id).update(r.toMap());
  Future<void> delete(String id) => _col.doc(id).delete();
}
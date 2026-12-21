import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_notification.dart';

class NotificationService {
  final FirebaseFirestore _db;
  NotificationService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('notifications');

  Stream<List<AppNotification>> watchForUser(String uid) => _col
      .where('userId', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(AppNotification.fromDoc).toList());

  Future<void> send(String userId, String type, String message) =>
      _col.add({
        'userId': userId,
        'type': type,
        'message': message,
        'read': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<void> markRead(String id) => _col.doc(id).update({'read': true});
}
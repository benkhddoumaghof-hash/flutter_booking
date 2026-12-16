import 'package:cloud_firestore/cloud_firestore.dart';

enum ReservationStatus { pending, confirmed, cancelled, rejected }

class Reservation {
  final String id;
  final String resourceId;
  final String resourceName;
  final String userId;
  final DateTime start;
  final DateTime end;
  final ReservationStatus status;

  const Reservation({
    required this.id,
    required this.resourceId,
    required this.resourceName,
    required this.userId,
    required this.start,
    required this.end,
    required this.status,
  });

  /// Une réservation "active" bloque le créneau.
  bool get isActive =>
      status == ReservationStatus.pending ||
      status == ReservationStatus.confirmed;

  factory Reservation.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Reservation(
      id: doc.id,
      resourceId: d['resourceId'] ?? '',
      resourceName: d['resourceName'] ?? '',
      userId: d['userId'] ?? '',
      start: (d['start'] as Timestamp).toDate(),
      end: (d['end'] as Timestamp).toDate(),
      status: ReservationStatus.values.firstWhere(
        (s) => s.name == d['status'],
        orElse: () => ReservationStatus.pending,
      ),
    );
  }

  Map<String, dynamic> toMap() => {
        'resourceId': resourceId,
        'resourceName': resourceName,
        'userId': userId,
        'start': Timestamp.fromDate(start),
        'end': Timestamp.fromDate(end),
        'status': status.name,
      };
}
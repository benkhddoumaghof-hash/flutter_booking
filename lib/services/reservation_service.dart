import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../models/reservation.dart';
import '../models/resource.dart';
import 'notification_service.dart';

class SlotConflictException implements Exception {
  @override
  String toString() => 'Ce créneau est déjà réservé.';
}

/// Anti double-réservation : chaque heure réservée = un document
/// `resources/{id}/slots/{yyyyMMddHH}`. Dans une transaction on lit tous les
/// slots du créneau demandé : si l'un existe, c'est un conflit. Sinon on les
/// crée avec la réservation.
class ReservationService {
  final FirebaseFirestore _db;
  final NotificationService _notifications;

  ReservationService({FirebaseFirestore? db, NotificationService? notifications})
      : _db = db ?? FirebaseFirestore.instance,
        _notifications = notifications ?? NotificationService();

  static final _slotFmt = DateFormat('yyyyMMddHH');

  CollectionReference<Map<String, dynamic>> get _reservations =>
      _db.collection('reservations');

  DocumentReference<Map<String, dynamic>> _slotRef(String resourceId, DateTime h) =>
      _db.collection('resources').doc(resourceId).collection('slots').doc(_slotFmt.format(h));

  /// Heures pleines couvertes par [start, end[.
  List<DateTime> _hours(DateTime start, DateTime end) {
    final out = <DateTime>[];
    var h = DateTime(start.year, start.month, start.day, start.hour);
    while (h.isBefore(end)) {
      out.add(h);
      h = h.add(const Duration(hours: 1));
    }
    return out;
  }

  // --- Lecture temps réel ---

  Stream<List<Reservation>> watchForResource(String resourceId) => _reservations
      .where('resourceId', isEqualTo: resourceId)
      .snapshots()
      .map((s) => s.docs.map(Reservation.fromDoc).where((r) => r.isActive).toList());

  Stream<List<Reservation>> watchForUser(String uid) => _reservations
      .where('userId', isEqualTo: uid)
      .orderBy('start')
      .snapshots()
      .map((s) => s.docs.map(Reservation.fromDoc).toList());

  Stream<List<Reservation>> watchPending() => _reservations
      .where('status', isEqualTo: ReservationStatus.pending.name)
      .snapshots()
      .map((s) => s.docs.map(Reservation.fromDoc).toList());

  // --- Écriture ---

  Future<void> book({
    required Resource resource,
    required String userId,
    required DateTime start,
    required DateTime end,
  }) async {
    if (!end.isAfter(start)) throw ArgumentError('Fin avant début');
    final status = resource.requiresApproval
        ? ReservationStatus.pending
        : ReservationStatus.confirmed;
    final resRef = _reservations.doc();

    await _db.runTransaction((tx) async {
      final hours = _hours(start, end);
      final slotRefs = hours.map((h) => _slotRef(resource.id, h)).toList();
      final snaps = [for (final r in slotRefs) await tx.get(r)];
      if (snaps.any((s) => s.exists)) throw SlotConflictException();

      tx.set(
        resRef,
        Reservation(
          id: resRef.id,
          resourceId: resource.id,
          resourceName: resource.name,
          userId: userId,
          start: start,
          end: end,
          status: status,
        ).toMap(),
      );
      for (final r in slotRefs) {
        tx.set(r, {'reservationId': resRef.id, 'userId': userId});
      }
    });

    await _notifications.send(
      userId,
      status == ReservationStatus.pending ? 'attente' : 'confirmation',
      status == ReservationStatus.pending
          ? 'Votre demande pour ${resource.name} attend la validation d\'un manager.'
          : 'Réservation confirmée : ${resource.name}.',
    );
  }

  Future<void> _freeSlots(Transaction tx, Reservation r) async {
    for (final h in _hours(r.start, r.end)) {
      tx.delete(_slotRef(r.resourceId, h));
    }
  }

  /// Annulation (par l'utilisateur) ou par un admin ([byAdmin]).
  Future<void> cancel(Reservation r, {bool byAdmin = false}) async {
    await _db.runTransaction((tx) async {
      await _freeSlots(tx, r);
      tx.update(_reservations.doc(r.id), {'status': ReservationStatus.cancelled.name});
    });
    await _notifications.send(
      r.userId,
      'annulation',
      byAdmin
          ? 'Votre réservation de ${r.resourceName} a été annulée par un administrateur.'
          : 'Réservation de ${r.resourceName} annulée.',
    );
  }

  /// Modification = libération des anciens slots + prise des nouveaux, de façon atomique.
  Future<void> modify(
    Reservation r, {
    required DateTime newStart,
    required DateTime newEnd,
    bool byAdmin = false,
  }) async {
    if (!newEnd.isAfter(newStart)) throw ArgumentError('Fin avant début');
    await _db.runTransaction((tx) async {
      final oldKeys = _hours(r.start, r.end).map(_slotFmt.format).toSet();
      final newHours = _hours(newStart, newEnd);
      // Toutes les lectures avant toute écriture.
      for (final h in newHours) {
        if (oldKeys.contains(_slotFmt.format(h))) continue; // déjà à nous
        final s = await tx.get(_slotRef(r.resourceId, h));
        if (s.exists) throw SlotConflictException();
      }
      await _freeSlots(tx, r);
      for (final h in newHours) {
        tx.set(_slotRef(r.resourceId, h), {'reservationId': r.id, 'userId': r.userId});
      }
      tx.update(_reservations.doc(r.id), {
        'start': Timestamp.fromDate(newStart),
        'end': Timestamp.fromDate(newEnd),
      });
    });
    if (byAdmin) {
      await _notifications.send(r.userId, 'modification',
          'Un administrateur a modifié votre réservation de ${r.resourceName}.');
    }
  }

  /// Validation / refus par un manager.
  Future<void> approve(Reservation r) async {
    await _reservations.doc(r.id).update({'status': ReservationStatus.confirmed.name});
    await _notifications.send(r.userId, 'confirmation',
        'Votre réservation de ${r.resourceName} a été validée.');
  }

  Future<void> reject(Reservation r) async {
    await _db.runTransaction((tx) async {
      await _freeSlots(tx, r);
      tx.update(_reservations.doc(r.id), {'status': ReservationStatus.rejected.name});
    });
    await _notifications.send(r.userId, 'annulation',
        'Votre demande pour ${r.resourceName} a été refusée.');
  }
}
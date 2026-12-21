import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_notification.dart';
import '../models/reservation.dart';
import '../services/notification_service.dart';
import '../services/reservation_service.dart';
import 'auth_provider.dart';

final reservationServiceProvider = Provider((ref) => ReservationService());
final notificationServiceProvider = Provider((ref) => NotificationService());

/// Réservations actives d'une ressource (calendrier).
final resourceReservationsProvider =
    StreamProvider.family<List<Reservation>, String>((ref, resourceId) =>
        ref.watch(reservationServiceProvider).watchForResource(resourceId));

final myReservationsProvider = StreamProvider<List<Reservation>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return const Stream.empty();
  return ref.watch(reservationServiceProvider).watchForUser(user.uid);
});

final pendingReservationsProvider = StreamProvider<List<Reservation>>(
    (ref) => ref.watch(reservationServiceProvider).watchPending());

final notificationsProvider = StreamProvider<List<AppNotification>>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user == null) return const Stream.empty();
  return ref.watch(notificationServiceProvider).watchForUser(user.uid);
});

final unreadCountProvider = Provider<int>((ref) =>
    ref.watch(notificationsProvider).valueOrNull?.where((n) => !n.read).length ?? 0);
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final firebaseUserProvider = StreamProvider<User?>(
    (ref) => ref.watch(authServiceProvider).authChanges());

/// Profil Firestore (avec le rôle) de l'utilisateur connecté.
final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final fbUser = ref.watch(firebaseUserProvider).valueOrNull;
  if (fbUser == null) return Stream.value(null);
  return ref.watch(authServiceProvider).watchUser(fbUser.uid);
});
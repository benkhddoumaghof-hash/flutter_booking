import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

class AuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  AuthService({FirebaseAuth? auth, FirebaseFirestore? db})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  Stream<User?> authChanges() => _auth.authStateChanges();

  Stream<AppUser?> watchUser(String uid) => _db
      .collection('users')
      .doc(uid)
      .snapshots()
      .map((d) => d.exists ? AppUser.fromDoc(d) : null);

  Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  /// Les nouveaux comptes sont toujours "user".
  /// Le passage en manager/admin se fait depuis la console Firebase ou par un admin.
  Future<void> signUp(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    final user = AppUser(uid: cred.user!.uid, name: name, email: email);
    await _db.collection('users').doc(user.uid).set(user.toMap());
  }

  Future<void> updateName(String uid, String name) =>
      _db.collection('users').doc(uid).update({'name': name});

  Future<void> signOut() => _auth.signOut();
}
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<User?> get authChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<User> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return credential.user!;
  }

  Future<User> createAccount(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return credential.user!;
  }

  Future<UserModel?> readProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    final data = doc.data();
    return data == null ? null : UserModel.fromMap(uid, data);
  }

  Future<UserModel> saveProfile({
    required User user,
    required String name,
    required String pharmacyName,
  }) async {
    // Password tidak pernah disimpan ke Firestore.
    final profile = UserModel(
      uid: user.uid,
      name: name.trim(),
      email: user.email ?? '',
      pharmacyName: pharmacyName.trim(),
    );
    await _firestore.collection('users').doc(user.uid).set(
      profile.toMap(),
      SetOptions(merge: true),
    );
    return profile;
  }

  Future<void> signOut() => _auth.signOut();
}
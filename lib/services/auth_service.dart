import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';
import 'local_database_service.dart';

class AuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final LocalDatabaseService _local;

  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    LocalDatabaseService? local,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
       _local = local ?? LocalDatabaseService();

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
    try {
      final doc = await _firestore
          .collection('users')
          .doc(uid)
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 8));
      final data = doc.data();
      if (data == null) {
        try {
          await _local.removeProfile(uid);
        } catch (_) {}
        return null;
      }
      final profile = UserModel.fromMap(uid, data);
      await _cache(profile);
      return profile;
    } on TimeoutException {
      return _readCachedProfile(uid);
    } on FirebaseException catch (e) {
      // Jangan menampilkan data lokal jika server menolak izin.
      if (e.code != 'unavailable' &&
          e.code != 'deadline-exceeded' &&
          e.code != 'network-request-failed') {
        rethrow;
      }
      return _readCachedProfile(uid);
    }
  }

  Future<UserModel> _readCachedProfile(String uid) async {
    final data = await _local.readProfile(uid);
    if (data == null) {
      // Tidak dapat membedakan profil belum dibuat vs. cache kosong saat offline.
      throw StateError('Profil offline belum tersedia.');
    }
    return UserModel.fromMap(uid, data);
  }

  Future<void> _cache(UserModel profile) async {
    try {
      await _local.cacheProfile(profile.uid, profile.toMap());
    } catch (_) {
      // Profil online tetap boleh dipakai apabila disk tidak tersedia.
    }
  }

  Future<UserModel> saveProfile({
    required User user,
    required String name,
    required String pharmacyName,
  }) async {
    // Password tidak pernah disimpan ke Firestore atau SQLite.
    final profile = UserModel(
      uid: user.uid,
      name: name.trim(),
      email: user.email ?? '',
      pharmacyName: 'Apotek Sehat',
    );
    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(profile.toMap(), SetOptions(merge: true))
        .timeout(const Duration(seconds: 12));
    await _cache(profile);
    return profile;
  }

  Future<UserModel> updateProfileName({
    required String uid,
    required String name,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty || _auth.currentUser?.uid != uid) {
      throw StateError('Nama atau sesi tidak valid.');
    }
    final ref = _firestore.collection('users').doc(uid);

    // Ubah hanya nama; pertahankan email dan data profil lainnya.
    final updated = await _firestore.runTransaction<UserModel>(
      (transaction) async {
        final snapshot = await transaction.get(ref);
        final data = snapshot.data();
        if (data == null) {
          throw StateError('Profil tidak ditemukan.');
        }
        transaction.update(ref, {'name': cleanName});
        return UserModel.fromMap(uid, {...data, 'name': cleanName});
      },
    );
    await _cache(updated);
    return updated;
  }

  Future<void> signOut() => _auth.signOut();
}
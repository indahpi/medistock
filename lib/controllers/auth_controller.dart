import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../models/user_model.dart';
import '../bindings/session_binding.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import 'navigation_controller.dart';

class AuthController extends GetxController {
  final AuthService _service;
  AuthController(this._service);

  final user = Rxn<User>();
  final profile = Rxn<UserModel>();
  final initializing = true.obs;
  final busy = false.obs;
  final error = ''.obs;
  final profileError = ''.obs;
  StreamSubscription<User?>? _subscription;
  int _generation = 0;

  @override
  void onInit() {
    super.onInit();
    // Firebase sendiri mempertahankan sesi; tidak menyimpan password lokal.
    _subscription = _service.authChanges.listen(
      (account) {
        if (!busy.value) {
          final hadAccount = user.value != null;
          unawaited(
            _syncAccount(account).then((_) {
              if (hadAccount && account == null && user.value == null) {
                Get.offAllNamed(AppRoutes.login);
              }
            }),
          );
        }
      },
      onError: (Object e) {
        initializing.value = false;
        error.value = 'Sesi tidak dapat diperiksa. Silakan coba kembali.';
      },
    );
  }

  Future<void> _syncAccount(User? account) async {
    final generation = ++_generation;
    initializing.value = true;
    profileError.value = '';
    profile.value = null;
    if (account?.uid != user.value?.uid || account == null) {
      SessionBinding.clear();
    }
    user.value = account;
    try {
      if (account != null) {
        final loaded = await _service.readProfile(account.uid);
        if (generation == _generation) {
          if (loaded?.isComplete == true) {
            SessionBinding(account.uid).dependencies();
          }
          profile.value = loaded;
        }
      } else {
        Get.find<NavigationController>().reset();
      }
    } catch (_) {
      if (generation == _generation) {
        profileError.value =
            'Profil belum dapat dimuat. Periksa koneksi dan aturan Firestore.';
      }
    } finally {
      if (generation == _generation) {
        initializing.value = false;
      }
    }
  }

  Future<void> retryProfile() => _syncAccount(_service.currentUser);

  Future<bool> login(String email, String password) async {
    if (busy.value) return false;
    busy.value = true;
    error.value = '';
    try {
      final account = await _service.signIn(email, password);
      await _syncAccount(account);
      return true;
    } on FirebaseAuthException catch (e) {
      error.value = _message(e.code);
      return false;
    } catch (_) {
      error.value = 'Login gagal. Coba lagi.';
      return false;
    } finally {
      busy.value = false;
    }
  }

  Future<bool> register({
    required String name,
    required String pharmacyName,
    required String email,
    required String password,
  }) async {
    if (busy.value) return false;
    busy.value = true;
    error.value = '';
    try {
      final account = await _service.createAccount(email, password);
      ++_generation;
      initializing.value = true;
      profile.value = null;
      SessionBinding.clear();
      user.value = account;
      profileError.value = '';
      try {
        final savedProfile = await _service.saveProfile(
          user: account,
          name: name,
          pharmacyName: pharmacyName,
        );
        if (savedProfile.isComplete) {
          SessionBinding(account.uid).dependencies();
        }
        profile.value = savedProfile;
      } catch (_) {
        // Akun Auth mungkin berhasil dibuat walaupun penyimpanan profil gagal.
        // AuthGate akan meminta pengguna melengkapi profil; jangan daftar ulang.
        error.value =
            'Akun dibuat, tetapi profil belum tersimpan. Lengkapi profil.';
      } finally {
        initializing.value = false;
      }
      return true;
    } on FirebaseAuthException catch (e) {
      error.value = _message(e.code);
      return false;
    } catch (_) {
      error.value = 'Pendaftaran gagal. Coba lagi.';
      return false;
    } finally {
      busy.value = false;
    }
  }

  Future<void> completeProfile(String name, String pharmacyName) async {
    final account = _service.currentUser;
    if (account == null || busy.value) return;
    busy.value = true;
    error.value = '';
    try {
      final newProfile = await _service.saveProfile(
        user: account,
        name: name,
        pharmacyName: pharmacyName,
      );
      if (_service.currentUser?.uid == account.uid) {
        if (newProfile.isComplete) {
          SessionBinding(account.uid).dependencies();
        }
        profile.value = newProfile;
        profileError.value = '';
      }
    } catch (_) {
      error.value = 'Profil gagal disimpan. Cek internet dan Rules Firestore.';
    } finally {
      busy.value = false;
    }
  }

  Future<bool> updateProfileName(String name) async {
    if (busy.value) return false;
    final cleanName = name.trim();
    final account = _service.currentUser;
    final previous = profile.value;
    error.value = '';
    if (cleanName.isEmpty) {
      error.value = 'Nama wajib diisi.';
      return false;
    }
    if (account == null || previous?.uid != account.uid) {
      error.value = 'Sesi tidak valid. Silakan masuk kembali.';
      return false;
    }
    if (previous?.name == cleanName) return true;
    busy.value = true;
    try {
      final updated = await _service.updateProfileName(
        uid: account.uid,
        name: cleanName,
      );
      if (_service.currentUser?.uid != account.uid ||
          profile.value?.uid != account.uid) {
        return false;
      }
      profile.value = updated;
      return true;
    } catch (_) {
      error.value = 'Nama gagal disimpan. Periksa koneksi dan Rules Firestore.';
      return false;
    } finally {
      busy.value = false;
    }
  }

  Future<void> logout() async {
    if (busy.value) return;
    busy.value = true;
    error.value = '';
    try {
      await _service.signOut();
      await _syncAccount(null);
      // Kembali ke gate login sekaligus membuang halaman tambahan dari stack.
      Get.offAllNamed(AppRoutes.login);
    } catch (_) {
      error.value = 'Gagal keluar. Silakan coba lagi.';
    } finally {
      busy.value = false;
    }
  }

  String _message(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Email atau password tidak sesuai.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan login.';
      case 'weak-password':
        return 'Password terlalu lemah. Gunakan minimal 6 karakter.';
      case 'network-request-failed':
        return 'Koneksi internet bermasalah.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Tunggu beberapa saat.';
      case 'operation-not-allowed':
        return 'Aktifkan Email/Password di Firebase Authentication.';
      default:
        return 'Autentikasi gagal. Periksa data dan koneksi.';
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
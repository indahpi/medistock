import 'package:get/get.dart';

import '../models/dashboard_data.dart';
import '../services/dashboard_service.dart';
import 'auth_controller.dart';

class DashboardController extends GetxController {
  final DashboardService _service;
  final AuthController _auth;
  DashboardController(this._service, this._auth);

  final data = Rxn<DashboardData>();
  final loading = false.obs;
  final error = ''.obs;
  Worker? _worker;
  int _generation = 0;

  @override
  void onInit() {
    super.onInit();
    _worker = ever(_auth.profile, (_) {
      data.value = null; // Jangan tampilkan cache milik pengguna sebelumnya.
      refreshData();
    });
    if (_auth.profile.value != null) refreshData();
  }

  Future<void> refreshData() async {
    final generation = ++_generation;
    final uid = _auth.profile.value?.uid;
    if (uid == null) {
      data.value = null;
      loading.value = false;
      error.value = '';
      return;
    }
    loading.value = true;
    error.value = '';
    try {
      final result = await _service.load(uid);
      if (generation == _generation && _auth.profile.value?.uid == uid) {
        data.value = result;
      }
    } catch (_) {
      if (generation == _generation) {
        data.value = null;
        error.value = 'Data belum dapat dimuat. Periksa koneksi, data, dan Firestore Rules.';
      }
    } finally {
      if (generation == _generation) loading.value = false;
    }
  }

  @override
  void onClose() {
    _worker?.dispose();
    super.onClose();
  }
}
import 'package:get/get.dart';

import '../controllers/obat_controller.dart';
import '../controllers/mutation_controller.dart';
import '../services/mutation_service.dart';

/// Binding integrasi: memakai modul asli tanpa mengubah implementasi
/// ObatBinding, MutationBinding, atau controller/service milik anggota lain.
/// Modul yang dipakai lintas tab harus bertahan sampai sesi berakhir.
class SessionBinding extends Bindings {
  final String uid;
  SessionBinding(this.uid);

  @override
  void dependencies() {
    if (Get.isRegistered<ObatController>() &&
        Get.find<ObatController>().uid != uid) {
      clear();
    }
    if (!Get.isRegistered<ObatController>()) {
      Get.put<ObatController>(ObatController(uid: uid), permanent: true);
    }
    if (!Get.isRegistered<MutationService>()) {
      Get.put<MutationService>(MutationService(), permanent: true);
    }
    if (!Get.isRegistered<MutationController>()) {
      Get.put<MutationController>(
        MutationController(Get.find<MutationService>()),
        permanent: true,
      );
    }
  }

  static void clear() {
    if (Get.isRegistered<ObatController>()) {
      Get.delete<ObatController>(force: true);
    }
    if (Get.isRegistered<MutationController>()) {
      Get.delete<MutationController>(force: true);
    }
    if (Get.isRegistered<MutationService>()) {
      Get.delete<MutationService>(force: true);
    }
  }
}
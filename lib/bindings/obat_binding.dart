import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../controllers/obat_controller.dart';

class ObatBinding extends Bindings {
  @override
  void dependencies() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError(
        'Pengguna harus login sebelum mengakses data obat.',
      );
    }

    Get.lazyPut<ObatController>(
      () => ObatController(uid: user.uid),
    );
  }
}
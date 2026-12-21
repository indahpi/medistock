import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state.dart';
import '../main_page.dart';
import 'complete_profile_page.dart';
import 'login_page.dart';

class AuthGate extends GetView<AuthController> {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    if (controller.initializing.value) {
      return const Scaffold(
        body: LoadingWidget(label: 'Memeriksa sesi pengguna...'),
      );
    }
    if (controller.user.value == null) return const LoginPage();
    if (controller.profileError.value.isNotEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('MediStock')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                EmptyState(
                  message: controller.profileError.value,
                  icon: Icons.wifi_off,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: controller.busy.value
                      ? null
                      : controller.retryProfile,
                  child: const Text('Coba lagi'),
                ),
                TextButton(
                  onPressed: controller.busy.value ? null : controller.logout,
                  child: const Text('Keluar akun'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (controller.profile.value?.isComplete != true) {
      return const CompleteProfilePage();
    }
    return const MainPage();
  });
}
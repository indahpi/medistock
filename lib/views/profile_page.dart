import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../themes/app_colors.dart';

class ProfilePage extends GetView<AuthController> {
  const ProfilePage({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar akun?'),
        content: const Text(
          'Kamu harus masuk kembali untuk mengakses persediaan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirm == true) await controller.logout();
  }

  @override
  Widget build(BuildContext context) => Obx(() {
    final p = controller.profile.value;
    final busy = controller.busy.value;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Profil',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 20),
        Card(
          elevation: 0,
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 35,
                  backgroundColor: AppColors.secondary,
                  child: Icon(
                    Icons.person_outline,
                    color: AppColors.primary,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  p?.name ?? 'Petugas',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  p?.pharmacyName ?? 'MediStock',
                  style: const TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 12),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Email'),
                  subtitle: Text(
                    p?.email ?? controller.user.value?.email ?? '—',
                  ),
                ),
                const ListTile(
                  leading: Icon(Icons.badge_outlined),
                  title: Text('Peran'),
                  subtitle: Text('Pengelola persediaan'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.error,
            side: const BorderSide(color: AppColors.error),
            minimumSize: const Size(48, 52),
          ),
          onPressed: busy ? null : () => _confirmLogout(context),
          icon: const Icon(Icons.logout),
          label: Text(busy ? 'Memproses...' : 'Keluar akun'),
        ),
        if (controller.error.value.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              controller.error.value,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
      ],
    );
  });
}
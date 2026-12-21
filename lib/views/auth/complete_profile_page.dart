
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../themes/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class CompleteProfilePage extends StatefulWidget {
  const CompleteProfilePage({super.key});

  @override
  State<CompleteProfilePage> createState() =>
      _CompleteProfilePageState();
}

class _CompleteProfilePageState extends State<CompleteProfilePage> {
  final auth = Get.find<AuthController>();
  final _form = GlobalKey<FormState>();
  final name = TextEditingController();

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Lengkapi profil'),
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _form,
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Akun sudah terdaftar. Lengkapi nama kamu sebagai pengelola Apotek Sehat.',
                ),

                const SizedBox(height: 18),

                CustomTextfield(
                  controller: name,
                  label: 'Nama lengkap',
                  icon: Icons.person_outline,
                  enabled: !auth.busy.value,
                  validator: (v) =>
                      v == null || v.trim().isEmpty
                          ? 'Wajib diisi'
                          : null,
                ),

                const SizedBox(height: 12),

                if (auth.error.value.isNotEmpty)
                  Text(
                    auth.error.value,
                    style: const TextStyle(
                      color: AppColors.error,
                    ),
                  ),

                const SizedBox(height: 16),

                CustomButton(
                  label: 'Simpan profil',
                  loading: auth.busy.value,
                  onPressed: () {
                    if (_form.currentState!.validate()) {
                      auth.completeProfile(
                        name.text.trim(),
                        'Apotek Sehat',
                      );
                    }
                  },
                ),

                Center(
                  child: TextButton(
                    onPressed: auth.busy.value
                        ? null
                        : auth.logout,
                    child: const Text('Keluar akun'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
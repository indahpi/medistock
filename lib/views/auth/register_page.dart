
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../routes/app_routes.dart';
import '../../themes/app_colors.dart';
import '../../widgets/app_brand.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  final auth = Get.find<AuthController>();

  bool _hide = true;
  bool _hideConfirm = true;

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty
          ? 'Field wajib diisi'
          : null;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_form.currentState!.validate()) return;

    final created = await auth.register(
      name: _name.text.trim(),
      pharmacyName: 'Apotek Sehat',
      email: _email.text.trim(),
      password: _password.text,
    );

    if (created && mounted) {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Daftar akun')),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: _form,
              child: Obx(
                () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppBrand(),
                    const SizedBox(height: 24),

                    const Text(
                      'Buat akun apotek',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Daftarkan akun untuk mengelola persediaan Apotek Sehat.',
                      style: TextStyle(
                        color: AppColors.muted,
                      ),
                    ),

                    const SizedBox(height: 24),

                    CustomTextfield(
                      controller: _name,
                      label: 'Nama lengkap',
                      icon: Icons.person_outline,
                      validator: _required,
                      enabled: !auth.busy.value,
                    ),

                    const SizedBox(height: 12),

                    CustomTextfield(
                      controller: _email,
                      label: 'Email',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      enabled: !auth.busy.value,
                      validator: (v) =>
                          v == null || !GetUtils.isEmail(v.trim())
                              ? 'Masukkan email yang valid'
                              : null,
                    ),

                    const SizedBox(height: 12),

                    CustomTextfield(
                      controller: _password,
                      label: 'Password',
                      icon: Icons.lock_outline,
                      obscureText: _hide,
                      enabled: !auth.busy.value,
                      validator: (v) =>
                          v == null || v.length < 6
                              ? 'Minimum 6 karakter'
                              : null,
                      suffixIcon: IconButton(
                        onPressed: () =>
                            setState(() => _hide = !_hide),
                        icon: Icon(
                          _hide
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    CustomTextfield(
                      controller: _confirm,
                      label: 'Konfirmasi password',
                      icon: Icons.lock_outline,
                      obscureText: _hideConfirm,
                      enabled: !auth.busy.value,
                      validator: (v) =>
                          v != _password.text
                              ? 'Password tidak sama'
                              : null,
                      suffixIcon: IconButton(
                        onPressed: () => setState(
                          () => _hideConfirm = !_hideConfirm,
                        ),
                        icon: Icon(
                          _hideConfirm
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),

                    if (auth.error.value.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        auth.error.value,
                        style: const TextStyle(
                          color: AppColors.error,
                        ),
                      ),
                    ],

                    const SizedBox(height: 22),

                    CustomButton(
                      label: 'Daftar',
                      loading: auth.busy.value,
                      onPressed: _submit,
                    ),

                    Center(
                      child: TextButton(
                        onPressed: auth.busy.value
                            ? null
                            : () {
                                auth.error.value = '';
                                Get.offAllNamed(AppRoutes.login);
                              },
                        child: const Text(
                          'Sudah punya akun? Masuk',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

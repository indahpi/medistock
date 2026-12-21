import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../routes/app_routes.dart';
import '../../themes/app_colors.dart';
import '../../widgets/app_brand.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final auth = Get.find<AuthController>();
  bool _hidePassword = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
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
                    const SizedBox(height: 40),
                    const Text(
                      'Selamat datang!',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Masuk untuk mengelola persediaan apotek.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 26),
                    CustomTextfield(
                      controller: _email,
                      label: 'Email',
                      hint: 'nama@email.com',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      enabled: !auth.busy.value,
                      validator: (v) => v == null || !GetUtils.isEmail(v.trim())
                          ? 'Masukkan email yang valid'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    CustomTextfield(
                      controller: _password,
                      label: 'Password',
                      icon: Icons.lock_outline,
                      obscureText: _hidePassword,
                      enabled: !auth.busy.value,
                      validator: (v) => v == null || v.isEmpty
                          ? 'Password wajib diisi'
                          : null,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _hidePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () =>
                            setState(() => _hidePassword = !_hidePassword),
                      ),
                    ),
                    if (auth.error.value.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        auth.error.value,
                        style: const TextStyle(color: AppColors.error),
                      ),
                    ],
                    const SizedBox(height: 24),
                    CustomButton(
                      label: 'Masuk',
                      loading: auth.busy.value,
                      onPressed: () {
                        FocusScope.of(context).unfocus();
                        if (_form.currentState!.validate()) {
                          auth.login(_email.text, _password.text);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: TextButton(
                        onPressed: auth.busy.value
                            ? null
                            : () {
                                auth.error.value = '';
                                Get.toNamed(AppRoutes.register);
                              },
                        child: const Text('Belum punya akun? Daftar'),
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
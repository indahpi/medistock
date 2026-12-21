import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/navigation_controller.dart';
import '../bindings/mutation_binding.dart';
import '../views/auth/auth_gate.dart';
import '../views/auth/register_page.dart';
import '../views/alert_page.dart';
import '../views/placeholder_page.dart';
import '../views/mutation_form_page.dart';
import '../views/mutation_history_page.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = <GetPage>[
    GetPage(name: AppRoutes.login, page: () => const AuthGate()),
    GetPage(name: AppRoutes.register, page: () => const RegisterPage()),
    GetPage(
      name: AppRoutes.main,
      page: () => const AuthGate(),
      middlewares: [_RequireSession()],
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const _TabEntry(0),
      middlewares: [_RequireSession()],
    ),
    GetPage(
      name: AppRoutes.medicines,
      page: () => const _TabEntry(1),
      middlewares: [_RequireSession()],
    ),
    GetPage(
      name: AppRoutes.history,
      page: () => const _TabEntry(3),
      middlewares: [_RequireSession()],
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const _TabEntry(4),
      middlewares: [_RequireSession()],
    ),
    GetPage(
      name: AppRoutes.alerts,
      page: () => const AlertPage(),
      middlewares: [_RequireSession()],
    ),
    // TODO Orang 2/3: ganti dengan halaman aktual beserta binding modul.
    GetPage(
      name: AppRoutes.medicineDetail,
      page: () => const PlaceholderPage(title: 'Detail obat', standalone: true),
      middlewares: [_RequireSession()],
    ),
    GetPage(
      name: AppRoutes.medicineForm,
      page: () => const PlaceholderPage(
        title: 'Form obat',
        standalone: true,
        message: 'Modul Orang 2: tambah dan edit obat.',
      ),
      middlewares: [_RequireSession()],
    ),
    GetPage(
      name: AppRoutes.scanner,
      page: () => const PlaceholderPage(
        title: 'Scan barcode',
        standalone: true,
        message: 'Modul Orang 2: scan barcode kamera.',
      ),
      middlewares: [_RequireSession()],
    ),
    GetPage(
      name: AppRoutes.mutation,
      page: () => PlaceholderPage(
        title: Get.arguments == 'out' ? 'Barang keluar' : 'Barang masuk',
        standalone: true,
        message: 'Modul Orang 3: form mutasi stok.',
      ),
      middlewares: [_RequireSession()],
    ),
    GetPage(
      name: AppRoutes.mutationForm,
      page: () => const MutationFormPage(),
      binding: MutationBinding(),
    ),
    GetPage(
      name: AppRoutes.mutationHistory,
      page: () => const MutationHistoryPage(),
      binding: MutationBinding(),
    ),
  ];
}

class _RequireSession extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthController>();
    if (auth.user.value == null || auth.profile.value?.isComplete != true) {
      return const RouteSettings(name: AppRoutes.login);
    }
    return null;
  }
}

class _TabEntry extends StatefulWidget {
  final int index;
  const _TabEntry(this.index);

  @override
  State<_TabEntry> createState() => _TabEntryState();
}

class _TabEntryState extends State<_TabEntry> {
  @override
  void initState() {
    super.initState();
    // Jangan ubah nilai reaktif saat widget sedang dibangun.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Get.find<NavigationController>().changeIndex(widget.index);
    });
  }

  @override
  Widget build(BuildContext context) => const AuthGate();
}

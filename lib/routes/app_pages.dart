
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/navigation_controller.dart';
import '../models/obat_model.dart';
import '../views/obat/obat_detail_view.dart';
import '../views/obat/obat_form_view.dart';
import '../views/obat/obat_scanner_view.dart';
import 'obat_routes.dart';
import '../views/auth/auth_gate.dart';
import '../views/auth/register_page.dart';
import '../views/alert_page.dart';
import '../views/mutation_form_page.dart';
import '../views/mutation_history_page.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = <GetPage>[
    GetPage(
      name: AppRoutes.login,
      page: () => const AuthGate(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterPage(),
    ),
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

    // Route modul Orang 2
    ...ObatRoutes.pages.map(
      (page) => page.copy(
        middlewares: [_RequireSession()],
      ),
    ),

    GetPage(
      name: AppRoutes.medicineDetail,
      page: () => ObatDetailView(
        obatId: Get.arguments is String
            ? Get.arguments as String
            : '',
      ),
      middlewares: [_RequireSession()],
    ),
    GetPage(
      name: AppRoutes.medicineForm,
      page: () => ObatFormView(
        obat: Get.arguments is ObatModel
            ? Get.arguments as ObatModel
            : null,
      ),
      middlewares: [_RequireSession()],
    ),

    // BARCODE SCANNER
    GetPage(
      name: AppRoutes.scanner,
      page: () => const ObatScannerView(),
      middlewares: [_RequireSession()],
    ),

    // Route modul mutasi
    GetPage(
      name: AppRoutes.mutation,
      page: () => MutationFormPage(
        initialType:
            Get.arguments == 'out' ? 'OUT' : 'IN',
      ),
      middlewares: [_RequireSession()],
    ),
    GetPage(
      name: AppRoutes.mutationForm,
      page: () => const MutationFormPage(),
      middlewares: [_RequireSession()],
    ),
    GetPage(
      name: AppRoutes.mutationHistory,
      page: () => const MutationHistoryPage(),
      middlewares: [_RequireSession()],
    ),
  ];
}

class _RequireSession extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    if (!Get.isRegistered<AuthController>()) {
      return const RouteSettings(
        name: AppRoutes.login,
      );
    }

    final auth = Get.find<AuthController>();

    if (auth.user.value == null ||
        auth.profile.value?.isComplete != true) {
      return const RouteSettings(
        name: AppRoutes.login,
      );
    }

    return null;
  }
}

class _TabEntry extends StatefulWidget {
  final int index;

  const _TabEntry(this.index);

  @override
  State<_TabEntry> createState() =>
      _TabEntryState();
}

class _TabEntryState extends State<_TabEntry> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Get.find<NavigationController>()
            .changeIndex(widget.index);
      }
    });
  }

  @override
  Widget build(BuildContext context) =>
      const AuthGate();
}

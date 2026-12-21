import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../services/dashboard_service.dart';
import '../services/local_database_service.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<DashboardService>(
      DashboardService(Get.find<LocalDatabaseService>()),
      permanent: true,
    );
    Get.put<DashboardController>(
      DashboardController(
        Get.find<DashboardService>(),
        Get.find<AuthController>(),
      ),
      permanent: true,
    );
  }
}
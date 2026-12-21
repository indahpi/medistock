import 'package:get/get.dart';
import '../controllers/navigation_controller.dart';
import '../services/local_database_service.dart';
import 'auth_binding.dart';
import 'dashboard_binding.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<NavigationController>(
      NavigationController(),
      permanent: true,
    );

    Get.put<LocalDatabaseService>(
      LocalDatabaseService(),
      permanent: true,
    );

    AuthBinding().dependencies();
    DashboardBinding().dependencies();
  }
}
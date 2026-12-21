import 'package:get/get.dart';
import '../controllers/mutation_controller.dart';
import '../services/mutation_service.dart';

class MutationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MutationService>(() => MutationService());
    Get.lazyPut<MutationController>(
      () => MutationController(Get.find<MutationService>()),
    );
  }
}
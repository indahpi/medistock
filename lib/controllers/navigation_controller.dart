import 'package:get/get.dart';

class NavigationController extends GetxController {
  final selectedIndex = 0.obs;

  void changeIndex(int index) {
    if (index >= 0 && index <= 4) {
      selectedIndex.value = index;
    }
  }

  void reset() {
    selectedIndex.value = 0;
  }
}
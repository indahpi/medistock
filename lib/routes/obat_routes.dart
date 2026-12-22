import 'package:get/get.dart';

import '../bindings/obat_binding.dart';
import '../views/obat/obat_list_view.dart';

class ObatRoutes {
  static const String daftarObat = '/obat';

  static final List<GetPage> pages = [
    GetPage(
      name: daftarObat,
      page: () => const ObatListView(),
      binding: ObatBinding(),
    ),
  ];
}
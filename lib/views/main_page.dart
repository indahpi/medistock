import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/dashboard_controller.dart';
import '../controllers/navigation_controller.dart';
import 'dashboard_page.dart';
import 'placeholder_page.dart';
import 'profile_page.dart';

class MainPage extends GetView<NavigationController> {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO Orang 2/3: ganti placeholder dengan halaman modul masing-masing.
    final screens = [
      const DashboardPage(),
      const PlaceholderPage(
        title: 'Daftar obat',
        message: 'Modul Orang 2: CRUD data obat.',
      ),
      const PlaceholderPage(
        title: 'Mutasi stok',
        message: 'Modul Orang 3: barang masuk dan keluar.',
      ),
      const PlaceholderPage(
        title: 'Riwayat',
        message: 'Modul Orang 3: riwayat mutasi.',
      ),
      const ProfilePage(),
    ];
    return Obx(
      () => Scaffold(
        body: SafeArea(
          child: IndexedStack(
            index: controller.selectedIndex.value,
            children: screens,
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: controller.selectedIndex.value,
          onDestinationSelected: (index) {
            controller.changeIndex(index);
            if (index == 0) Get.find<DashboardController>().refreshData();
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2),
              label: 'Obat',
            ),
            NavigationDestination(
              icon: Icon(Icons.swap_horiz),
              label: 'Mutasi',
            ),
            NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
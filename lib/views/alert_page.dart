import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/dashboard_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_widget.dart';
import 'dashboard_page.dart';

class AlertPage extends GetView<DashboardController> {
  const AlertPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Peringatan stok')),
    body: Obx(() {
      final data = controller.data.value;
      if (controller.loading.value && data == null) {
        return const LoadingWidget();
      }
      if (controller.error.value.isNotEmpty && data == null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                EmptyState(
                  message: controller.error.value,
                  icon: Icons.error_outline,
                ),
                TextButton(
                  onPressed: controller.refreshData,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        );
      }
      final items = data?.lowStock ?? [];
      return RefreshIndicator(
        onRefresh: controller.refreshData,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (data?.warning != null) Text(data!.warning!),
            if (items.isEmpty)
              const EmptyState(message: 'Tidak ada stok menipis.')
            else
              for (final item in items) StockWarningTile(medicine: item),
          ],
        ),
      );
    }),
  );
}
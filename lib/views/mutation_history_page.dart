import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/mutation_controller.dart';
import '../models/stock_mutation.dart';

class MutationHistoryPage extends StatelessWidget {
  const MutationHistoryPage({super.key});

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/$year $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MutationController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Mutasi Stok'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
            onPressed: () => controller.loadMutations(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Obx(
              () => SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'ALL', label: Text('Semua')),
                  ButtonSegment(value: 'IN', label: Text('Masuk')),
                  ButtonSegment(value: 'OUT', label: Text('Keluar')),
                ],
                selected: {controller.selectedFilter.value},
                onSelectionChanged: (selection) {
                  controller.setFilter(selection.first);
                },
              ),
            ),
          ),
          Obx(() {
            final warning = controller.historyWarning.value;
            if (warning.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(warning, textAlign: TextAlign.center),
            );
          }),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.mutations.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.errorMessage.value.isNotEmpty &&
                  controller.mutations.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, size: 48),
                        const SizedBox(height: 12),
                        Text(
                          controller.errorMessage.value,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => controller.loadMutations(),
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final items = controller.filteredMutations;
              if (items.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.inventory_2_outlined, size: 48),
                        const SizedBox(height: 12),
                        const Text('Belum ada riwayat mutasi stok.'),
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: () => controller.loadMutations(),
                          child: const Text('Segarkan Cache'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => controller.loadMutations(),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final StockMutation item = items[index];
                    final isIn = item.isStockIn;

                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isIn
                              ? Colors.green.withValues(alpha: 0.15)
                              : Colors.orange.withValues(alpha: 0.15),
                          child: Icon(
                            isIn ? Icons.south_west : Icons.north_east,
                            color: isIn ? Colors.green : Colors.orange,
                          ),
                        ),
                        title: Text(
                          item.medicineName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Kode: ${item.medicineId}'),
                            if (item.note != null && item.note!.isNotEmpty)
                              Text('Catatan: ${item.note}'),
                            Text(
                              _formatDate(item.createdAt),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        trailing: Text(
                          '${isIn ? '+' : '-'}${item.quantity}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: isIn ? Colors.green : Colors.orange,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/navigation_controller.dart';
import '../routes/app_routes.dart';
import '../themes/app_colors.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_widget.dart';

class DashboardPage extends GetView<DashboardController> {
  const DashboardPage({super.key});

  Future<void> _openAndRefresh(String route, {Object? arguments}) async {
    await Get.toNamed(route, arguments: arguments);
    await controller.refreshData();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final navigation = Get.find<NavigationController>();
    return Obx(() {
      final profile = auth.profile.value;
      final data = controller.data.value;
      final loading = controller.loading.value;
      final error = controller.error.value;

      return RefreshIndicator(
        onRefresh: controller.refreshData,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, ${profile?.name ?? 'Petugas'}!',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile?.pharmacyName ?? 'MediStock',
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Peringatan stok',
                  icon: const Icon(Icons.notifications_none),
                  onPressed: () => Get.toNamed(AppRoutes.alerts),
                ),
                IconButton(
                  tooltip: 'Perbarui data',
                  icon: const Icon(Icons.refresh),
                  onPressed: loading ? null : controller.refreshData,
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (data?.warning != null)
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warningBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  data!.warning!,
                  style: const TextStyle(color: AppColors.warningText),
                ),
              ),
            if (loading && data == null)
              const LoadingWidget()
            else if (error.isNotEmpty && data == null)
              Column(
                children: [
                  EmptyState(message: error, icon: Icons.error_outline),
                  TextButton(
                    onPressed: controller.refreshData,
                    child: const Text('Coba lagi'),
                  ),
                ],
              )
            else ...[
              if (loading) const LinearProgressIndicator(),
              if (error.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    error,
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      label: 'Jenis obat',
                      value: '${data?.medicines.length ?? 0}',
                      primary: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      label: 'Stok menipis',
                      value: '${data?.lowStock.length ?? 0}',
                      primary: false,
                    ),
                  ),
                ],
              ),
              if (data?.fromCache == true)
                const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text(
                    'Mode baca data lokal',
                    style: TextStyle(color: AppColors.muted),
                  ),
                ),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _ActionTile(
                    label: 'Barang masuk',
                    icon: Icons.south_west,
                    onTap: () =>
                        _openAndRefresh(AppRoutes.mutation, arguments: 'in'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ActionTile(
                    label: 'Barang keluar',
                    icon: Icons.north_east,
                    onTap: () =>
                        _openAndRefresh(AppRoutes.mutation, arguments: 'out'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _ActionTile(
                    label: 'Tambah obat',
                    icon: Icons.add,
                    onTap: () => _openAndRefresh(AppRoutes.medicineForm),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ActionTile(
                    label: 'Scan barcode',
                    icon: Icons.qr_code_scanner,
                    onTap: () => _openAndRefresh(AppRoutes.scanner),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Stok perlu perhatian',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(
                  onPressed: () => Get.toNamed(AppRoutes.alerts),
                  child: const Text('Lihat semua'),
                ),
              ],
            ),
            if (data != null) ...[
              if (data.lowStock.isEmpty)
                const EmptyState(message: 'Tidak ada obat dengan stok menipis.')
              else
                for (final m in data.lowStock.take(5))
                  StockWarningTile(medicine: m),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Mutasi terbaru',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(
                  onPressed: () => navigation.changeIndex(3),
                  child: const Text('Riwayat'),
                ),
              ],
            ),
            if (data != null) ...[
              if (data.recentMutations.isEmpty)
                const EmptyState(
                  message: 'Belum ada riwayat mutasi.',
                  icon: Icons.history,
                )
              else
                for (final m in data.recentMutations)
                  _MutationTile(mutation: m),
            ],
            if (data == null && !loading && error.isEmpty)
              const EmptyState(message: 'Belum ada data persediaan.'),
          ],
        ),
      );
    });
  }
}

class _MetricCard extends StatelessWidget {
  final String label, value;
  final bool primary;
  const _MetricCard({
    required this.label,
    required this.value,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: primary ? AppColors.primary : AppColors.warningBackground,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: primary ? Colors.white : AppColors.warningText,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: primary ? Colors.white : AppColors.warningText,
          ),
        ),
      ],
    ),
  );
}

class _ActionTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _ActionTile({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class StockWarningTile extends StatelessWidget {
  final Map<String, Object?> medicine;
  const StockWarningTile({super.key, required this.medicine});

  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      leading: const CircleAvatar(
        backgroundColor: AppColors.secondary,
        child: Icon(Icons.medication_outlined, color: AppColors.primary),
      ),
      onTap: () =>
          Get.toNamed(AppRoutes.medicineDetail, arguments: medicine['id']),
      title: Text('${medicine['name']}'),
      subtitle: Text('Minimum ${medicine['minimumStock']} ${medicine['unit']}'),
      trailing: Text(
        '${medicine['stock']} ${medicine['unit']}',
        style: const TextStyle(
          color: AppColors.warningText,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  );
}

class _MutationTile extends StatelessWidget {
  final Map<String, Object?> mutation;
  const _MutationTile({required this.mutation});

  @override
  Widget build(BuildContext context) {
    final type = mutation['type']?.toString().toLowerCase();
    final isIn = type == 'in' || type == 'masuk';
    final date = DateTime.fromMillisecondsSinceEpoch(mutation['date'] as int);
    final formatted =
        '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          isIn ? Icons.south_west : Icons.north_east,
          color: isIn ? AppColors.primary : AppColors.warningText,
        ),
        title: Text('${mutation['medicineName']}'),
        subtitle: Text(formatted),
        trailing: Text(
          '${isIn ? '+' : '−'}${mutation['quantity']}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
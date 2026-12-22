import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/mutation_controller.dart';

class MutationFormPage extends StatefulWidget {
  final String? initialType;
  const MutationFormPage({super.key, this.initialType});

  @override
  State<MutationFormPage> createState() => _MutationFormPageState();
}

class _MutationFormPageState extends State<MutationFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _qtyController = TextEditingController();
  final _noteController = TextEditingController();
  String _selectedType = 'IN';

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType == 'OUT' ? 'OUT' : 'IN';
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit(MutationController controller) async {
    if (!_formKey.currentState!.validate()) return;

    final qty = int.parse(_qtyController.text.trim());
    final result = await controller.submitMutation(
      type: _selectedType,
      quantity: qty,
      note: _noteController.text,
    );

    if (!mounted) return;

    Get.snackbar(
      result.success ? 'Berhasil' : 'Gagal',
      result.message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: !result.success
          ? Colors.red.shade100
          : result.isLowStock
          ? Colors.amber.shade100
          : Colors.green.shade100,
    );

    if (result.success) {
      _qtyController.clear();
      _noteController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MutationController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Form Mutasi Stok')),
      body: Obx(() {
        final meds = controller.medicines;
        final selected = controller.selectedMedicine.value;

        return Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (controller.isMedicineLoading.value)
                const Center(child: CircularProgressIndicator())
              else if (controller.medicineError.value.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(controller.medicineError.value),
                        TextButton(
                          onPressed: controller.retryMedicines,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              else if (meds.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Belum ada data obat. Tambahkan obat melalui menu Obat terlebih dahulu.',
                    ),
                  ),
                )
              else
                DropdownButtonFormField<String>(
                  key: ValueKey(selected?.id),
                  isExpanded: true,
                  initialValue: selected?.id,
                  decoration: const InputDecoration(
                    labelText: 'Pilih Obat',
                    border: OutlineInputBorder(),
                  ),
                  items: meds
                      .map(
                        (m) => DropdownMenuItem<String>(
                          value: m.id,
                          child: Text(
                            m.satuan.isEmpty
                                ? '${m.nama} (Stok: ${m.stok})'
                                : '${m.nama} (Stok: ${m.stok} ${m.satuan})',
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: controller.selectMedicineById,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Wajib pilih obat' : null,
                ),
              const SizedBox(height: 12),
              if (selected != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Nama: ${selected.nama}'),
                        Text(
                          'Kategori: ${selected.kategori.isEmpty ? '-' : selected.kategori}',
                        ),
                        Text(
                          'Stok Saat Ini: ${selected.stok} ${selected.satuan}'
                              .trim(),
                        ),
                        Text(
                          'Batas Minimum: ${selected.stokMinimum} ${selected.satuan}'
                              .trim(),
                        ),
                        if (selected.barcode != null &&
                            selected.barcode!.isNotEmpty)
                          Text('Barcode: ${selected.barcode}'),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'IN', label: Text('Barang Masuk')),
                  ButtonSegment(value: 'OUT', label: Text('Barang Keluar')),
                ],
                selected: {_selectedType},
                onSelectionChanged: (val) {
                  setState(() => _selectedType = val.first);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _qtyController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  if (n == null || n <= 0) return 'Masukkan jumlah > 0';
                  if (_selectedType == 'OUT' &&
                      selected != null &&
                      n > selected.stok) {
                    return 'Melebihi stok tersedia (${selected.stok})';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed:
                    controller.isSubmitting.value ||
                        controller.isLoading.value ||
                        controller.isMedicineLoading.value ||
                        controller.medicineError.value.isNotEmpty ||
                        selected == null
                    ? null
                    : () => _handleSubmit(controller),
                child: controller.isSubmitting.value
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Simpan Mutasi'),
              ),
            ],
          ),
        );
      }),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/mutation_controller.dart';

class MutationFormPage extends StatefulWidget {
  final String? initialMedicineId;
  final String? initialMedicineName;
  final int initialCurrentStock;
  final int initialMinimumStock;
  final String initialType;

  const MutationFormPage({
    super.key,
    this.initialMedicineId,
    this.initialMedicineName,
    this.initialCurrentStock = 0,
    this.initialMinimumStock = 5,
    this.initialType = 'IN',
  });

  @override
  State<MutationFormPage> createState() => _MutationFormPageState();
}

class _MutationFormPageState extends State<MutationFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _medicineIdController;
  late final TextEditingController _medicineNameController;
  late final TextEditingController _currentStockController;
  late final TextEditingController _minimumStockController;
  late final TextEditingController _quantityController;
  late final TextEditingController _noteController;

  late String _selectedType;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType == 'OUT' ? 'OUT' : 'IN';
    _medicineIdController = TextEditingController(
      text: widget.initialMedicineId ?? 'MED-001',
    );
    _medicineNameController = TextEditingController(
      text: widget.initialMedicineName ?? '',
    );
    _currentStockController = TextEditingController(
      text: widget.initialCurrentStock.toString(),
    );
    _minimumStockController = TextEditingController(
      text: widget.initialMinimumStock.toString(),
    );
    _quantityController = TextEditingController();
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _medicineIdController.dispose();
    _medicineNameController.dispose();
    _currentStockController.dispose();
    _minimumStockController.dispose();
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit(MutationController controller) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final medicineId = _medicineIdController.text.trim();
    final medicineName = _medicineNameController.text.trim();
    final currentStock = int.parse(_currentStockController.text.trim());
    final minimumStock = int.parse(_minimumStockController.text.trim());
    final quantity = int.parse(_quantityController.text.trim());
    final note = _noteController.text.trim();

    final ok = await controller.submitMutation(
      medicineId: medicineId,
      medicineName: medicineName,
      type: _selectedType,
      quantity: quantity,
      currentStock: currentStock,
      minimumStock: minimumStock,
      note: note.isEmpty ? null : note,
      onLowStockAlert: (name, stock) {
        Get.snackbar(
          'Peringatan Stok Minimum',
          'Stok $name tinggal $stock unit (batas minimum: $minimumStock).',
          snackPosition: SnackPosition.TOP,
        );
      },
    );

    if (!mounted) return;

    if (!ok) {
      Get.snackbar(
        'Transaksi Ditolak',
        controller.errorMessage.value.isEmpty
            ? 'Periksa kembali jumlah mutasi.'
            : controller.errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final nextStock = _selectedType == 'IN'
        ? currentStock + quantity
        : currentStock - quantity;
    _currentStockController.text = nextStock.toString();
    _quantityController.clear();
    _noteController.clear();

    Get.snackbar(
      'Berhasil',
      _selectedType == 'IN'
          ? 'Barang masuk tersimpan ke cache lokal.'
          : 'Barang keluar tersimpan ke cache lokal.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MutationController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mutasi Stok Obat'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'IN',
                    label: Text('Barang Masuk'),
                    icon: Icon(Icons.add_circle_outline),
                  ),
                  ButtonSegment(
                    value: 'OUT',
                    label: Text('Barang Keluar'),
                    icon: Icon(Icons.remove_circle_outline),
                  ),
                ],
                selected: {_selectedType},
                onSelectionChanged: (selection) {
                  setState(() {
                    _selectedType = selection.first;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _medicineIdController,
                decoration: const InputDecoration(
                  labelText: 'Kode / ID Obat',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'ID obat wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _medicineNameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Obat',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama obat wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _currentStockController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Stok Saat Ini',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final parsed = int.tryParse((value ?? '').trim());
                        if (parsed == null || parsed < 0) {
                          return 'Stok >= 0';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _minimumStockController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Stok Minimum',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final parsed = int.tryParse((value ?? '').trim());
                        if (parsed == null || parsed < 0) {
                          return 'Min >= 0';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: _selectedType == 'IN'
                      ? 'Jumlah Barang Masuk'
                      : 'Jumlah Barang Keluar',
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  final parsed = int.tryParse((value ?? '').trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Masukkan angka lebih dari 0';
                  }
                  if (_selectedType == 'OUT') {
                    final currentStock =
                        int.tryParse(_currentStockController.text.trim()) ?? 0;
                    if (parsed > currentStock) {
                      return 'Melebihi stok tersedia ($currentStock)';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  hintText: 'Contoh: Restock PBF / Resep dokter',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              Obx(
                () => ElevatedButton(
                  onPressed: controller.isLoading.value
                      ? null
                      : () => _handleSubmit(controller),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: controller.isLoading.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          _selectedType == 'IN'
                              ? 'Simpan Barang Masuk'
                              : 'Simpan Barang Keluar',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
import 'dart:async';

import 'package:get/get.dart';

import '../models/stock_mutation.dart';
import '../services/mutation_service.dart';
import '../services/notification_service.dart';

class MutationController extends GetxController {
  final MutationService _service;

  MutationController(this._service);

  final medicines = <MedicineOption>[].obs;
  final selectedMedicine = Rxn<MedicineOption>();
  final mutations = <StockMutation>[].obs;
  final selectedFilter = 'ALL'.obs;
  final isLoading = false.obs;
  final isSubmitting = false.obs;
  final errorMessage = ''.obs;

  StreamSubscription<List<MedicineOption>>? _medicineSub;

  List<StockMutation> get filteredMutations {
    if (selectedFilter.value == 'ALL') return mutations;
    return mutations.where((m) => m.type == selectedFilter.value).toList();
  }

  @override
  void onInit() {
    super.onInit();
    _bindMedicines();
    loadMutations();
  }

  void _bindMedicines() {
    _medicineSub?.cancel();
    _medicineSub = _service.watchMedicines().listen(
      (list) {
        medicines.assignAll(list);
        if (list.isEmpty) {
          selectedMedicine.value = null;
          return;
        }
        final currentId = selectedMedicine.value?.id;
        final updated = currentId == null
            ? list.first
            : list.firstWhereOrNull((m) => m.id == currentId) ?? list.first;
        selectedMedicine.value = updated;
      },
      onError: (e) {
        errorMessage.value = 'Gagal memuat daftar obat: $e';
      },
    );
  }

  void selectMedicineById(String? id) {
    if (id == null) return;
    selectedMedicine.value = medicines.firstWhereOrNull((m) => m.id == id);
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  Future<void> loadMutations() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final cached = await _service.getCachedMutations();
      if (cached.isNotEmpty) {
        mutations.assignAll(cached);
      }
      final remote = await _service.fetchRemoteMutations();
      mutations.assignAll(remote);
    } catch (e) {
      if (mutations.isEmpty) {
        errorMessage.value = 'Gagal memuat riwayat mutasi: $e';
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<MutationResult> submitMutation({
    required String type,
    required int quantity,
    String? note,
  }) async {
    final med = selectedMedicine.value;
    if (med == null) {
      return const MutationResult(
        success: false,
        message: 'Pilih obat terlebih dahulu.',
      );
    }

    isSubmitting.value = true;
    errorMessage.value = '';
    try {
      final result = await _service.processMutationTransactional(
        medicineId: med.id,
        type: type,
        quantity: quantity,
        note: note,
      );

      if (result.success && result.mutation != null) {
        mutations.removeWhere((item) => item.id == result.mutation!.id);
        mutations.insert(0, result.mutation!);
        if (result.isLowStock) {
          await NotificationService.instance.showLowStockAlert(
            medicineName: med.nama,
            currentStock: result.updatedStock,
            minStock: med.stokMinimum,
          );
        }
      } else if (!result.success) {
        errorMessage.value = result.message;
      }
      return result;
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    _medicineSub?.cancel();
    super.onClose();
  }
}

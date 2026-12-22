import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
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
  final isMedicineLoading = true.obs;
  final medicineError = ''.obs;
  final historyWarning = ''.obs;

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
    isMedicineLoading.value = true;
    medicineError.value = '';
    _medicineSub = _service.watchMedicines().listen(
      (list) {
        if (isClosed) return;
        final currentId = selectedMedicine.value?.id;
        medicineError.value = '';
        isMedicineLoading.value = false;
        medicines.assignAll(list);
        if (list.isEmpty) {
          selectedMedicine.value = null;
          return;
        }
        final updated = currentId == null
            ? list.first
            : list.firstWhereOrNull((m) => m.id == currentId) ?? list.first;
        selectedMedicine.value = updated;
      },
      onError: (Object e) {
        if (isClosed) return;
        medicines.clear();
        selectedMedicine.value = null;
        isMedicineLoading.value = false;
        medicineError.value = 'Gagal memuat daftar obat: $e';
      },
    );
  }

  void retryMedicines() => _bindMedicines();

  void selectMedicineById(String? id) {
    if (id == null) return;
    selectedMedicine.value = medicines.firstWhereOrNull((m) => m.id == id);
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  Future<void> loadMutations() async {
    if (isClosed || isLoading.value || isSubmitting.value) return;
    isLoading.value = true;
    errorMessage.value = '';
    historyWarning.value = '';
    try {
      final remote = await _service.fetchRemoteMutations();
      if (!isClosed) mutations.assignAll(remote);
    } catch (e) {
      if (isClosed) return;
      final offline =
          e is TimeoutException ||
          (e is FirebaseException &&
              const [
                'unavailable',
                'deadline-exceeded',
                'network-request-failed',
              ].contains(e.code));
      if (offline) {
        // Tampilkan cache akun aktif hanya jika server tidak dapat dijangkau.
        try {
          final cached = await _service.getCachedMutations();
          if (isClosed) return;
          if (cached.isNotEmpty) mutations.assignAll(cached);
        } catch (error, stack) {
          developer.log(
            'Cache riwayat tidak dapat dibaca.',
            error: error,
            stackTrace: stack,
          );
        }
        if (isClosed) return;
        if (mutations.isNotEmpty) {
          historyWarning.value =
              'Offline: menampilkan data terakhir yang tersimpan.';
        } else {
          errorMessage.value =
              'Tidak ada koneksi dan riwayat offline belum tersedia.';
        }
      } else {
        // Terutama jika rules menolak akses, jangan tampilkan cache.
        mutations.clear();
        errorMessage.value = 'Gagal memuat riwayat mutasi: $e';
      }
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }

  Future<MutationResult> submitMutation({
    required String type,
    required int quantity,
    String? note,
  }) async {
    if (isClosed || isSubmitting.value || isLoading.value) {
      return const MutationResult(
        success: false,
        message: 'Sedang memuat atau menyimpan data. Silakan tunggu.',
      );
    }
    final med = selectedMedicine.value;
    if (med == null) {
      return const MutationResult(
        success: false,
        message: 'Pilih obat terlebih dahulu.',
      );
    }

    isSubmitting.value = true;
    try {
      final result = await _service.processMutationTransactional(
        medicineId: med.id,
        type: type,
        quantity: quantity,
        note: note,
      );

      if (isClosed) return result;
      if (result.success && result.mutation != null) {
        mutations.removeWhere((item) => item.id == result.mutation!.id);
        mutations.insert(0, result.mutation!);
        if (result.isLowStock) {
          try {
            await NotificationService.instance.showLowStockAlert(
              medicineName: med.nama,
              currentStock: result.updatedStock,
              minStock: med.stokMinimum,
            );
          } catch (error, stack) {
            developer.log(
              'Notifikasi stok menipis gagal.',
              error: error,
              stackTrace: stack,
            );
            return MutationResult(
              success: true,
              message: '${result.message} Notifikasi lokal gagal ditampilkan.',
              updatedStock: result.updatedStock,
              isLowStock: result.isLowStock,
              mutation: result.mutation,
            );
          }
        }
      }
      return result;
    } finally {
      if (!isClosed) isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    _medicineSub?.cancel();
    super.onClose();
  }
}
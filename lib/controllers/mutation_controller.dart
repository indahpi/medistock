import 'package:get/get.dart';
import '../models/stock_mutation.dart';
import '../services/mutation_service.dart';

class MutationController extends GetxController {
  final MutationService _service;

  MutationController(this._service);

  final mutations = <StockMutation>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final selectedFilter = 'ALL'.obs;

  List<StockMutation> get filteredMutations {
    if (selectedFilter.value == 'ALL') return mutations;
    return mutations.where((m) => m.type == selectedFilter.value).toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadMutations();
  }

  Future<void> loadMutations({String? medicineId}) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final data = await _service.getCachedMutations(medicineId: medicineId);
      mutations.assignAll(data);
    } catch (e) {
      errorMessage.value = 'Gagal memuat riwayat mutasi: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  Future<bool> submitMutation({
    required String medicineId,
    required String medicineName,
    required String type,
    required int quantity,
    required int currentStock,
    required int minimumStock,
    String? note,
    void Function(String medicineName, int currentStock)? onLowStockAlert,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result = await _service.processMutation(
        medicineId: medicineId,
        medicineName: medicineName,
        type: type,
        quantity: quantity,
        currentStock: currentStock,
        minimumStock: minimumStock,
        note: note,
      );

      if (!result.success) {
        errorMessage.value = result.message;
        return false;
      }

      if (result.mutation != null) {
        mutations.insert(0, result.mutation!);
      }

      if (result.isLowStock && onLowStockAlert != null) {
        onLowStockAlert(medicineName, result.updatedStock);
      }

      return true;
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan transaksi: $e';
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
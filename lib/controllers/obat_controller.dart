
import 'dart:async';

import 'package:get/get.dart';

import '../models/obat_model.dart';
import '../services/obat_service.dart';

class ObatController extends GetxController {
  final ObatService _service = ObatService();

  final String uid;

  ObatController({required this.uid});

  final RxList<ObatModel> daftarObat = <ObatModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxString errorMessage = ''.obs;

  final RxString keyword = ''.obs;
  final RxString kategoriTerpilih = 'Semua'.obs;

  StreamSubscription<List<ObatModel>>? _subscription;

  @override
  void onInit() {
    super.onInit();
    dengarkanDaftarObat();
  }

  // Mengambil data obat secara realtime
  void dengarkanDaftarObat() {
    _subscription?.cancel();

    isLoading.value = true;
    errorMessage.value = '';

    _subscription = _service.getDaftarObat(uid).listen(
      (data) {
        daftarObat.assignAll(data);
        errorMessage.value = '';
        isLoading.value = false;
      },
      onError: (error) {
        errorMessage.value = 'Gagal memuat data obat.';
        isLoading.value = false;
      },
    );
  }

  // Pencarian dan filter obat
  List<ObatModel> get obatTersaring {
    return daftarObat.where((obat) {
      final kataKunci = keyword.value.trim().toLowerCase();

      final cocokNama =
          obat.nama.toLowerCase().contains(kataKunci) ||
          obat.barcode.contains(kataKunci);

      final cocokKategori =
          kategoriTerpilih.value == 'Semua' ||
          obat.kategori == kategoriTerpilih.value;

      return cocokNama && cocokKategori;
    }).toList();
  }

  // Mengambil daftar kategori
  List<String> get daftarKategori {
    final kategori = daftarObat
        .map((obat) => obat.kategori)
        .where((item) => item.isNotEmpty && item != 'Semua')
        .toSet()
        .toList();

    return ['Semua', ...kategori];
  }

  // Menambah obat
  Future<bool> tambahObat(ObatModel obat) async {
    if (isSaving.value) return false;

    try {
      isSaving.value = true;

      await _service.tambahObat(uid, obat);

      Get.snackbar(
        'Berhasil',
        'Obat berhasil ditambahkan.',
      );

      return true;
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Obat gagal ditambahkan.',
      );

      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // Mengedit obat
  Future<bool> updateObat(ObatModel obat) async {
    if (isSaving.value) return false;

    try {
      isSaving.value = true;

      await _service.updateObat(uid, obat);

      Get.snackbar(
        'Berhasil',
        'Data obat berhasil diperbarui.',
      );

      return true;
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Data obat gagal diperbarui.',
      );

      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // Menghapus obat
  Future<bool> hapusObat(String id) async {
    if (isSaving.value) return false;

    try {
      isSaving.value = true;

      await _service.hapusObat(uid, id);

      Get.snackbar(
        'Berhasil',
        'Obat berhasil dihapus.',
      );

      return true;
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Obat gagal dihapus.',
      );

      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // Mengubah kata kunci pencarian
  void cariObat(String value) {
    keyword.value = value;
  }

  // Mengubah filter kategori
  void filterKategori(String kategori) {
    kategoriTerpilih.value = kategori;
  }

  // Mencari obat berdasarkan hasil scan barcode
  Future<ObatModel?> cariBarcode(String barcode) async {
    final kode = barcode.trim();

    if (kode.isEmpty) {
      return null;
    }

    return await _service.cariBarcode(uid, kode);
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}


import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../controllers/obat_controller.dart';
import '../../models/obat_model.dart';
import '../../routes/app_routes.dart';
import 'obat_detail_view.dart';
import 'obat_form_view.dart';

class ObatListView extends GetView<ObatController> {
  const ObatListView({super.key});

  static const Color primaryColor = Color(0xFF167D55);
  static const Color backgroundColor = Color(0xFFF6F8F7);
  static const Color textColor = Color(0xFF1F2937);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      // APP BAR
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: primaryColor,
        elevation: 0,
        title: Text(
          'MediStock',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Scan Barcode',
            onPressed: () {
              Get.toNamed(AppRoutes.scanner);
            },
            icon: const Icon(
              Icons.qr_code_scanner,
              color: primaryColor,
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 20),
            child: Icon(Icons.medication_outlined),
          ),
        ],
      ),

      // ISI HALAMAN
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // JUDUL
              Text(
                'Daftar Obat',
                style: GoogleFonts.poppins(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                'Kelola persediaan obat apotek Anda.',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 20),

              // RINGKASAN STOK
              Obx(() {
                final total = controller.daftarObat.length;

                final stokMenipis = controller.daftarObat
                    .where(
                      (obat) =>
                          obat.stok <= obat.stokMinimum,
                    )
                    .length;

                return Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        title: 'Total Obat',
                        value: total.toString(),
                        icon: Icons.inventory_2_outlined,
                        color: primaryColor,
                        background: const Color(0xFFE8F5EE),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: _summaryCard(
                        title: 'Perlu Restok',
                        value: stokMenipis.toString(),
                        icon: Icons.warning_amber_rounded,
                        color: const Color(0xFFB45309),
                        background: const Color(0xFFFFF1DF),
                      ),
                    ),
                  ],
                );
              }),

              const SizedBox(height: 20),

              // SEARCH BAR DAN BARCODE SCANNER
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: controller.cariObat,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Cari nama atau barcode...',
                        hintStyle: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: primaryColor,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding:
                            const EdgeInsets.all(14),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // TOMBOL BARCODE SCANNER
                  SizedBox(
                    width: 52,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Get.toNamed(AppRoutes.scanner);
                      },
                      child: const Icon(
                        Icons.qr_code_scanner,
                        size: 25,
                        semanticLabel: 'Scan Barcode',
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // FILTER KATEGORI
              Obx(() {
                final kategori = controller.daftarKategori;
                final pilihan =
                    controller.kategoriTerpilih.value;

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: kategori.contains(pilihan)
                          ? pilihan
                          : 'Semua',
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: primaryColor,
                      ),
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: textColor,
                      ),
                      items: kategori.map((item) {
                        return DropdownMenuItem<String>(
                          value: item,
                          child: Text(
                            item == 'Semua'
                                ? 'Semua Kategori'
                                : item,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          controller.filterKategori(value);
                        }
                      },
                    ),
                  ),
                );
              }),

              const SizedBox(height: 20),

              // JUDUL DAFTAR
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Persediaan Obat',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  Obx(
                    () => Text(
                      '${controller.obatTersaring.length} produk',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // DAFTAR OBAT
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: primaryColor,
                      ),
                    );
                  }

                  // TAMPILAN ERROR
                  if (controller.errorMessage.value.isNotEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Colors.red,
                          ),

                          const SizedBox(height: 12),

                          Text(
                            controller.errorMessage.value,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                            ),
                          ),

                          TextButton(
                            onPressed:
                                controller.dengarkanDaftarObat,
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    );
                  }

                  final daftar = controller.obatTersaring;

                  // TAMPILAN DATA KOSONG
                  if (daftar.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),

                          const SizedBox(height: 12),

                          Text(
                            controller.daftarObat.isEmpty
                                ? 'Belum ada data obat'
                                : 'Obat tidak ditemukan',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            controller.daftarObat.isEmpty
                                ? 'Tambahkan obat pertama Anda.'
                                : 'Coba kata kunci atau kategori lain.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  // MENAMPILKAN LIST OBAT
                  return ListView.builder(
                    padding: const EdgeInsets.only(
                      bottom: 90,
                    ),
                    itemCount: daftar.length,
                    itemBuilder: (context, index) {
                      return _obatCard(daftar[index]);
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),

      // TOMBOL TAMBAH OBAT
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        onPressed: () {
          Get.to(() => const ObatFormView());
        },
        icon: const Icon(Icons.add),
        label: Text(
          'Tambah Obat',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // WIDGET KARTU RINGKASAN
  Widget _summaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),

          const SizedBox(height: 10),

          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),

          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET KARTU OBAT
  Widget _obatCard(ObatModel obat) {
    final bool stokHabis = obat.stok == 0;
    final bool stokMenipis =
        obat.stok <= obat.stokMinimum;

    final String status = stokHabis
        ? 'Stok Habis'
        : stokMenipis
            ? 'Stok Menipis'
            : 'Stok Aman';

    final Color statusColor = stokHabis
        ? const Color(0xFFDC2626)
        : stokMenipis
            ? const Color(0xFFA16207)
            : primaryColor;

    final Color statusBackground = stokHabis
        ? const Color(0xFFFEE2E2)
        : stokMenipis
            ? const Color(0xFFFFF3D6)
            : const Color(0xFFE8F5EE);

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Get.to(
            () => ObatDetailView(obatId: obat.id),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5EE),
                      borderRadius:
                          BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.medication_outlined,
                      color: primaryColor,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          obat.nama,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),

                        Text(
                          obat.kategori,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Icon(
                    Icons.chevron_right,
                    color: Colors.grey,
                  ),
                ],
              ),

              const SizedBox(height: 10),

              const Divider(
                color: Color(0xFFEEEEEE),
              ),

              const SizedBox(height: 8),

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stok tersedia',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: Colors.grey,
                        ),
                      ),

                      Text(
                        '${obat.stok} ${obat.satuan}',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusBackground,
                      borderRadius:
                          BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

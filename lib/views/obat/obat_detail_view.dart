import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../controllers/obat_controller.dart';
import '../../models/obat_model.dart';
import 'obat_form_view.dart';

class ObatDetailView extends GetView<ObatController> {
  final String obatId;

  const ObatDetailView({super.key, required this.obatId});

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
        centerTitle: true,
        title: Text(
          'Detail Obat',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),

      // ISI HALAMAN
      body: Obx(() {
        final daftar = controller.daftarObat;

        final index = daftar.indexWhere((item) => item.id == obatId);

        if (controller.isLoading.value && index == -1) {
          return const Center(
            child: CircularProgressIndicator(color: primaryColor),
          );
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(child: Text(controller.errorMessage.value));
        }

        if (index == -1) {
          return const Center(child: Text('Data obat tidak ditemukan.'));
        }

        final obat = daftar[index];

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER OBAT
                _headerObat(obat),

                const SizedBox(height: 16),

                // RINGKASAN STOK
                Row(
                  children: [
                    Expanded(
                      child: _stockCard(
                        title: 'Stok Tersedia',
                        value: obat.stok.toString(),
                        satuan: obat.satuan,
                        icon: Icons.inventory_2_outlined,
                        color: primaryColor,
                        background: const Color(0xFFE8F5EE),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _stockCard(
                        title: 'Stok Minimum',
                        value: obat.stokMinimum.toString(),
                        satuan: obat.satuan,
                        icon: Icons.warning_amber_rounded,
                        color: const Color(0xFFB45309),
                        background: const Color(0xFFFFF1DF),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // INFORMASI OBAT
                _sectionTitle('Informasi Obat'),

                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _infoRow(
                        icon: Icons.payments_outlined,
                        label: 'Harga',
                        value: _formatHarga(obat.harga),
                      ),
                      const Divider(height: 24),

                      _infoRow(
                        icon: Icons.qr_code_2,
                        label: 'Barcode',
                        value: obat.barcode.isEmpty ? '-' : obat.barcode,
                      ),
                      const Divider(height: 24),

                      _infoRow(
                        icon: Icons.layers_outlined,
                        label: 'Satuan',
                        value: obat.satuan,
                      ),
                      const Divider(height: 24),

                      _infoRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Tanggal Kedaluwarsa',
                        value: _formatTanggal(obat.tanggalKadaluarsa),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // DESKRIPSI
                _sectionTitle('Deskripsi'),

                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    obat.deskripsi.isEmpty
                        ? 'Belum ada deskripsi obat.'
                        : obat.deskripsi,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      height: 1.6,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // TOMBOL EDIT
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: controller.isSaving.value
                        ? null
                        : () {
                            Get.to(() => ObatFormView(obat: obat));
                          },
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(
                      'Edit Obat',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // TOMBOL HAPUS
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: controller.isSaving.value
                        ? null
                        : () => _konfirmasiHapus(context, obat),
                    icon: controller.isSaving.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.delete_outline),
                    label: Text(
                      controller.isSaving.value ? 'Memproses...' : 'Hapus Obat',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      }),
    );
  }

  // HEADER INFORMASI OBAT
  Widget _headerObat(ObatModel obat) {
    final stokHabis = obat.stok == 0;
    final stokMenipis = obat.stok <= obat.stokMinimum;

    final status = stokHabis
        ? 'Stok Habis'
        : stokMenipis
        ? 'Stok Menipis'
        : 'Stok Aman';

    final statusColor = stokHabis
        ? Colors.red
        : stokMenipis
        ? const Color(0xFFA16207)
        : primaryColor;

    final statusBackground = stokHabis
        ? const Color(0xFFFEE2E2)
        : stokMenipis
        ? const Color(0xFFFFF3D6)
        : const Color(0xFFE8F5EE);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5EE),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(
              Icons.medication_outlined,
              size: 44,
              color: primaryColor,
            ),
          ),

          const SizedBox(height: 16),

          Text(
            obat.nama,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            obat.kategori,
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: statusBackground,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: statusColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // KARTU RINGKASAN STOK
  Widget _stockCard({
    required String title,
    required String value,
    required String satuan,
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
          Icon(icon, color: color),

          const SizedBox(height: 10),

          Text(title, style: GoogleFonts.poppins(fontSize: 11, color: color)),

          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),

          Text(satuan, style: GoogleFonts.poppins(fontSize: 12, color: color)),
        ],
      ),
    );
  }

  // BARIS INFORMASI OBAT
  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5EE),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: primaryColor, size: 21),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey),
              ),

              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // JUDUL SECTION
  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
    );
  }

  // FORMAT HARGA RUPIAH
  String _formatHarga(double harga) {
    final angka = harga.toStringAsFixed(0);

    final hasil = angka.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $hasil';
  }

  // FORMAT TANGGAL
  String _formatTanggal(DateTime? tanggal) {
    if (tanggal == null) return 'Belum ditentukan';

    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${tanggal.day} '
        '${bulan[tanggal.month - 1]} '
        '${tanggal.year}';
  }

  // DIALOG KONFIRMASI HAPUS
  Future<void> _konfirmasiHapus(BuildContext context, ObatModel obat) async {
    final konfirmasi = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Hapus Obat?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus '
          '${obat.nama}? Data yang dihapus tidak '
          'dapat dikembalikan.',
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Get.back(result: true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    final berhasil = await controller.hapusObat(obat.id);

    if (berhasil && context.mounted) {
      Navigator.of(context).pop();
    }
  }
}

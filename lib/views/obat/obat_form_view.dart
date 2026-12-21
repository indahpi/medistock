import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../controllers/obat_controller.dart';
import '../../models/obat_model.dart';

class ObatFormView extends StatefulWidget {
  final ObatModel? obat;

  const ObatFormView({
    super.key,
    this.obat,
  });

  @override
  State<ObatFormView> createState() => _ObatFormViewState();
}

class _ObatFormViewState extends State<ObatFormView> {
  static const Color primaryColor = Color(0xFF167D55);
  static const Color backgroundColor = Color(0xFFF6F8F7);
  static const Color textColor = Color(0xFF1F2937);

  final ObatController controller = Get.find<ObatController>();

  final _formKey = GlobalKey<FormState>();

  // CONTROLLER INPUT
  final _namaController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _kategoriController = TextEditingController();
  final _satuanController = TextEditingController();
  final _hargaController = TextEditingController();
  final _stokController = TextEditingController();
  final _stokMinimumController = TextEditingController();
  final _deskripsiController = TextEditingController();

  DateTime? _tanggalKadaluarsa;

  bool get isEdit => widget.obat != null;

  // MENGISI DATA AWAL JIKA MODE EDIT
  @override
  void initState() {
    super.initState();

    final obat = widget.obat;

    if (obat != null) {
      _namaController.text = obat.nama;
      _barcodeController.text = obat.barcode;
      _kategoriController.text = obat.kategori;
      _satuanController.text = obat.satuan;
      _hargaController.text = obat.harga.toStringAsFixed(0);
      _stokController.text = obat.stok.toString();
      _stokMinimumController.text =
          obat.stokMinimum.toString();
      _deskripsiController.text = obat.deskripsi;
      _tanggalKadaluarsa = obat.tanggalKadaluarsa;
    } else {
      _stokController.text = '0';
      _stokMinimumController.text = '0';
    }
  }

  // MEMBERSIHKAN CONTROLLER
  @override
  void dispose() {
    _namaController.dispose();
    _barcodeController.dispose();
    _kategoriController.dispose();
    _satuanController.dispose();
    _hargaController.dispose();
    _stokController.dispose();
    _stokMinimumController.dispose();
    _deskripsiController.dispose();

    super.dispose();
  }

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
          isEdit ? 'Edit Obat' : 'Tambah Obat',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // FORM
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // HEADER
                Text(
                  isEdit
                      ? 'Perbarui Data Obat'
                      : 'Tambah Obat Baru',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  isEdit
                      ? 'Ubah informasi obat sesuai kebutuhan.'
                      : 'Lengkapi informasi obat di bawah ini.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),

                const SizedBox(height: 24),

                // INFORMASI OBAT
                _sectionCard(
                  title: 'Informasi Obat',
                  icon: Icons.medication_outlined,
                  children: [

                    _inputField(
                      label: 'Nama Obat',
                      hint: 'Contoh: Paracetamol 500 mg',
                      icon: Icons.medication_outlined,
                      textController: _namaController,
                      validator: (value) =>
                          _validasiWajib(value, 'Nama obat'),
                    ),

                    const SizedBox(height: 16),

                    _inputField(
                      label: 'Barcode',
                      hint: 'Masukkan barcode obat',
                      icon: Icons.qr_code_2,
                      textController: _barcodeController,
                      validator: (value) =>
                          _validasiWajib(value, 'Barcode'),
                    ),

                    const SizedBox(height: 16),

                    _inputField(
                      label: 'Kategori',
                      hint: 'Contoh: Analgesik',
                      icon: Icons.category_outlined,
                      textController: _kategoriController,
                      validator: (value) =>
                          _validasiWajib(value, 'Kategori'),
                    ),

                    const SizedBox(height: 16),

                    _inputField(
                      label: 'Satuan',
                      hint: 'Contoh: Strip, Botol, Tablet',
                      icon: Icons.layers_outlined,
                      textController: _satuanController,
                      validator: (value) =>
                          _validasiWajib(value, 'Satuan'),
                    ),

                    const SizedBox(height: 16),

                    _inputField(
                      label: 'Harga (Rp)',
                      hint: 'Contoh: 5000',
                      icon: Icons.payments_outlined,
                      textController: _hargaController,
                      keyboardType: TextInputType.number,
                      angkaSaja: true,
                      validator: (value) =>
                          _validasiAngka(value, 'Harga'),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // INFORMASI STOK
                _sectionCard(
                  title: 'Informasi Stok',
                  icon: Icons.inventory_2_outlined,
                  children: [

                    _inputField(
                      label: isEdit
                          ? 'Stok Tersedia'
                          : 'Stok Awal',
                      hint: 'Masukkan jumlah stok',
                      icon: Icons.inventory_outlined,
                      textController: _stokController,
                      keyboardType: TextInputType.number,
                      angkaSaja: true,
                      readOnly: isEdit,
                      validator: (value) =>
                          _validasiAngka(value, 'Stok'),
                    ),

                    if (isEdit) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Perubahan stok dilakukan melalui '
                        'fitur mutasi stok.',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    _inputField(
                      label: 'Stok Minimum',
                      hint: 'Contoh: 20',
                      icon: Icons.warning_amber_rounded,
                      textController: _stokMinimumController,
                      keyboardType: TextInputType.number,
                      angkaSaja: true,
                      validator: (value) =>
                          _validasiAngka(
                            value,
                            'Stok minimum',
                          ),
                    ),

                    const SizedBox(height: 16),

                    // DATE PICKER
                    _dateField(),
                  ],
                ),

                const SizedBox(height: 20),

                // DESKRIPSI
                _sectionCard(
                  title: 'Deskripsi',
                  icon: Icons.description_outlined,
                  children: [
                    _inputField(
                      label: 'Keterangan (Opsional)',
                      hint: 'Tambahkan keterangan obat...',
                      icon: Icons.notes,
                      textController: _deskripsiController,
                      maxLines: 4,
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // TOMBOL SIMPAN
                Obx(() {
                  final isSaving = controller.isSaving.value;

                  return SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: isSaving
                          ? null
                          : _simpanObat,
                      icon: isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        isSaving
                            ? 'Menyimpan...'
                            : isEdit
                                ? 'Simpan Perubahan'
                                : 'Simpan Obat',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 12),

                // TOMBOL BATAL
                Obx(() {
                  return SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryColor,
                        side: const BorderSide(
                          color: primaryColor,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: controller.isSaving.value
                          ? null
                          : () => Get.back(),
                      child: Text(
                        'Batal',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // WIDGET SECTION CARD
  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: primaryColor),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          ...children,
        ],
      ),
    );
  }

  // WIDGET INPUT FORM
  Widget _inputField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController textController,
    TextInputType keyboardType = TextInputType.text,
    bool angkaSaja = false,
    bool readOnly = false,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
        ),

        const SizedBox(height: 8),

        TextFormField(
          controller: textController,
          keyboardType: keyboardType,
          readOnly: readOnly,
          maxLines: maxLines,
          validator: validator,
          autovalidateMode:
              AutovalidateMode.onUserInteraction,
          inputFormatters: angkaSaja
              ? [FilteringTextInputFormatter.digitsOnly]
              : null,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: textColor,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(
              fontSize: 11,
              color: Colors.grey,
            ),
            prefixIcon: Icon(
              icon,
              color: primaryColor,
              size: 20,
            ),
            filled: true,
            fillColor: readOnly
                ? const Color(0xFFE5E7EB)
                : backgroundColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFE5E7EB),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: primaryColor,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Colors.red,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // WIDGET TANGGAL KEDALUWARSA
  Widget _dateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tanggal Kedaluwarsa (Opsional)',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
        ),

        const SizedBox(height: 8),

        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _pilihTanggal,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFE5E7EB),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  color: primaryColor,
                  size: 20,
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    _tanggalKadaluarsa == null
                        ? 'Pilih tanggal kedaluwarsa'
                        : _formatTanggal(
                            _tanggalKadaluarsa!,
                          ),
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: _tanggalKadaluarsa == null
                          ? Colors.grey
                          : textColor,
                    ),
                  ),
                ),

                if (_tanggalKadaluarsa != null)
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _tanggalKadaluarsa = null;
                      });
                    },
                    icon: const Icon(
                      Icons.close,
                      size: 18,
                    ),
                  )
                else
                  const Icon(
                    Icons.keyboard_arrow_down,
                    color: primaryColor,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // MEMBUKA DATE PICKER
  Future<void> _pilihTanggal() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate:
          _tanggalKadaluarsa ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Pilih Tanggal Kedaluwarsa',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryColor,
              onPrimary: Colors.white,
              onSurface: textColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (!mounted) return;

    if (tanggal != null) {
      setState(() {
        _tanggalKadaluarsa = tanggal;
      });
    }
  }

  // FORMAT TANGGAL INDONESIA
  String _formatTanggal(DateTime tanggal) {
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

  // VALIDASI INPUT WAJIB
  String? _validasiWajib(
    String? value,
    String label,
  ) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }

    return null;
  }

  // VALIDASI INPUT ANGKA
  String? _validasiAngka(
    String? value,
    String label,
  ) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }

    final angka = int.tryParse(value.trim());

    if (angka == null || angka < 0) {
      return '$label harus berupa angka yang valid';
    }

    return null;
  }

  // SIMPAN DATA KE FIREBASE MELALUI CONTROLLER
  Future<void> _simpanObat() async {
    if (controller.isSaving.value) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final barcode = _barcodeController.text.trim();

    // CEK DUPLIKASI BARCODE PADA DATA YANG TERSEDIA
    final barcodeSudahAda = controller.daftarObat.any(
      (item) =>
          item.barcode == barcode &&
          item.id != widget.obat?.id,
    );

    if (barcodeSudahAda) {
      Get.snackbar(
        'Barcode Sudah Digunakan',
        'Gunakan barcode yang berbeda.',
      );
      return;
    }

    final obat = ObatModel(
      id: widget.obat?.id ?? '',
      nama: _namaController.text.trim(),
      barcode: barcode,
      kategori: _kategoriController.text.trim(),
      satuan: _satuanController.text.trim(),
      harga: double.parse(_hargaController.text),
      stok: int.parse(_stokController.text),
      stokMinimum:
          int.parse(_stokMinimumController.text),
      tanggalKadaluarsa: _tanggalKadaluarsa,
      deskripsi: _deskripsiController.text.trim(),
    );

    final bool berhasil;

    if (isEdit) {
      berhasil = await controller.updateObat(obat);
    } else {
      berhasil = await controller.tambahObat(obat);
    }

    if (!mounted) return;

    if (berhasil) {
      Navigator.of(context).pop();
    }
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../controllers/obat_controller.dart';
import 'obat_detail_view.dart';

class ObatScannerView extends StatefulWidget {
  const ObatScannerView({super.key});

  @override
  State<ObatScannerView> createState() =>
      _ObatScannerViewState();
}

class _ObatScannerViewState extends State<ObatScannerView> {
  static const Color primaryColor = Color(0xFF167D55);
  static const Color backgroundColor = Color(0xFFF6F8F7);
  static const Color textColor = Color(0xFF1F2937);

  final ObatController obatController =
      Get.find<ObatController>();

  final MobileScannerController scannerController =
      MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
  );

  bool _isProcessing = false;
  bool _isManualOpen = false;
  int _scannerKey = 0;

  // Mengecek dukungan platform kamera
  bool get _kameraDidukung =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  @override
  void dispose() {
    scannerController.dispose();
    super.dispose();
  }

  // Membaca hasil scan barcode
  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing || _isManualOpen) return;

    for (final barcode in capture.barcodes) {
      final kode = barcode.rawValue?.trim();

      if (kode != null && kode.isNotEmpty) {
        _cariObat(kode);
        break;
      }
    }
  }

  // Menghentikan kamera sementara
  Future<void> _stopKamera() async {
    if (!_kameraDidukung) return;

    try {
      await scannerController.stop();
    } catch (_) {
      // Input manual tetap dapat digunakan.
    }
  }

  // Mengaktifkan kembali kamera
  Future<void> _startKamera() async {
    if (!_kameraDidukung || !mounted) return;

    try {
      await scannerController.start();
    } catch (_) {
      // Kesalahan kamera ditampilkan oleh errorBuilder.
    }
  }

  // Mencari obat di Firestore
  Future<void> _cariObat(String barcode) async {
    final kode = barcode.trim();

    if (_isProcessing || kode.isEmpty || !mounted) {
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      await _stopKamera();

      if (!mounted) return;

      final obat = await obatController.cariBarcode(kode);

      if (!mounted) return;

      if (obat != null) {
        await Get.to(
          () => ObatDetailView(obatId: obat.id),
        );
      } else {
        await Get.dialog<void>(
          AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              'Obat Tidak Ditemukan',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            content: Text(
              'Barcode $kode belum terdaftar.\n\n'
              'Silakan tambahkan obat secara manual '
              'melalui halaman daftar obat.',
              style: GoogleFonts.poppins(
                fontSize: 13,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: Text(
                  'Scan Lagi',
                  style: GoogleFonts.poppins(
                    color: primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      await Get.dialog<void>(
        AlertDialog(
          title: Text(
            'Pencarian Gagal',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'Gagal mencari data obat. '
            'Periksa koneksi internet dan coba lagi.',
            style: GoogleFonts.poppins(
              fontSize: 13,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) {
        await _startKamera();

        if (mounted) {
          setState(() {
            _isProcessing = false;
          });
        }
      }
    }
  }

  // Input barcode secara manual
  Future<void> _inputBarcodeManual() async {
    if (_isProcessing || _isManualOpen) return;

    setState(() {
      _isManualOpen = true;
    });

    await _stopKamera();

    if (!mounted) return;

    String kode = '';

    final hasil = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Masukkan Barcode',
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: TextFormField(
            autofocus: true,
            onChanged: (value) {
              kode = value;
            },
            onFieldSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                Navigator.of(dialogContext).pop(
                  value.trim(),
                );
              }
            },
            decoration: InputDecoration(
              hintText: 'Masukkan kode barcode',
              prefixIcon: const Icon(
                Icons.qr_code_2,
                color: primaryColor,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (kode.trim().isNotEmpty) {
                  Navigator.of(dialogContext).pop(
                    kode.trim(),
                  );
                }
              },
              child: const Text('Cari Obat'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    setState(() {
      _isManualOpen = false;
    });

    if (hasil != null && hasil.isNotEmpty) {
      await _cariObat(hasil);
    } else {
      await _startKamera();
    }
  }

  // Mengatur flash kamera
  Future<void> _toggleFlash() async {
    try {
      await scannerController.toggleTorch();
    } catch (_) {
      if (!mounted) return;

      Get.snackbar(
        'Flash Tidak Tersedia',
        'Perangkat tidak dapat mengaktifkan flash.',
      );
    }
  }

  // Mengganti kamera depan atau belakang
  Future<void> _switchCamera() async {
    try {
      await scannerController.switchCamera();
    } catch (_) {
      if (!mounted) return;

      Get.snackbar(
        'Kamera Tidak Tersedia',
        'Tidak dapat mengganti kamera.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: primaryColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Scan Barcode',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                'Scan Barcode Obat',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Arahkan kamera ke barcode '
                'pada kemasan obat.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 24),

              // AREA SCANNER
              _scannerArea(),

              const SizedBox(height: 24),

              // KONTROL KAMERA
              if (_kameraDidukung)
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    _cameraButton(
                      icon: Icons.flashlight_on_outlined,
                      label: 'Flash',
                      onTap: _toggleFlash,
                    ),

                    const SizedBox(width: 32),

                    _cameraButton(
                      icon: Icons.cameraswitch_outlined,
                      label: 'Ganti Kamera',
                      onTap: _switchCamera,
                    ),
                  ],
                ),

              const SizedBox(height: 24),

              // PETUNJUK SCAN
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F2EB),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: primaryColor,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Petunjuk Scan',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: primaryColor,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            'Pastikan barcode terlihat '
                            'jelas dan pencahayaan cukup. '
                            'Obat yang ditemukan akan '
                            'ditampilkan secara otomatis.',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // INPUT BARCODE MANUAL
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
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
                  onPressed:
                      _isProcessing || _isManualOpen
                          ? null
                          : _inputBarcodeManual,
                  icon: const Icon(Icons.keyboard),
                  label: Text(
                    'Masukkan Barcode Manual',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Tampilan kamera scanner
  Widget _scannerArea() {
    return Container(
      height: 320,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(20),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: !_kameraDidukung
            ? _cameraMessage(
                'Kamera Tidak Didukung',
                'Gunakan input barcode manual '
                    'untuk mencari obat.',
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  MobileScanner(
                    key: ValueKey(_scannerKey),
                    controller: scannerController,
                    onDetect: _onDetect,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error) {
                      return _cameraMessage(
                        'Kamera Tidak Tersedia',
                        'Periksa izin kamera atau '
                            'gunakan input manual.',
                        showRetry: true,
                      );
                    },
                  ),

                  // KOTAK PANDUAN SCAN
                  IgnorePointer(
                    child: Center(
                      child: FractionallySizedBox(
                        widthFactor: 0.8,
                        child: Container(
                          height: 160,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(
                                0xFF49DB94,
                              ),
                              width: 2.5,
                            ),
                            borderRadius:
                                BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: Container(
                              height: 2,
                              color: const Color(
                                0xFF49DB94,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // LOADING PENCARIAN
                  if (_isProcessing)
                    Container(
                      color: Colors.black54,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(
                              color: Colors.white,
                            ),

                            const SizedBox(height: 16),

                            Text(
                              'Mencari obat...',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  // Tampilan jika kamera tidak tersedia
  Widget _cameraMessage(
    String title,
    String message, {
    bool showRetry = false,
  }) {
    return Container(
      color: const Color(0xFF1F2937),
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.no_photography_outlined,
              color: Colors.white70,
              size: 48,
            ),

            const SizedBox(height: 12),

            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),

            if (showRetry) ...[
              const SizedBox(height: 12),

              TextButton(
                onPressed: () async {
                  await _stopKamera();

                  if (!mounted) return;

                  setState(() {
                    _scannerKey++;
                  });
                },
                child: const Text(
                  'Coba Lagi',
                  style: TextStyle(
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Tombol kontrol kamera
  Widget _cameraButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        Material(
          color: const Color(0xFFE1EFE7),
          shape: const CircleBorder(),
          child: IconButton(
            onPressed: _isProcessing || _isManualOpen
                ? null
                : onTap,
            icon: Icon(
              icon,
              color: primaryColor,
            ),
            iconSize: 26,
            padding: const EdgeInsets.all(16),
          ),
        ),

        const SizedBox(height: 8),

        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: textColor,
          ),
        ),
      ],
    );
  }
}

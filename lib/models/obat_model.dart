
import 'package:cloud_firestore/cloud_firestore.dart';

class ObatModel {
  final String id;
  final String nama;
  final String barcode;
  final String kategori;
  final double harga;
  final int stok;
  final int stokMinimum;
  final String satuan;
  final DateTime? tanggalKadaluarsa;
  final String deskripsi;

  ObatModel({
    required this.id,
    required this.nama,
    required this.barcode,
    required this.kategori,
    required this.harga,
    required this.stok,
    required this.stokMinimum,
    required this.satuan,
    this.tanggalKadaluarsa,
    this.deskripsi = '',
  });

  // Mengubah data Firestore menjadi ObatModel
  factory ObatModel.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    final tanggal = map['tanggalKadaluarsa'];

    return ObatModel(
      id: documentId,
      nama: map['nama'] ?? '',
      barcode: map['barcode'] ?? '',
      kategori: map['kategori'] ?? '',
      harga: (map['harga'] as num?)?.toDouble() ?? 0,
      stok: (map['stok'] as num?)?.toInt() ?? 0,
      stokMinimum:
          (map['stokMinimum'] as num?)?.toInt() ?? 0,
      satuan: map['satuan'] ?? '',
      tanggalKadaluarsa: tanggal is Timestamp
          ? tanggal.toDate()
          : tanggal is DateTime
              ? tanggal
              : tanggal is String
                  ? DateTime.tryParse(tanggal)
                  : null,
      deskripsi: map['deskripsi'] ?? '',
    );
  }

  // Mengubah ObatModel menjadi data untuk Firestore
  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'barcode': barcode,
      'kategori': kategori,
      'harga': harga,
      'stok': stok,
      'stokMinimum': stokMinimum,
      'satuan': satuan,
      'tanggalKadaluarsa': tanggalKadaluarsa,
      'deskripsi': deskripsi,
    };
  }
}

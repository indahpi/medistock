
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/obat_model.dart';

class ObatService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // Mengambil collection obat berdasarkan UID pengguna
  CollectionReference<Map<String, dynamic>> _obatCollection(
    String uid,
  ) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('obat');
  }

  // CREATE: Menambahkan obat
  Future<void> tambahObat(
    String uid,
    ObatModel obat,
  ) async {
    try {
      await _obatCollection(uid).add(obat.toMap());
    } catch (e) {
      throw Exception('Gagal menambahkan obat: $e');
    }
  }

  // READ: Mengambil seluruh data obat secara realtime
  Stream<List<ObatModel>> getDaftarObat(String uid) {
    return _obatCollection(uid)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ObatModel.fromMap(
          doc.data(),
          doc.id,
        );
      }).toList();
    });
  }

  // READ: Mengambil detail satu obat
  Future<ObatModel?> getDetailObat(
    String uid,
    String id,
  ) async {
    try {
      final doc = await _obatCollection(uid).doc(id).get();

      if (!doc.exists || doc.data() == null) {
        return null;
      }

      return ObatModel.fromMap(
        doc.data()!,
        doc.id,
      );
    } catch (e) {
      throw Exception('Gagal mengambil detail obat: $e');
    }
  }

  // UPDATE: Mengedit informasi obat
 Future<void> updateObat(
    String uid,
    ObatModel obat,
  ) async {
    final data = obat.toMap();

    // Stok hanya boleh diubah melalui mutasi stok.
    data.remove('stok');

    await _obatCollection(uid)
        .doc(obat.id)
        .update(data);
}

  // DELETE: Menghapus obat
  Future<void> hapusObat(
    String uid,
    String id,
  ) async {
    try {
      await _obatCollection(uid)
          .doc(id)
          .delete();
    } catch (e) {
      throw Exception('Gagal menghapus obat: $e');
    }
  }

  // READ: Mencari obat berdasarkan barcode
  Future<ObatModel?> cariBarcode(
    String uid,
    String barcode,
  ) async {
    try {
      final result = await _obatCollection(uid)
          .where('barcode', isEqualTo: barcode)
          .limit(1)
          .get();

      if (result.docs.isEmpty) {
        return null;
      }

      final doc = result.docs.first;

      return ObatModel.fromMap(
        doc.data(),
        doc.id,
      );
    } catch (e) {
      throw Exception('Gagal mencari barcode: $e');
    }
  }
}

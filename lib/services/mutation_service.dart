import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/stock_mutation.dart';

class MutationResult {
  final bool success;
  final String message;
  final int updatedStock;
  final bool isLowStock;
  final StockMutation? mutation;

  const MutationResult({
    required this.success,
    required this.message,
    this.updatedStock = 0,
    this.isLowStock = false,
    this.mutation,
  });
}

class MedicineOption {
  final String id;
  final String nama;
  final String kategori;
  final int stok;
  final int stokMinimum;
  final String satuan;
  final num harga;
  final String? barcode;
  final DateTime? tanggalKadaluarsa;
  final String? deskripsi;

  const MedicineOption({
    required this.id,
    required this.nama,
    this.kategori = '',
    required this.stok,
    required this.stokMinimum,
    this.satuan = '',
    this.harga = 0,
    this.barcode,
    this.tanggalKadaluarsa,
    this.deskripsi,
  });

  factory MedicineOption.fromSnapshot(DocumentSnapshot snap) {
    final raw = snap.data();
    final data = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    final exp = data['tanggalKadaluarsa'];
    DateTime? parsedExp;
    if (exp is Timestamp) {
      parsedExp = exp.toDate();
    } else if (exp is String && exp.isNotEmpty) {
      parsedExp = DateTime.tryParse(exp);
    }

    return MedicineOption(
      id: snap.id,
      nama: (data['nama'] ?? '').toString(),
      kategori: (data['kategori'] ?? '').toString(),
      stok: (data['stok'] as num?)?.toInt() ?? 0,
      stokMinimum: (data['stokMinimum'] as num?)?.toInt() ?? 0,
      satuan: (data['satuan'] ?? '').toString(),
      harga: (data['harga'] as num?) ?? 0,
      barcode: data['barcode']?.toString(),
      tanggalKadaluarsa: parsedExp,
      deskripsi: data['deskripsi']?.toString(),
    );
  }
}

class MutationService {
  static const String _tableName = 'stock_mutations';
  static const String _usersCollection = 'users';
  static const String _medicineSubcollection = 'obat';
  static const String _mutationSubcollection = 'mutations';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String _requireUid() {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('Sesi login tidak ditemukan. Silakan login ulang.');
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _medicinesCol(String uid) {
    return _firestore
        .collection(_usersCollection)
        .doc(uid)
        .collection(_medicineSubcollection);
  }

  CollectionReference<Map<String, dynamic>> _mutationsCol(String uid) {
    return _firestore
        .collection(_usersCollection)
        .doc(uid)
        .collection(_mutationSubcollection);
  }

  Future<Database> _database(String uid) async {
    final dbPath = await getDatabasesPath();
    // Cache lama tidak memiliki UID; jangan membaca data antar akun.
    // Database cache baru dipisahkan per akun, tanpa menghapus cache lama.
    final path = p.join(
      dbPath,
      'medistock_mutations_${Uri.encodeComponent(uid)}.db',
    );
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id TEXT PRIMARY KEY,
            medicineId TEXT NOT NULL,
            medicineName TEXT NOT NULL,
            type TEXT NOT NULL,
            quantity INTEGER NOT NULL,
            note TEXT,
            createdAt TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Stream<List<MedicineOption>> watchMedicines() {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      return Stream<List<MedicineOption>>.error(
        StateError('Sesi login tidak ditemukan. Silakan login ulang.'),
      );
    }

    return _medicinesCol(uid)
        .orderBy('nama')
        .snapshots()
        .map<List<MedicineOption>>(
          (snap) => snap.docs.map(MedicineOption.fromSnapshot).toList(),
        );
  }

  Future<List<StockMutation>> getCachedMutations() async {
    final uid = _requireUid();
    final db = await _database(uid);
    final rows = await db.query(_tableName, orderBy: 'createdAt DESC');
    return rows.map(StockMutation.fromMap).toList();
  }

  Future<List<StockMutation>> fetchRemoteMutations({int limit = 50}) async {
    final uid = _requireUid();
    // Baca server agar penolakan izin tidak disamarkan sebagai data kosong.
    final snap = await _mutationsCol(uid)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 8));

    final items = snap.docs.map<StockMutation>((doc) {
      final data = doc.data();
      final rawDate = data['createdAt'] ?? data['date'];
      return StockMutation.fromMap({
        ...data,
        'id': doc.id,
        'createdAt': rawDate is Timestamp ? rawDate.toDate() : rawDate,
      });
    }).toList();

    // Cache hanya salinan data. Kegagalan SQLite tidak membatalkan data online.
    try {
      final db = await _database(uid);
      final batch = db.batch();
      batch.delete(_tableName);
      for (final item in items) {
        batch.insert(
          _tableName,
          item.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    } catch (error, stack) {
      developer.log(
        'Gagal memperbarui cache mutasi.',
        error: error,
        stackTrace: stack,
      );
    }
    return items;
  }

  Future<MutationResult> processMutationTransactional({
    required String medicineId,
    required String type,
    required int quantity,
    String? note,
  }) async {
    if (quantity <= 0) {
      return const MutationResult(
        success: false,
        message: 'Jumlah mutasi harus lebih dari 0.',
      );
    }

    final normalizedType = type.toUpperCase();
    if (normalizedType != 'IN' && normalizedType != 'OUT') {
      return const MutationResult(
        success: false,
        message: 'Tipe mutasi tidak valid.',
      );
    }

    try {
      final uid = _requireUid();
      final medRef = _medicinesCol(uid).doc(medicineId);
      final mutRef = _mutationsCol(uid).doc();
      final now = DateTime.now();

      late StockMutation savedMutation;
      late int nextStock;
      late int minStock;

      await _firestore.runTransaction((tx) async {
        final medSnap = await tx.get(medRef);
        if (!medSnap.exists) {
          throw StateError('Data obat tidak ditemukan di Firestore.');
        }

        final data = medSnap.data() ?? <String, dynamic>{};
        final currentStock = (data['stok'] as num?)?.toInt() ?? 0;
        minStock = (data['stokMinimum'] as num?)?.toInt() ?? 0;
        final medName = (data['nama'] ?? '').toString();

        if (normalizedType == 'OUT' && quantity > currentStock) {
          throw StateError(
            'Stok tidak mencukupi (tersedia: $currentStock, keluar: $quantity).',
          );
        }

        nextStock = normalizedType == 'IN'
            ? currentStock + quantity
            : currentStock - quantity;

        savedMutation = StockMutation(
          id: mutRef.id,
          medicineId: medicineId,
          medicineName: medName,
          type: normalizedType,
          quantity: quantity,
          note: (note == null || note.trim().isEmpty) ? null : note.trim(),
          createdAt: now,
        );

        tx.update(medRef, {
          'stok': nextStock,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        tx.set(mutRef, {
          'id': mutRef.id,
          'medicineId': medicineId,
          'medicineName': medName,
          'type': normalizedType,
          'quantity': quantity,
          'note': savedMutation.note,
          'stockBefore': currentStock,
          'stockAfter': nextStock,
          // createdAt untuk riwayat; date untuk dashboard MediStock.
          'createdAt': Timestamp.fromDate(now),
          'date': Timestamp.fromDate(now),
        });
      });

      // Transaksi Firestore sudah selesai. Jangan melaporkan gagal jika
      // hanya cache lokal bermasalah (pengguna dapat mengulang mutasi).
      var cacheWarning = '';
      try {
        final db = await _database(uid);
        await db.insert(
          _tableName,
          savedMutation.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      } catch (error, stack) {
        developer.log(
          'Gagal menyimpan cache mutasi.',
          error: error,
          stackTrace: stack,
        );
        cacheWarning = ' Cache offline belum diperbarui.';
      }

      final isLowStock = nextStock <= minStock;
      final message = isLowStock
          ? 'Mutasi tersimpan. Peringatan: stok $nextStock <= batas minimum ($minStock).'
          : 'Mutasi tersimpan. Stok terbaru: $nextStock.';
      return MutationResult(
        success: true,
        message: message + cacheWarning,
        updatedStock: nextStock,
        isLowStock: isLowStock,
        mutation: savedMutation,
      );
    } on StateError catch (e) {
      return MutationResult(success: false, message: e.message);
    } catch (e) {
      return MutationResult(
        success: false,
        message: 'Gagal memproses transaksi mutasi: $e',
      );
    }
  }
}
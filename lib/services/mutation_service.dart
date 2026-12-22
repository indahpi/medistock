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
  static const String _medicineSubcollection = 'medicines';
  static const String _mutationSubcollection = 'mutations';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  Database? _db;

  String _requireUid() {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('Sesi login tidak ditemukan. Silakan login ulang.');
    }
    return uid;
  }

  dynamic _medicinesCol(String uid) {
    return _firestore
        .collection(_usersCollection)
        .doc(uid)
        .collection(_medicineSubcollection);
  }

  dynamic _mutationsCol(String uid) {
    return _firestore
        .collection(_usersCollection)
        .doc(uid)
        .collection(_mutationSubcollection);
  }

  Future<Database> _database() async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'medistock_cache.db');
    _db = await openDatabase(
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
    return _db!;
  }

  Stream<List<MedicineOption>> watchMedicines() {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      return Stream.error(
        StateError('Sesi login tidak ditemukan. Silakan login ulang.'),
      );
    }

    return _medicinesCol(uid)
        .orderBy('nama')
        .snapshots()
        .map((snap) => snap.docs.map(MedicineOption.fromSnapshot).toList());
  }

  Future<List<StockMutation>> getCachedMutations() async {
    final db = await _database();
    final rows = await db.query(_tableName, orderBy: 'createdAt DESC');
    return rows.map(StockMutation.fromMap).toList();
  }

  Future<List<StockMutation>> fetchRemoteMutations({int limit = 50}) async {
    final uid = _requireUid();
    final snap = await _mutationsCol(uid)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();

    final items = snap.docs.map((doc) {
      final data = Map<String, dynamic>.from(doc.data());
      data['id'] = doc.id;
      final createdAt = data['createdAt'];
      if (createdAt is Timestamp) {
        data['createdAt'] = createdAt.toDate().toIso8601String();
      }
      return StockMutation.fromMap(data);
    }).toList();

    final db = await _database();
    final batch = db.batch();
    for (final item in items) {
      batch.insert(
        _tableName,
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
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

        final raw = medSnap.data();
        final data = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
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
          'createdAt': Timestamp.fromDate(now),
        });
      });

      final db = await _database();
      await db.insert(
        _tableName,
        savedMutation.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      final isLowStock = nextStock <= minStock;
      return MutationResult(
        success: true,
        message: isLowStock
            ? 'Mutasi tersimpan. Peringatan: stok $nextStock <= batas minimum ($minStock).'
            : 'Mutasi tersimpan. Stok terbaru: $nextStock.',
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
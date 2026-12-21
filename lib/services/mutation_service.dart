import 'package:path/path.dart';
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
    required this.updatedStock,
    required this.isLowStock,
    this.mutation,
  });
}

class MutationService {
  static const String _dbName = 'medistock_mutations.db';
  static const String _tableName = 'stock_mutations';

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id TEXT PRIMARY KEY,
            medicine_id TEXT NOT NULL,
            medicine_name TEXT NOT NULL,
            type TEXT NOT NULL,
            quantity INTEGER NOT NULL,
            note TEXT,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  Future<List<StockMutation>> getCachedMutations({String? medicineId}) async {
    final db = await database;
    final rows = medicineId == null
        ? await db.query(_tableName, orderBy: 'created_at DESC')
        : await db.query(
            _tableName,
            where: 'medicine_id = ?',
            whereArgs: [medicineId],
            orderBy: 'created_at DESC',
          );

    return rows.map((row) => StockMutation.fromMap(row)).toList();
  }

  Future<void> cacheMutations(List<StockMutation> mutations) async {
    final db = await database;
    final batch = db.batch();
    for (final item in mutations) {
      batch.insert(
        _tableName,
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<MutationResult> processMutation({
    required String medicineId,
    required String medicineName,
    required String type,
    required int quantity,
    required int currentStock,
    required int minimumStock,
    String? note,
  }) async {
    if (quantity <= 0) {
      return MutationResult(
        success: false,
        message: 'Jumlah mutasi harus lebih dari 0.',
        updatedStock: currentStock,
        isLowStock: currentStock <= minimumStock,
      );
    }

    if (type == 'OUT' && quantity > currentStock) {
      return MutationResult(
        success: false,
        message: 'Stok tidak mencukupi (tersedia: $currentStock).',
        updatedStock: currentStock,
        isLowStock: currentStock <= minimumStock,
      );
    }

    final updatedStock =
        type == 'IN' ? currentStock + quantity : currentStock - quantity;
    final isLowStock = updatedStock <= minimumStock;

    final mutation = StockMutation(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      medicineId: medicineId,
      medicineName: medicineName,
      type: type,
      quantity: quantity,
      note: (note == null || note.trim().isEmpty) ? null : note.trim(),
      createdAt: DateTime.now(),
    );

    final db = await database;
    await db.insert(
      _tableName,
      mutation.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    return MutationResult(
      success: true,
      message: type == 'IN'
          ? 'Barang masuk berhasil dicatat.'
          : 'Barang keluar berhasil dicatat.',
      updatedStock: updatedStock,
      isLowStock: isLowStock,
      mutation: mutation,
    );
  }
}
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class LocalDatabaseService {
  Future<Database>? _databaseFuture;

  Future<Database> get database => _databaseFuture ??= _openWithRetry();

  Future<Database> _openWithRetry() async {
    try {
      return await _open();
    } catch (_) {
      _databaseFuture = null;
      rethrow;
    }
  }

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'medistock.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE medicines (
            id TEXT NOT NULL,
            ownerId TEXT NOT NULL,
            name TEXT NOT NULL,
            category TEXT NOT NULL,
            barcode TEXT NOT NULL,
            stock INTEGER NOT NULL CHECK(stock >= 0),
            minimumStock INTEGER NOT NULL CHECK(minimumStock >= 0),
            unit TEXT NOT NULL,
            createdAt INTEGER NOT NULL,
            PRIMARY KEY (ownerId, id)
          )
        ''');
        await db.execute('''
          CREATE TABLE mutations (
            id TEXT NOT NULL,
            ownerId TEXT NOT NULL,
            medicineId TEXT NOT NULL,
            medicineName TEXT NOT NULL,
            type TEXT NOT NULL,
            quantity INTEGER NOT NULL CHECK(quantity > 0),
            stockBefore INTEGER NOT NULL CHECK(stockBefore >= 0),
            stockAfter INTEGER NOT NULL CHECK(stockAfter >= 0),
            date INTEGER NOT NULL,
            note TEXT NOT NULL,
            PRIMARY KEY (ownerId, id)
          )
        ''');
        await db.execute(
          'CREATE INDEX mutation_date_idx ON mutations(ownerId, date)',
        );
        await _createProfiles(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await _createProfiles(db);
      },
    );
  }

  Future<void> _createProfiles(Database db) => db.execute('''
    CREATE TABLE IF NOT EXISTS profiles (
      uid TEXT PRIMARY KEY NOT NULL,
      name TEXT NOT NULL,
      email TEXT NOT NULL,
      pharmacyName TEXT NOT NULL
    )
  ''');

  Future<Map<String, Object?>?> readProfile(String uid) async {
    final db = await database;
    final rows = await db.query(
      'profiles',
      where: 'uid = ?',
      whereArgs: [uid],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> cacheProfile(String uid, Map<String, dynamic> row) async {
    final db = await database;
    await db.insert('profiles', {
      'uid': uid,
      'name': row['name'],
      'email': row['email'],
      'pharmacyName': row['pharmacyName'],
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> removeProfile(String uid) async {
    final db = await database;
    await db.delete('profiles', where: 'uid = ?', whereArgs: [uid]);
  }

  Future<List<Map<String, Object?>>> readMedicines(String uid) async {
    final db = await database;
    return db.query(
      'medicines',
      where: 'ownerId = ?',
      whereArgs: [uid],
      orderBy: 'name COLLATE NOCASE',
    );
  }

  Future<List<Map<String, Object?>>> readMutations(String uid) async {
    final db = await database;
    return db.query(
      'mutations',
      where: 'ownerId = ?',
      whereArgs: [uid],
      orderBy: 'date DESC',
    );
  }

  // Mengganti snapshot cache hanya setelah pengambilan server berhasil.
  Future<void> replaceSnapshot(
    String uid,
    List<Map<String, Object?>> medicines,
    List<Map<String, Object?>> mutations,
  ) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('medicines', where: 'ownerId = ?', whereArgs: [uid]);
      await txn.delete('mutations', where: 'ownerId = ?', whereArgs: [uid]);
      final batch = txn.batch();
      for (final row in medicines) {
        batch.insert('medicines', {
          ...row,
          'ownerId': uid,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      for (final row in mutations) {
        batch.insert('mutations', {
          ...row,
          'ownerId': uid,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await batch.commit(noResult: true);
    });
  }

  // Untuk dipakai Orang 2 dan Orang 3 setelah transaksi online berhasil.
  Future<void> upsertMedicine(String uid, Map<String, Object?> row) async {
    final db = await database;
    await db.insert('medicines', {
      ...row,
      'ownerId': uid,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> upsertMutation(String uid, Map<String, Object?> row) async {
    final db = await database;
    await db.insert('mutations', {
      ...row,
      'ownerId': uid,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> removeMedicine(String uid, String medicineId) async {
    final db = await database;
    await db.delete(
      'medicines',
      where: 'ownerId = ? AND id = ?',
      whereArgs: [uid, medicineId],
    );
  }
}
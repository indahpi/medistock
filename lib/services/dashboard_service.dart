import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/dashboard_data.dart';
import 'local_database_service.dart';

class DashboardService {
  final LocalDatabaseService _local;
  final FirebaseFirestore _firestore;

  DashboardService(this._local, {FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<DashboardData> load(String uid) async {
    final user = _firestore.collection('users').doc(uid);
    try {
      final results = await Future.wait([
        user
            .collection('medicines')
            .get(const GetOptions(source: Source.server)),
        user
            .collection('mutations')
            .get(const GetOptions(source: Source.server)),
      ], eagerError: true).timeout(const Duration(seconds: 8));
      final medicinesQuery = results[0];
      final mutationsQuery = results[1];

      final medicines =
          medicinesQuery.docs.map((d) => _medicine(uid, d)).toList()..sort(
            (a, b) => (a['name'] as String).compareTo(b['name'] as String),
          );
      final mutations =
          mutationsQuery.docs.map((d) => _mutation(uid, d)).toList()
            ..sort((a, b) => (b['date'] as int).compareTo(a['date'] as int));
      String? warning;
      try {
        await _local.replaceSnapshot(uid, medicines, mutations);
      } catch (_) {
        warning = 'Data online tersedia, tetapi penyimpanan offline gagal diperbarui.';
      }
      return DashboardData(
        medicines: medicines,
        mutations: mutations,
        warning: warning,
      );
    } on TimeoutException {
      return _loadCache(uid);
    } on FirebaseException catch (e) {
      // Izin ditolak bukan berarti offline: jangan diam-diam menyamarkan error rules.
      if (e.code != 'unavailable' &&
          e.code != 'deadline-exceeded' &&
          e.code != 'network-request-failed') {
        rethrow;
      }
      return _loadCache(uid);
    }
  }

  Future<DashboardData> _loadCache(String uid) async {
    final medicines = await _local.readMedicines(uid);
    final mutations = await _local.readMutations(uid);
    return DashboardData(
      medicines: medicines,
      mutations: mutations,
      fromCache: true,
      warning: 'Data server belum tersedia. Menampilkan data lokal terakhir (bisa kosong).',
    );
  }

  Map<String, Object?> _medicine(
    String uid,
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final m = doc.data();
    return {
      'id': doc.id,
      'ownerId': uid,
      'name': (m['name'] ?? '').toString(),
      'category': (m['category'] ?? '').toString(),
      'barcode': (m['barcode'] ?? '').toString(),
      'stock': _integer(m['stock']),
      'minimumStock': _integer(m['minimumStock']),
      'unit': (m['unit'] ?? '').toString(),
      'createdAt': _timestamp(m['createdAt']),
    };
  }

  Map<String, Object?> _mutation(
    String uid,
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final m = doc.data();
    return {
      'id': doc.id,
      'ownerId': uid,
      'medicineId': (m['medicineId'] ?? '').toString(),
      'medicineName': (m['medicineName'] ?? '').toString(),
      'type': (m['type'] ?? '').toString(),
      'quantity': _integer(m['quantity']),
      'stockBefore': _integer(m['stockBefore']),
      'stockAfter': _integer(m['stockAfter']),
      'date': _timestamp(m['date']),
      'note': (m['note'] ?? '').toString(),
    };
  }

  int _integer(dynamic value) =>
      value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;

  int _timestamp(dynamic value) {
    if (value is Timestamp) return value.millisecondsSinceEpoch;
    if (value is DateTime) return value.millisecondsSinceEpoch;
    if (value is num) return value.toInt();
    return DateTime.tryParse(value?.toString() ?? '')?.millisecondsSinceEpoch ??
        0;
  }
}
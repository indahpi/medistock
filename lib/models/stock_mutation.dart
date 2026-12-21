class StockMutation {
  final String id;
  final String medicineId;
  final String medicineName;
  final String type;
  final int quantity;
  final String? note;
  final DateTime createdAt;

  const StockMutation({
    required this.id,
    required this.medicineId,
    required this.medicineName,
    required this.type,
    required this.quantity,
    this.note,
    required this.createdAt,
  });

  bool get isStockIn => type.toUpperCase() == 'IN';

  StockMutation copyWith({
    String? id,
    String? medicineId,
    String? medicineName,
    String? type,
    int? quantity,
    String? note,
    DateTime? createdAt,
  }) {
    return StockMutation(
      id: id ?? this.id,
      medicineId: medicineId ?? this.medicineId,
      medicineName: medicineName ?? this.medicineName,
      type: type ?? this.type,
      quantity: quantity ?? this.quantity,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicine_id': medicineId,
      'medicine_name': medicineName,
      'type': type,
      'quantity': quantity,
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory StockMutation.fromMap(Map<String, dynamic> map) {
    final rawQty = map['quantity'];
    final parsedQty = rawQty is int
        ? rawQty
        : int.tryParse(rawQty?.toString() ?? '0') ?? 0;

    return StockMutation(
      id: map['id']?.toString() ?? '',
      medicineId: map['medicine_id']?.toString() ?? '',
      medicineName: map['medicine_name']?.toString() ?? '',
      type: map['type']?.toString() ?? 'IN',
      quantity: parsedQty,
      note: map['note'] as String?,
      createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
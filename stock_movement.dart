enum MovementType { stockIn, stockOut, adjustment }

extension MovementTypeX on MovementType {
  String get label {
    switch (this) {
      case MovementType.stockIn:
        return 'Entrada';
      case MovementType.stockOut:
        return 'Salida';
      case MovementType.adjustment:
        return 'Ajuste';
    }
  }

  static MovementType fromString(String value) {
    return MovementType.values.firstWhere((e) => e.name == value);
  }
}

class StockMovement {
  final int? id;
  final int itemId;
  final MovementType type;
  final double quantity;
  final String? note;
  final DateTime date;

  StockMovement({
    this.id,
    required this.itemId,
    required this.type,
    required this.quantity,
    this.note,
    DateTime? date,
  }) : date = date ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'itemId': itemId,
      'type': type.name,
      'quantity': quantity,
      'note': note,
      'date': date.toIso8601String(),
    };
  }

  factory StockMovement.fromMap(Map<String, dynamic> map) {
    return StockMovement(
      id: map['id'] as int?,
      itemId: map['itemId'] as int,
      type: MovementTypeX.fromString(map['type'] as String),
      quantity: (map['quantity'] as num).toDouble(),
      note: map['note'] as String?,
      date: DateTime.parse(map['date'] as String),
    );
  }
}

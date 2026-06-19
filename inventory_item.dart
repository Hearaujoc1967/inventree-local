class InventoryItem {
  final int? id;
  final String name;
  final String? description;
  final String? sku;
  final int? categoryId;
  final int? locationId;
  final double quantity;
  final double minQuantity;
  final double unitPrice;
  final String? imagePath;
  final DateTime createdAt;
  final DateTime updatedAt;

  InventoryItem({
    this.id,
    required this.name,
    this.description,
    this.sku,
    this.categoryId,
    this.locationId,
    this.quantity = 0,
    this.minQuantity = 0,
    this.unitPrice = 0,
    this.imagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  bool get isLowStock => quantity <= minQuantity;

  InventoryItem copyWith({
    int? id,
    String? name,
    String? description,
    String? sku,
    int? categoryId,
    int? locationId,
    double? quantity,
    double? minQuantity,
    double? unitPrice,
    String? imagePath,
    DateTime? updatedAt,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      sku: sku ?? this.sku,
      categoryId: categoryId ?? this.categoryId,
      locationId: locationId ?? this.locationId,
      quantity: quantity ?? this.quantity,
      minQuantity: minQuantity ?? this.minQuantity,
      unitPrice: unitPrice ?? this.unitPrice,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'sku': sku,
      'categoryId': categoryId,
      'locationId': locationId,
      'quantity': quantity,
      'minQuantity': minQuantity,
      'unitPrice': unitPrice,
      'imagePath': imagePath,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory InventoryItem.fromMap(Map<String, dynamic> map) {
    return InventoryItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String?,
      sku: map['sku'] as String?,
      categoryId: map['categoryId'] as int?,
      locationId: map['locationId'] as int?,
      quantity: (map['quantity'] as num).toDouble(),
      minQuantity: (map['minQuantity'] as num).toDouble(),
      unitPrice: (map['unitPrice'] as num).toDouble(),
      imagePath: map['imagePath'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }
}

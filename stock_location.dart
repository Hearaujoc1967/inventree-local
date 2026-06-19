class StockLocation {
  final int? id;
  final String name;
  final String? description;
  final int? parentId;

  StockLocation({this.id, required this.name, this.description, this.parentId});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'parentId': parentId,
    };
  }

  factory StockLocation.fromMap(Map<String, dynamic> map) {
    return StockLocation(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String?,
      parentId: map['parentId'] as int?,
    );
  }
}

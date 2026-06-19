import '../db/app_database.dart';
import '../models/inventory_item.dart';
import '../models/stock_movement.dart';

class ItemService {
  Future<List<InventoryItem>> getAll({String? query}) async {
    final db = await AppDatabase.instance.database;
    List<Map<String, dynamic>> maps;
    if (query != null && query.trim().isNotEmpty) {
      maps = await db.query(
        'items',
        where: 'name LIKE ? OR sku LIKE ?',
        whereArgs: ['%$query%', '%$query%'],
        orderBy: 'name ASC',
      );
    } else {
      maps = await db.query('items', orderBy: 'name ASC');
    }
    return maps.map((m) => InventoryItem.fromMap(m)).toList();
  }

  Future<InventoryItem?> getById(int id) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query('items', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return InventoryItem.fromMap(maps.first);
  }

  Future<int> create(InventoryItem item) async {
    final db = await AppDatabase.instance.database;
    return await db.insert('items', item.toMap()..remove('id'));
  }

  Future<int> update(InventoryItem item) async {
    final db = await AppDatabase.instance.database;
    return await db.update('items', item.toMap(),
        where: 'id = ?', whereArgs: [item.id]);
  }

  Future<int> delete(int id) async {
    final db = await AppDatabase.instance.database;
    return await db.delete('items', where: 'id = ?', whereArgs: [id]);
  }

  /// Registra un movimiento de stock y actualiza la cantidad del artículo.
  Future<void> registerMovement(StockMovement movement) async {
    final db = await AppDatabase.instance.database;
    final item = await getById(movement.itemId);
    if (item == null) return;

    double newQuantity = item.quantity;
    switch (movement.type) {
      case MovementType.stockIn:
        newQuantity += movement.quantity;
        break;
      case MovementType.stockOut:
        newQuantity -= movement.quantity;
        break;
      case MovementType.adjustment:
        newQuantity = movement.quantity;
        break;
    }
    if (newQuantity < 0) newQuantity = 0;

    await db.transaction((txn) async {
      await txn.insert('movements', movement.toMap()..remove('id'));
      await txn.update(
        'items',
        {
          'quantity': newQuantity,
          'updatedAt': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [item.id],
      );
    });
  }

  Future<List<StockMovement>> getMovementsForItem(int itemId) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query('movements',
        where: 'itemId = ?', whereArgs: [itemId], orderBy: 'date DESC');
    return maps.map((m) => StockMovement.fromMap(m)).toList();
  }

  Future<List<InventoryItem>> getLowStock() async {
    final all = await getAll();
    return all.where((i) => i.isLowStock).toList();
  }
}

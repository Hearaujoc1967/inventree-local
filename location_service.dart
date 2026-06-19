import '../db/app_database.dart';
import '../models/stock_location.dart';

class LocationService {
  Future<List<StockLocation>> getAll() async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query('locations', orderBy: 'name ASC');
    return maps.map((m) => StockLocation.fromMap(m)).toList();
  }

  Future<int> create(StockLocation location) async {
    final db = await AppDatabase.instance.database;
    return await db.insert('locations', location.toMap()..remove('id'));
  }

  Future<int> update(StockLocation location) async {
    final db = await AppDatabase.instance.database;
    return await db.update('locations', location.toMap(),
        where: 'id = ?', whereArgs: [location.id]);
  }

  Future<int> delete(int id) async {
    final db = await AppDatabase.instance.database;
    return await db.delete('locations', where: 'id = ?', whereArgs: [id]);
  }
}

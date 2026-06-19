import '../db/app_database.dart';
import '../models/category.dart';

class CategoryService {
  Future<List<Category>> getAll() async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query('categories', orderBy: 'name ASC');
    return maps.map((m) => Category.fromMap(m)).toList();
  }

  Future<int> create(Category category) async {
    final db = await AppDatabase.instance.database;
    return await db.insert('categories', category.toMap()..remove('id'));
  }

  Future<int> update(Category category) async {
    final db = await AppDatabase.instance.database;
    return await db.update('categories', category.toMap(),
        where: 'id = ?', whereArgs: [category.id]);
  }

  Future<int> delete(int id) async {
    final db = await AppDatabase.instance.database;
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }
}

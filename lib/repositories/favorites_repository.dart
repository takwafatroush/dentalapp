import 'package:sqflite/sqflite.dart';

import '../database/dentalDB.dart';

/// الكلاس الوحيد المسموح له يكتب SQL لجدول المفضلة.
class FavoritesRepository {
  final DatabaseHelper _helper;

  FavoritesRepository(this._helper);

  /// كل مفضلات مستخدم معين.
  Future<List<Map<String, Object?>>> getAll(int userId) async {
    final db = await _helper.database;
    return db.query(
      DatabaseHelper.tableFavorites,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  Future<void> add(int userId, String kind, String key) async {
    final db = await _helper.database;
    await db.insert(DatabaseHelper.tableFavorites, {
      'user_id': userId,
      'kind': kind,
      'item_key': key,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> remove(int userId, String kind, String key) async {
    final db = await _helper.database;
    await db.delete(
      DatabaseHelper.tableFavorites,
      where: 'user_id = ? AND kind = ? AND item_key = ?',
      whereArgs: [userId, kind, key],
    );
  }
}

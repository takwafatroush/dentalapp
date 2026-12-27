import 'package:sqflite/sqflite.dart';

import '../database/dentalDB.dart';
import '../Classes/user.dart';

/// الكلاس الوحيد المسموح له يكتب SQL لجدول المستخدمين.
class UserRepository {
  final DatabaseHelper _helper;

  UserRepository(this._helper);

  /// يضيف مستخدم ويرجع رقمه. لو الإيميل مكرر القاعدة ترفض (UNIQUE).
  Future<int> insert(AppUser user) async {
    final db = await _helper.database;
    return db.insert(DatabaseHelper.tableUsers, user.toMap());
  }

  Future<AppUser?> findByEmail(String email) async {
    final db = await _helper.database;
    final rows = await db.query(
      DatabaseHelper.tableUsers,
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  Future<AppUser?> findById(int id) async {
    final db = await _helper.database;
    final rows = await db.query(
      DatabaseHelper.tableUsers,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  /// عدد المستخدمين (نستعمله لإضافة البيانات الجاهزة أول مرة).
  Future<int> count() async {
    final db = await _helper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM ${DatabaseHelper.tableUsers}',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }
}

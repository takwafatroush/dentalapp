import '../Classes/clinic_service.dart';
import '../database/dentalDB.dart';

/// الكلاس الوحيد المسموح له يكتب SQL لجدول الخدمات.
class ServiceRepository {
  final DatabaseHelper _helper;

  ServiceRepository(this._helper);

  Future<List<ClinicService>> getAll() async {
    final db = await _helper.database;
    final rows = await db.query(
      DatabaseHelper.tableServices,
      orderBy: 'id ASC',
    );
    return rows.map(ClinicService.fromMap).toList();
  }

  Future<int> insert(ClinicService service) async {
    final db = await _helper.database;
    return db.insert(DatabaseHelper.tableServices, service.toMap());
  }

  Future<void> update(ClinicService service) async {
    final db = await _helper.database;
    await db.update(
      DatabaseHelper.tableServices,
      service.toMap(),
      where: 'id = ?',
      whereArgs: [service.id],
    );
  }

  Future<void> delete(int id) async {
    final db = await _helper.database;
    await db.delete(
      DatabaseHelper.tableServices,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// هل في خدمة بنفس الاسم؟ (نستثني الخدمة اللي نعدلها).
  Future<bool> nameExists(String name, {int? exceptId}) async {
    final db = await _helper.database;
    final rows = await db.query(
      DatabaseHelper.tableServices,
      columns: ['id'],
      where: exceptId == null
          ? 'LOWER(name) = ?'
          : 'LOWER(name) = ? AND id != ?',
      whereArgs: exceptId == null
          ? [name.trim().toLowerCase()]
          : [name.trim().toLowerCase(), exceptId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }
}

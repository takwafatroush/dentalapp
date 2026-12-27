import '../Classes/doctor.dart';
import '../Classes/role.dart';
import '../database/dentalDB.dart';

/// الكلاس الوحيد المسموح له يكتب SQL لجدول الدكاترة.
class DoctorRepository {
  final DatabaseHelper _helper;

  DoctorRepository(this._helper);

  /// يضيف تخصص لمستخدم موجود أصلاً في جدول users.
  Future<void> insertProfile(int userId, String specialty) async {
    final db = await _helper.database;
    await db.insert(DatabaseHelper.tableDoctors, {
      'user_id': userId,
      'specialty': specialty,
    });
  }

  /// كل الدكاترة: ندمج بيانات الجدولين في استعلام واحد (JOIN).
  Future<List<Doctor>> getAll() async {
    final db = await _helper.database;
    final rows = await db.rawQuery('''
      SELECT u.id, u.name, u.email, u.password_hash, d.specialty, d.photo
      FROM ${DatabaseHelper.tableUsers} u
      INNER JOIN ${DatabaseHelper.tableDoctors} d ON d.user_id = u.id
      ORDER BY u.name
    ''');
    return rows.map(Doctor.fromMap).toList();
  }

  /// يضيف دكتور جديد: حساب في users + بيانات في doctors، في عملية وحدة (transaction).
  Future<int> insertDoctor({
    required String name,
    required String email,
    required String passwordHash,
    required String specialty,
    String photo = '',
  }) async {
    final db = await _helper.database;
    return db.transaction((txn) async {
      final id = await txn.insert(DatabaseHelper.tableUsers, {
        'name': name,
        'email': email,
        'password_hash': passwordHash,
        'role': Role.doctor.dbValue,
      });
      await txn.insert(DatabaseHelper.tableDoctors, {
        'user_id': id,
        'specialty': specialty,
        'photo': photo,
      });
      return id;
    });
  }

  Future<void> updateDoctor(
    int userId, {
    required String name,
    required String specialty,
    required String photo,
  }) async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      await txn.update(
        DatabaseHelper.tableUsers,
        {'name': name},
        where: 'id = ?',
        whereArgs: [userId],
      );
      await txn.update(
        DatabaseHelper.tableDoctors,
        {'specialty': specialty, 'photo': photo},
        where: 'user_id = ?',
        whereArgs: [userId],
      );
    });
  }

  /// نحذف المستخدم، والـ CASCADE يحذف بياناته ومواعيده تلقائياً.
  Future<void> deleteDoctor(int userId) async {
    final db = await _helper.database;
    await db.delete(
      DatabaseHelper.tableUsers,
      where: 'id = ?',
      whereArgs: [userId],
    );
  }
}

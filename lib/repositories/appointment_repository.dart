import 'package:sqflite/sqflite.dart';

import '../Classes/appointment.dart';
import '../database/dentalDB.dart';

/// الكلاس الوحيد المسموح له يكتب SQL لجدول المواعيد.
class AppointmentRepository {
  final DatabaseHelper _helper;

  AppointmentRepository(this._helper);

  Future<int> insert(Appointment appointment) async {
    final db = await _helper.database;
    return db.insert(DatabaseHelper.tableAppointments, appointment.toMap());
  }

  /// هل الدكتور عنده موعد في نفس الوقت؟ (نمنع الحجز المزدوج)
  Future<bool> isSlotTaken(int doctorId, DateTime dateTime) async {
    final db = await _helper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM ${DatabaseHelper.tableAppointments} '
      'WHERE doctor_id = ? AND date_time = ?',
      [doctorId, dateTime.toIso8601String()],
    );
    return (Sqflite.firstIntValue(result) ?? 0) > 0;
  }

  Future<List<Appointment>> getAll() => _query();

  Future<List<Appointment>> getByPatient(int patientId) =>
      _query(where: 'a.patient_id = ?', args: [patientId]);

  Future<List<Appointment>> getByDoctor(int doctorId) =>
      _query(where: 'a.doctor_id = ?', args: [doctorId]);

  Future<void> updateStatus(int id, AppointmentStatus status) async {
    final db = await _helper.database;
    await db.update(
      DatabaseHelper.tableAppointments,
      {'status': status.name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// تعديل الوقت: الحالة ترجع "معلق" عشان الدكتور يعيد التأكيد.
  Future<void> reschedule(int id, DateTime dateTime) async {
    final db = await _helper.database;
    await db.update(
      DatabaseHelper.tableAppointments,
      {
        'date_time': dateTime.toIso8601String(),
        'status': AppointmentStatus.pending.name,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> delete(int id) async {
    final db = await _helper.database;
    await db.delete(
      DatabaseHelper.tableAppointments,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// استعلام واحد: الموعد مع اسم المريض واسم الدكتور وتخصصه (3 جداول).
  Future<List<Appointment>> _query({String? where, List<Object?>? args}) async {
    final db = await _helper.database;
    final rows = await db.rawQuery('''
      SELECT a.*, p.name AS patient_name, d.name AS doctor_name,
             dd.specialty AS doctor_specialty
      FROM ${DatabaseHelper.tableAppointments} a
      INNER JOIN ${DatabaseHelper.tableUsers} p ON p.id = a.patient_id
      INNER JOIN ${DatabaseHelper.tableUsers} d ON d.id = a.doctor_id
      LEFT JOIN ${DatabaseHelper.tableDoctors} dd ON dd.user_id = a.doctor_id
      ${where != null ? 'WHERE $where' : ''}
      ORDER BY a.date_time
    ''', args);
    return rows.map(Appointment.fromMap).toList();
  }
}

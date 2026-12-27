import '../Classes/doctor.dart';
import '../Classes/role.dart';
import '../repositories/doctor_repository.dart';
import '../repositories/user_repository.dart';
import 'appointmentcontrol.dart';
import 'authcontrol.dart';
import 'exceptions.dart';

/// يدير الدكاترة: الإضافة والتعديل والحذف للأدمن بس.
/// بعد كل عملية يعيد تحميل قائمة الدكاترة في AppointmentManager
/// فكل الشاشات (الرئيسية والأطباء والحجز) تتحدث.
class DoctorManager {
  final DoctorRepository _doctors;
  final UserRepository _users;
  final AuthManager _auth;
  final AppointmentManager _appointments;

  DoctorManager(this._doctors, this._users, this._auth, this._appointments);

  bool get canManage =>
      _auth.currentUser?.can(Permission.manageDoctors) ?? false;

  void _requireManage() {
    final user = _auth.currentUser;
    if (user == null) {
      throw const PermissionDeniedException('Please log in first');
    }
    if (!user.can(Permission.manageDoctors)) {
      throw const PermissionDeniedException();
    }
  }

  Future<void> add({
    required String name,
    required String email,
    required String password,
    required String specialty,
    String photo = '',
  }) async {
    _requireManage();

    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    final cleanSpecialty = specialty.trim();

    if (cleanName.isEmpty) {
      throw const ValidationException('Please enter the doctor name');
    }
    if (cleanSpecialty.isEmpty) {
      throw const ValidationException('Please enter the specialty');
    }
    if (!cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      throw const ValidationException('Please enter a valid email');
    }
    if (password.length < 6) {
      throw const ValidationException('Password must be at least 6 characters');
    }
    if (await _users.findByEmail(cleanEmail) != null) {
      throw const ValidationException('This email is already registered');
    }

    await _doctors.insertDoctor(
      name: cleanName,
      email: cleanEmail,
      passwordHash: AuthManager.hashPassword(password),
      specialty: cleanSpecialty,
      photo: photo,
    );
    await _appointments.load();
  }

  Future<void> update(
    Doctor doctor, {
    required String name,
    required String specialty,
    String? photo,
  }) async {
    _requireManage();

    final id = doctor.id;
    if (id == null) {
      throw const ValidationException('This doctor cannot be edited');
    }
    if (name.trim().isEmpty) {
      throw const ValidationException('Please enter the doctor name');
    }
    if (specialty.trim().isEmpty) {
      throw const ValidationException('Please enter the specialty');
    }

    await _doctors.updateDoctor(
      id,
      name: name.trim(),
      specialty: specialty.trim(),
      photo: photo ?? doctor.photo,
    );
    await _appointments.load();
  }

  Future<void> delete(Doctor doctor) async {
    _requireManage();
    final id = doctor.id;
    if (id == null) return;
    await _doctors.deleteDoctor(id);
    await _appointments.load();
  }
}

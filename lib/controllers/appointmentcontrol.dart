import 'package:flutter/foundation.dart';

import '../Classes/user.dart';
import '../Classes/appointment.dart';
import '../Classes/clinic_service.dart';
import '../Classes/doctor.dart';
import '../Classes/role.dart';
import '../repositories/appointment_repository.dart';
import '../repositories/doctor_repository.dart';
import 'authcontrol.dart';

/// العملية ممنوعة على دور المستخدم.
class PermissionDeniedException implements Exception {
  final String message;
  const PermissionDeniedException([
    this.message = 'You do not have permission for this action',
  ]);

  @override
  String toString() => message;
}

/// خطأ في بيانات الحجز (وقت قديم، وقت محجوز...).
class AppointmentException implements Exception {
  final String message;
  const AppointmentException(this.message);

  @override
  String toString() => message;
}

/// يدير المواعيد، ويتحقق من الصلاحيات قبل كل عملية.
class AppointmentManager extends ChangeNotifier {
  final AppointmentRepository _appointmentRepo;
  final DoctorRepository _doctorRepo;
  final AuthManager _auth;

  List<Appointment> _items = [];
  List<Doctor> _doctors = [];

  AppointmentManager(this._appointmentRepo, this._doctorRepo, this._auth);

  List<Appointment> get appointments => List.unmodifiable(_items);
  List<Doctor> get doctors => List.unmodifiable(_doctors);

  // ---- أسئلة الواجهة: "هل أظهر الزر؟" (نفس القواعد اللي تطبق عند التنفيذ) ----

  bool get canBook =>
      _auth.currentUser?.can(Permission.bookAppointment) ?? false;

  bool canConfirm(Appointment a) {
    final user = _auth.currentUser;
    if (user == null || a.isConfirmed || a.isPast) return false;
    if (!user.can(Permission.confirmAppointment)) return false;
    // المدير يأكد أي موعد، والدكتور يأكد مواعيده هو بس
    return user.can(Permission.viewAllAppointments) || a.doctorId == user.id;
  }

  bool canCancel(Appointment a) {
    final user = _auth.currentUser;
    if (user == null || a.isPast) return false;
    if (user.can(Permission.cancelAnyAppointment)) return true;
    return user.can(Permission.cancelOwnAppointment) && a.patientId == user.id;
  }

  bool canReschedule(Appointment a) {
    final user = _auth.currentUser;
    if (user == null || a.isPast) return false;
    if (user.can(Permission.rescheduleAnyAppointment)) return true;
    return user.can(Permission.rescheduleOwnAppointment) &&
        a.patientId == user.id;
  }

  // ---- تحميل المواعيد: كل دور يشوف اللي يخصه بس ----

  Future<void> load() async {
    final user = _auth.currentUser;
    if (user == null) {
      _items = [];
      notifyListeners();
      return;
    }

    _doctors = await _doctorRepo.getAll();

    if (user.can(Permission.viewAllAppointments)) {
      _items = await _appointmentRepo.getAll();
    } else if (user.can(Permission.viewAssignedAppointments)) {
      _items = await _appointmentRepo.getByDoctor(user.id!);
    } else if (user.can(Permission.viewOwnAppointments)) {
      _items = await _appointmentRepo.getByPatient(user.id!);
    } else {
      _items = [];
    }
    notifyListeners();
  }

  // ---- العمليات: كل واحدة تتحقق من الصلاحية أول ----

  Future<void> book(
    Doctor doctor,
    DateTime dateTime,
    ClinicService service,
  ) async {
    final user = _requirePermission(Permission.bookAppointment);

    final Appointment appointment;
    try {
      appointment = Appointment.create(
        patientId: user.id!,
        doctorId: doctor.id!,
        dateTime: dateTime,
        serviceName: service.name,
      );
    } on ArgumentError catch (e) {
      throw AppointmentException('${e.message}');
    }

    if (await _appointmentRepo.isSlotTaken(doctor.id!, appointment.dateTime)) {
      throw const AppointmentException(
        'This time is already booked, please choose another one',
      );
    }

    await _appointmentRepo.insert(appointment);
    await load();
  }

  Future<void> confirm(Appointment appointment) async {
    _requirePermission(Permission.confirmAppointment);
    if (!canConfirm(appointment)) {
      throw const PermissionDeniedException('You cannot confirm this booking');
    }
    await _appointmentRepo.updateStatus(
      appointment.id!,
      AppointmentStatus.confirmed,
    );
    await load();
  }

  Future<void> reschedule(Appointment appointment, DateTime newTime) async {
    if (!canReschedule(appointment)) {
      throw const PermissionDeniedException(
        'You cannot reschedule this booking',
      );
    }
    if (newTime.isBefore(DateTime.now())) {
      throw const AppointmentException(
        'Appointment time must be in the future',
      );
    }
    if (await _appointmentRepo.isSlotTaken(appointment.doctorId, newTime)) {
      throw const AppointmentException(
        'This time is already booked, please choose another one',
      );
    }
    await _appointmentRepo.reschedule(appointment.id!, newTime);
    await load();
  }

  Future<void> cancel(Appointment appointment) async {
    if (!canCancel(appointment)) {
      throw const PermissionDeniedException('You cannot cancel this booking');
    }
    await _appointmentRepo.delete(appointment.id!);
    await load();
  }

  /// يرجع المستخدم الحالي لو دوره يسمح بالعملية، وإلا يرفض.
  AppUser _requirePermission(Permission permission) {
    final user = _auth.currentUser;
    if (user == null) {
      throw const PermissionDeniedException('Please log in first');
    }
    if (!user.can(permission)) {
      throw const PermissionDeniedException();
    }
    return user;
  }
}

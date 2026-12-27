import 'package:flutter/material.dart';

import 'app.dart';
import 'controllers/appointmentcontrol.dart';
import 'controllers/authcontrol.dart';
import 'database/dentalDB.dart';
import 'repositories/appointment_repository.dart';
import 'repositories/doctor_repository.dart';
import 'repositories/user_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // القاعدة (نسخة وحدة) والـ repositories
  final db = DatabaseHelper.instance;
  final userRepo = UserRepository(db);
  final doctorRepo = DoctorRepository(db);
  final appointmentRepo = AppointmentRepository(db);

  // الـ managers
  final auth = AuthManager(userRepo, doctorRepo);
  final appointments = AppointmentManager(appointmentRepo, doctorRepo, auth);

  // بيانات جاهزة (مدير + 5 دكاترة) أول مرة بس
  await auth.seedIfEmpty();

  runApp(DentalApp(auth: auth, appointments: appointments));
}

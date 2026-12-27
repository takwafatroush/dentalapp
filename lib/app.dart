import 'package:flutter/material.dart';

import 'controllers/appointmentcontrol.dart';
import 'controllers/authcontrol.dart';
import 'pages/login.dart';
import 'pages/mainshell.dart';
import 'pages/start.dart';
import 'theme/colors.dart';

/// مفتاح يخلينا نتنقل بين الشاشات من أي مكان (مثلاً عند تسجيل الخروج).
final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

/// جذر التطبيق: يحدد الثيم وتسلسل الشاشات.
class DentalApp extends StatelessWidget {
  final AuthManager auth;
  final AppointmentManager appointments;

  const DentalApp({super.key, required this.auth, required this.appointments});

  /// بعد نجاح الدخول: نفتح الشاشة الرئيسية ونمسح الشاشات اللي قبلها.
  void _openShell() {
    _navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => MainShell(
          auth: auth,
          appointments: appointments,
          onLogout: _openWelcome,
        ),
      ),
      (route) => false,
    );
  }

  /// بعد تسجيل الخروج: نرجع لشاشة الترحيب.
  void _openWelcome() {
    _navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => _welcome()),
      (route) => false,
    );
  }

  /// من الترحيب لشاشة الدخول (بتلاشي)، والرجوع يرجعنا للترحيب.
  void _openLogin({required bool register}) {
    _navigatorKey.currentState?.push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) => LoginScreen(
          auth: auth,
          onSuccess: _openShell,
          startInRegister: register,
        ),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  Widget _welcome() => WelcomeScreen(
    onGetStarted: () => _openLogin(register: true),
    onLogin: () => _openLogin(register: false),
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dental Clinic',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.teal),
      ),
      home: _welcome(),
    );
  }
}

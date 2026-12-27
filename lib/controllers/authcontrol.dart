import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import '../Classes/user.dart';
import '../Classes/role.dart';
import '../repositories/doctor_repository.dart';
import '../repositories/user_repository.dart';

/// خطأ نعرض رسالته للمستخدم (إيميل مكرر، كلمة سر غلط...).
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

/// يدير التسجيل والدخول والمستخدم الحالي.
/// يرث من ChangeNotifier عشان الواجهة تتحدث لما المستخدم يدخل أو يطلع.
class AuthManager extends ChangeNotifier {
  final UserRepository _users;
  final DoctorRepository _doctors;
  AppUser? _currentUser; // private: التغيير يتم عبر login/logout بس

  AuthManager(this._users, this._doctors);

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  /// تشفير كلمة السر: نخزن الهاش وما نخزن كلمة السر نفسها.
  static String hashPassword(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  /// تسجيل حساب جديد. التسجيل العام يعمل **مريض فقط**،
  /// فما أحد يقدر يسجل نفسه دكتور أو مدير.
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanName.isEmpty) {
      throw const AuthException('اكتب اسمك');
    }
    if (!cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      throw const AuthException('الإيميل غير صحيح');
    }
    if (password.length < 6) {
      throw const AuthException('كلمة السر لازم تكون 6 أحرف على الأقل');
    }
    if (await _users.findByEmail(cleanEmail) != null) {
      throw const AuthException('هذا الإيميل مسجل من قبل');
    }

    final user = AppUser(
      name: cleanName,
      email: cleanEmail,
      passwordHash: hashPassword(password),
      role: Role.patient,
    );
    final id = await _users.insert(user);
    _currentUser = await _users.findById(id);
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final user = await _users.findByEmail(email);

    // نفس الرسالة للحالتين، عشان ما نكشف إذا الإيميل موجود ولا لا
    if (user == null || !user.passwordMatches(hashPassword(password))) {
      throw const AuthException('الإيميل أو كلمة السر غير صحيحة');
    }
    _currentUser = user;
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  /// بيانات جاهزة: تنضاف مرة وحدة أول ما يشتغل التطبيق والقاعدة فاضية.
  Future<void> seedIfEmpty() async {
    if (await _users.count() > 0) return;

    await _users.insert(
      AppUser(
        name: 'مدير العيادة',
        email: 'admin@clinic.com',
        passwordHash: hashPassword('admin123'),
        role: Role.admin,
      ),
    );

    // الاسم، الإيميل، التخصص (الدكاترة الخمسة من موقع العيادة)
    const doctors = [
      ['Dr. Zeyad Ali', 'zeyad@clinic.com', 'General Dentist'],
      ['Dr. Sara Jamal', 'sara@clinic.com', 'Oral & Maxillofacial Surgeon'],
      ['Dr. Ahmed Mohammed', 'ahmed@clinic.com', 'Gum Disease Specialist'],
      ['Dr. Ayman Ahmed', 'ayman@clinic.com', 'Orthodontist'],
      ['Dr. Osama Mohammed', 'osama@clinic.com', 'Dental Caries Specialist'],
    ];

    for (final d in doctors) {
      final id = await _users.insert(
        AppUser(
          name: d[0],
          email: d[1],
          passwordHash: hashPassword('doctor123'),
          role: Role.doctor,
        ),
      );
      await _doctors.insertProfile(id, d[2]);
    }
  }
}

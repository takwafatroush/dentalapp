import 'user.dart';
import 'role.dart';

/// دكتور: مستخدم دوره ثابت (دكتور) وعنده تخصص وصورة اختيارية.
/// الوراثة: Person ← AppUser ← Doctor
class Doctor extends AppUser {
  final String specialty;
  final String photo; // مسار الصورة (فاضي = الصورة الافتراضية أو بدون)

  Doctor({
    super.id,
    required super.name,
    required super.email,
    required super.passwordHash,
    required this.specialty,
    this.photo = '',
  }) : super(role: Role.doctor);

  /// Polymorphism: نعدل describe() الموروثة من Person.
  @override
  String describe() => '$name - $specialty';

  /// هل الدكتور يطابق كلمة البحث؟ (الاسم أو التخصص)
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return q.isEmpty ||
        name.toLowerCase().contains(q) ||
        specialty.toLowerCase().contains(q);
  }

  /// الصف يجي من JOIN بين جدولي users و doctors.
  factory Doctor.fromMap(Map<String, Object?> map) => Doctor(
    id: map['id'] as int?,
    name: map['name'] as String,
    email: map['email'] as String,
    passwordHash: map['password_hash'] as String,
    specialty: map['specialty'] as String,
    photo: (map['photo'] as String?) ?? '',
  );
}

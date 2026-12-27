import 'person.dart'; //يحتوي على كلاس Person اللي حنرثوا منه.
import 'role.dart'; //يحتوي على Enum Role والصلاحيات.

/// مستخدم التطبيق. يرث من Person ويضيف الإيميل وكلمة السر والدور
/// هنا أنشأنا كلاس اسمه AppUser.
class AppUser extends Person {
  final int? id;
  final String _email;
  final String _passwordHash; // private: كلمة السر مشفرة وما تنقرى من برا
  final Role _role;
  //هذا Constructor،وظيفته استقبال بيانات المستخدم عند إنشاء كائن جديد.
  AppUser({
    this.id,
    required String name,
    required String email,
    required String passwordHash,
    required Role role,
  })
    //اسمه Initializer List.وظيفته تهيئة المتغيرات قبل تنفيذ جسم الـ Constructor.
    : _email = email,
       _passwordHash = passwordHash,
       _role = role,
       super(name);

  String get email => _email; //تسمح لنا بقراءة الإيميل
  /// الدور ككائن Role (نستعمله للصلاحيات).
  Role get userRole => _role;

  /// تنفيذ الـ abstract getter من Person (Polymorphism): النص اللي يمثل الدور.
  @override
  String get role => _role.label;

  /// هل المستخدم مسموح له بهذه العملية؟
  bool can(Permission permission) => _role.can(permission);

  /// نقارن الهاش من غير ما نكشف كلمة السر.
  bool passwordMatches(String hash) => _passwordHash == hash;
  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'email': _email,
    'password_hash': _passwordHash,
    'role': _role.dbValue,
  };

  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
    id: map['id'] as int?,
    name: map['name'] as String,
    email: map['email'] as String,
    passwordHash: map['password_hash'] as String,
    role: Role.fromDb(map['role'] as String),
  );
}

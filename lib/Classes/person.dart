/// كلاس مجرد (abstract): الأب لكل الأشخاص في النظام.
/// ما نقدر نصنع منه كائن مباشرة، لازم نرث منه.
//كلاس Person الأب
abstract class Person {
  final String _name; // private: ما أحد يوصله من برا إلا عبر getter
  Person(this._name);

  String get name => _name;

  /// كل كلاس ابن لازم يحدد دوره (دكتور / مريض / مدير...)
  String get role;

  String describe() => '$_name ($role)';
}

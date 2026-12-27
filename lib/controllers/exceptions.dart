/// خطأ في بيانات أدخلها المستخدم (حقل ناقص، اسم مكرر...). نعرض رسالته.
class ValidationException implements Exception {
  final String message;

  const ValidationException(this.message);

  @override
  String toString() => message;
}

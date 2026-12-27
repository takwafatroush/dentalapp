/// كل عملية في التطبيق لها صلاحية.
enum Permission {
  bookAppointment, // حجز موعد
  viewOwnAppointments, // عرض مواعيده هو
  cancelOwnAppointment, // إلغاء موعده هو
  rescheduleOwnAppointment, // تعديل وقت موعده هو
  viewAssignedAppointments, // عرض المواعيد المحجوزة عند الدكتور
  viewAllAppointments, // عرض كل المواعيد
  confirmAppointment, // تأكيد موعد
  cancelAnyAppointment, // إلغاء أي موعد
  rescheduleAnyAppointment, // تعديل وقت أي موعد
  manageDoctors, // إضافة وتعديل وحذف الدكاترة
  manageServices, // إضافة وتعديل وحذف الخدمات
}

/// الدور: كل دور معاه مجموعة صلاحيات محددة.
enum Role {
  patient('Patient', {
    Permission.bookAppointment,
    Permission.viewOwnAppointments,
    Permission.cancelOwnAppointment,
    Permission.rescheduleOwnAppointment,
  }),
  doctor('Doctor', {
    Permission.viewAssignedAppointments,
    Permission.confirmAppointment,
  }),
  admin('Admin', {
    Permission.viewAllAppointments,
    Permission.confirmAppointment,
    Permission.cancelAnyAppointment,
    Permission.rescheduleAnyAppointment,
    Permission.manageDoctors,
    Permission.manageServices,
  });

  final String label;
  final Set<Permission> _permissions; // private (تغليف)

  const Role(this.label, this._permissions);

  /// هل هذا الدور مسموح له بهذه العملية؟
  bool can(Permission permission) => _permissions.contains(permission);

  /// القيمة اللي تتخزن في قاعدة البيانات.
  String get dbValue => name;

  /// نقرأ الدور من القاعدة. لو القيمة غريبة نرجع للمريض (أقل صلاحيات).
  static Role fromDb(String value) => Role.values.firstWhere(
    (r) => r.name == value,
    orElse: () => Role.patient,
  );
}

import 'package:flutter/foundation.dart';

import '../Classes/clinic_service.dart';
import '../Classes/role.dart';
import '../repositories/service_repository.dart';
import 'appointmentcontrol.dart' show PermissionDeniedException;
import 'authcontrol.dart';
import 'exceptions.dart';

/// يدير الخدمات: القراءة للكل، والإضافة والتعديل والحذف للأدمن بس.
/// يرث من ChangeNotifier عشان كل الشاشات تتحدث لما الخدمات تتغير.
class ServiceManager extends ChangeNotifier {
  static const String allCategories = 'All Services';

  final ServiceRepository _repo;
  final AuthManager _auth;

  List<ClinicService> _items = [];

  ServiceManager(this._repo, this._auth);

  List<ClinicService> get services => List.unmodifiable(_items);

  /// شرائح التصنيفات: كل تصنيف موجود في الخدمات الحالية (يتحدث لوحده).
  List<String> get filters {
    final categories = <String>{};
    for (final s in _items) {
      if (s.category.isNotEmpty) categories.add(s.category);
    }
    return [allCategories, ...categories];
  }

  /// هل المستخدم الحالي مسموح له يدير الخدمات؟ (الواجهة تسأل)
  bool get canManage =>
      _auth.currentUser?.can(Permission.manageServices) ?? false;

  /// سعر الخدمة كنص (للحجوزات)، أو null لو الخدمة انحذفت.
  String? priceLabelFor(String serviceName) {
    for (final s in _items) {
      if (s.name == serviceName) return s.priceLabel;
    }
    return null;
  }

  Future<void> load() async {
    _items = await _repo.getAll();
    notifyListeners();
  }

  // ---- العمليات: كل واحدة تتحقق من الصلاحية أول ----

  void _requireManage() {
    final user = _auth.currentUser;
    if (user == null) {
      throw const PermissionDeniedException('Please log in first');
    }
    if (!user.can(Permission.manageServices)) {
      throw const PermissionDeniedException();
    }
  }

  Future<void> _validate(ClinicService s) async {
    if (s.name.trim().isEmpty) {
      throw const ValidationException('Please enter the service name');
    }
    if (s.category.trim().isEmpty) {
      throw const ValidationException('Please enter a category');
    }
    if (await _repo.nameExists(s.name, exceptId: s.id)) {
      throw const ValidationException(
        'A service with this name already exists',
      );
    }
  }

  Future<void> add(ClinicService service) async {
    _requireManage();
    await _validate(service);
    await _repo.insert(service);
    await load();
  }

  Future<void> update(ClinicService service) async {
    _requireManage();
    if (service.id == null) {
      throw const ValidationException('This service cannot be edited');
    }
    await _validate(service);
    await _repo.update(service);
    await load();
  }

  Future<void> delete(ClinicService service) async {
    _requireManage();
    final id = service.id;
    if (id == null) return;
    await _repo.delete(id);
    await load();
  }
}

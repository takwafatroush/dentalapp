import 'package:flutter/foundation.dart';

import '../Classes/clinic_service.dart';
import '../Classes/doctor.dart';
import '../repositories/favorites_repository.dart';
import 'authcontrol.dart';

/// يحفظ الخدمات والدكاترة المفضلين لكل مستخدم (في الذاكرة وفي sqflite)
/// ويبلّغ الشاشات لما تتغير.
class FavoritesManager extends ChangeNotifier {
  static const String _serviceKind = 'service';
  static const String _doctorKind = 'doctor';

  final FavoritesRepository _repo;
  final AuthManager _auth;

  // الحقول private: نعدلها بالدوال بس.
  final Set<String> _serviceNames = {}; // الخدمة معرّفها اسمها
  final Set<int> _doctorIds = {}; // الدكتور معرّفه رقمه في القاعدة

  FavoritesManager(this._repo, this._auth);

  int get count => _serviceNames.length;
  int get doctorCount => _doctorIds.length;

  /// نحمّل مفضلات المستخدم الحالي من القاعدة.
  Future<void> load() async {
    _serviceNames.clear();
    _doctorIds.clear();

    final userId = _auth.currentUser?.id;
    if (userId != null) {
      final rows = await _repo.getAll(userId);
      for (final row in rows) {
        final kind = row['kind'];
        final key = row['item_key'] as String;
        if (kind == _serviceKind) {
          _serviceNames.add(key);
        } else if (kind == _doctorKind) {
          final id = int.tryParse(key);
          if (id != null) _doctorIds.add(id);
        }
      }
    }
    notifyListeners();
  }

  // ---- الخدمات ----
  bool isFavorite(ClinicService service) =>
      _serviceNames.contains(service.name);

  void toggle(ClinicService service) {
    final userId = _auth.currentUser?.id;
    if (userId == null) return;

    if (_serviceNames.remove(service.name)) {
      _repo.remove(userId, _serviceKind, service.name);
    } else {
      _serviceNames.add(service.name);
      _repo.add(userId, _serviceKind, service.name);
    }
    notifyListeners();
  }

  List<ClinicService> pick(List<ClinicService> all) =>
      all.where(isFavorite).toList();

  // ---- الدكاترة ----
  bool isDoctorFavorite(Doctor doctor) =>
      doctor.id != null && _doctorIds.contains(doctor.id);

  void toggleDoctor(Doctor doctor) {
    final userId = _auth.currentUser?.id;
    final doctorId = doctor.id;
    if (userId == null || doctorId == null) return;

    if (_doctorIds.remove(doctorId)) {
      _repo.remove(userId, _doctorKind, '$doctorId');
    } else {
      _doctorIds.add(doctorId);
      _repo.add(userId, _doctorKind, '$doctorId');
    }
    notifyListeners();
  }

  List<Doctor> pickDoctors(List<Doctor> all) =>
      all.where(isDoctorFavorite).toList();
}

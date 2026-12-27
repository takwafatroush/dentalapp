import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../data/services_data.dart';

/// Singleton: نسخة وحدة فقط من الاتصال بقاعدة البيانات في كل التطبيق.
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _dbName = 'dental_clinic.db';
  static const int _dbVersion = 7;

  static const String tableUsers = 'users';
  static const String tableDoctors = 'doctors';
  static const String tableAppointments = 'appointments';
  static const String tableFavorites = 'favorites';
  static const String tableServices = 'services';

  /// الأسماء والتخصصات بالإنجليزي للبيانات الجاهزة (مفتاحها الإيميل).
  static const Map<String, List<String>> _englishSeed = {
    'admin@clinic.com': ['Clinic Admin', ''],
    'zeyad@clinic.com': ['Dr. Zeyad Ali', 'General Dentist'],
    'sara@clinic.com': ['Dr. Sara Jamal', 'Oral & Maxillofacial Surgeon'],
    'ahmed@clinic.com': ['Dr. Ahmed Mohammed', 'Gum Disease Specialist'],
    'ayman@clinic.com': ['Dr. Ayman Ahmed', 'Orthodontist'],
    'osama@clinic.com': ['Dr. Osama Mohammed', 'Dental Caries Specialist'],
  };

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableUsers (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            password_hash TEXT NOT NULL,
            role TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE $tableDoctors (
            user_id INTEGER PRIMARY KEY,
            specialty TEXT NOT NULL,
            photo TEXT NOT NULL DEFAULT '',
            FOREIGN KEY (user_id) REFERENCES $tableUsers(id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE $tableAppointments (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            patient_id INTEGER NOT NULL,
            doctor_id INTEGER NOT NULL,
            date_time TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'pending',
            service_name TEXT NOT NULL DEFAULT '',
            FOREIGN KEY (patient_id) REFERENCES $tableUsers(id) ON DELETE CASCADE,
            FOREIGN KEY (doctor_id) REFERENCES $tableUsers(id) ON DELETE CASCADE
          )
        ''');
        await _createFavorites(db);
        await _createServices(db);
        await _seedServices(db);
      },
      // ترقية القاعدة بدون ما نمسح البيانات
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE $tableAppointments "
            "ADD COLUMN service_name TEXT NOT NULL DEFAULT ''",
          );
        }
        if (oldVersion < 3) {
          await _createFavorites(db);
        }
        if (oldVersion < 4) {
          await _translateSeedData(db);
        }
        if (oldVersion < 5) {
          await _createServices(db);
          await _seedServices(db);
        }
        if (oldVersion < 6) {
          await _syncServiceImages(db);
        }
        if (oldVersion < 7) {
          await db.execute(
            "ALTER TABLE $tableDoctors "
            "ADD COLUMN photo TEXT NOT NULL DEFAULT ''",
          );
        }
      },
    );
  }

  /// جدول المفضلة: كل صف = مستخدم + نوع (service/doctor) + معرّف العنصر.
  Future<void> _createFavorites(Database db) => db.execute('''
        CREATE TABLE $tableFavorites (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL,
          kind TEXT NOT NULL,
          item_key TEXT NOT NULL,
          UNIQUE (user_id, kind, item_key),
          FOREIGN KEY (user_id) REFERENCES $tableUsers(id) ON DELETE CASCADE
        )
      ''');

  /// جدول الخدمات (الأدمن يضيف ويعدل ويحذف منه).
  Future<void> _createServices(Database db) => db.execute('''
        CREATE TABLE $tableServices (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL UNIQUE,
          image TEXT NOT NULL DEFAULT '',
          category TEXT NOT NULL DEFAULT '',
          description TEXT NOT NULL DEFAULT '',
          rating REAL NOT NULL DEFAULT 0,
          review_count INTEGER NOT NULL DEFAULT 0,
          duration_mins INTEGER NOT NULL DEFAULT 0,
          price REAL NOT NULL DEFAULT 0,
          price_prefix TEXT NOT NULL DEFAULT '',
          price_note TEXT
        )
      ''');

  /// الخدمات الأولية (مرة وحدة وقت إنشاء الجدول).
  Future<void> _seedServices(Database db) async {
    for (final service in seedServices) {
      await db.insert(tableServices, service.toMap());
    }
  }

  /// نحدّث مسارات صور الخدمات الجاهزة من قائمة seedServices (حسب اسم الخدمة).
  Future<void> _syncServiceImages(Database db) async {
    for (final service in seedServices) {
      await db.update(
        tableServices,
        {'image': service.image},
        where: 'name = ?',
        whereArgs: [service.name],
      );
    }
  }

  /// نحدّث أسماء المدير والدكاترة وتخصصاتهم للإنجليزي (حسب الإيميل).
  Future<void> _translateSeedData(Database db) async {
    for (final entry in _englishSeed.entries) {
      final email = entry.key;
      final name = entry.value[0];
      final specialty = entry.value[1];

      await db.update(
        tableUsers,
        {'name': name},
        where: 'email = ?',
        whereArgs: [email],
      );
      if (specialty.isNotEmpty) {
        await db.rawUpdate(
          'UPDATE $tableDoctors SET specialty = ? '
          'WHERE user_id = (SELECT id FROM $tableUsers WHERE email = ?)',
          [specialty, email],
        );
      }
    }
  }
}

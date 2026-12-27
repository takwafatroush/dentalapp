/// حالة الموعد.
enum AppointmentStatus {
  pending('Pending'),
  confirmed('Confirmed');

  final String label;
  const AppointmentStatus(this.label);

  static AppointmentStatus fromDb(String value) =>
      AppointmentStatus.values.firstWhere(
        (s) => s.name == value,
        orElse: () => AppointmentStatus.pending,
      );
}

/// موعد واحد: مريض + دكتور + خدمة + وقت + حالة.
class Appointment {
  final int? id;
  final int _patientId;
  final int _doctorId;
  final DateTime _dateTime;
  final AppointmentStatus _status;
  final String serviceName;

  /// للعرض بس، تجي من القاعدة عبر JOIN.
  final String patientName;
  final String doctorName;
  final String doctorSpecialty;

  /// لاسترجاع موعد من القاعدة.
  Appointment({
    this.id,
    required int patientId,
    required int doctorId,
    required DateTime dateTime,
    AppointmentStatus status = AppointmentStatus.pending,
    this.serviceName = '',
    this.patientName = '',
    this.doctorName = '',
    this.doctorSpecialty = '',
  }) : _patientId = patientId,
       _doctorId = doctorId,
       _dateTime = dateTime,
       _status = status;

  /// موعد جديد: يتحقق إن الوقت في المستقبل (validation داخل الكلاس).
  factory Appointment.create({
    required int patientId,
    required int doctorId,
    required DateTime dateTime,
    required String serviceName,
  }) {
    if (dateTime.isBefore(DateTime.now())) {
      throw ArgumentError('Appointment time must be in the future');
    }
    return Appointment(
      patientId: patientId,
      doctorId: doctorId,
      dateTime: dateTime,
      serviceName: serviceName,
    );
  }

  int get patientId => _patientId;
  int get doctorId => _doctorId;
  DateTime get dateTime => _dateTime;
  AppointmentStatus get status => _status;
  bool get isConfirmed => _status == AppointmentStatus.confirmed;

  /// الموعد فات وقته (يروح لتبويب History).
  bool get isPast => _dateTime.isBefore(DateTime.now());

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'patient_id': _patientId,
    'doctor_id': _doctorId,
    'date_time': _dateTime.toIso8601String(),
    'status': _status.name,
    'service_name': serviceName,
  };

  factory Appointment.fromMap(Map<String, Object?> map) => Appointment(
    id: map['id'] as int?,
    patientId: map['patient_id'] as int,
    doctorId: map['doctor_id'] as int,
    dateTime: DateTime.parse(map['date_time'] as String),
    status: AppointmentStatus.fromDb(map['status'] as String),
    serviceName: (map['service_name'] as String?) ?? '',
    patientName: (map['patient_name'] as String?) ?? '',
    doctorName: (map['doctor_name'] as String?) ?? '',
    doctorSpecialty: (map['doctor_specialty'] as String?) ?? '',
  );
}

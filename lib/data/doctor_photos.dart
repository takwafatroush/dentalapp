import '../Classes/doctor.dart';

/// صور الدكاترة: نربط إيميل كل دكتور (من القاعدة) بصورته في assets.
const Map<String, String> _doctorPhotos = {
  'zeyad@clinic.com': 'assets/images/doctor_zeyad.jpg',
  'sara@clinic.com': 'assets/images/doctor_sara.jpg',
  'ahmed@clinic.com': 'assets/images/doctorahmed.jpg',
  'ayman@clinic.com': 'assets/images/doctoraymen.jpg',
  'osama@clinic.com': 'assets/images/doctorosama.jpg',
};

/// مسار صورة حسب الإيميل، أو نص فاضي لو ما فيه.
String doctorPhoto(String email) => _doctorPhotos[email.toLowerCase()] ?? '';

/// صورة الدكتور: اللي اختارها الأدمن لو موجودة، وإلا صورة الإيميل (للجاهزين).
String doctorPhotoFor(Doctor doctor) =>
    doctor.photo.isNotEmpty ? doctor.photo : doctorPhoto(doctor.email);

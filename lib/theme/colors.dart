import 'package:flutter/material.dart';

/// كل ألوان التطبيق في مكان واحد.
class AppColors {
  AppColors._();

  // ---- الألوان القديمة (الدخول والمواعيد) ----
  static const Color primary = Color(0xFF1F6BC4);

  /// العناوين والنصوص المهمة (غامق جداً)
  static const Color textDark = Color(0xFF062A66);

  /// النصوص العادية
  static const Color textBody = Color(0xFF1E2A3A);

  /// النصوص الثانوية (أخف بس لسه واضحة)
  static const Color textMuted = Color(0xFF3F4F63);

  // ---- ألوان الشاشة الرئيسية الجديدة (أخضر مزرق) ----

  /// اللون الأساسي: الهيدر والأزرار والأيقونة المختارة
  static const Color teal = Color(0xFF157F7A);

  /// العناوين والنصوص المهمة
  static const Color tealDark = Color(0xFF0B4A52);

  /// النصوص الثانوية
  static const Color tealMuted = Color(0xFF4A6468);

  /// خلفية الصفحة
  static const Color mint = Color(0xFFEAF6F2);

  /// خلفية الأزرار الصغيرة والشرائح
  static const Color mintSoft = Color(0xFFD9EFE9);

  /// حدود الكروت
  static const Color cardBorder = Color(0xFFD3E7E1);

  /// لون نجمة التقييم
  static const Color star = Color(0xFFF2A900);
}

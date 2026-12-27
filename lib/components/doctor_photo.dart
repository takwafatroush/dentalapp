import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// صورة دكتور بحواف مدورة. لو ما فيه صورة (أو الملف ناقص) تظهر أيقونة شخص.
class DoctorPhoto extends StatelessWidget {
  final String path;
  final double width;
  final double height;

  const DoctorPhoto({
    super.key,
    required this.path,
    required this.width,
    required this.height,
  });

  Widget _fallback() => Container(
        width: width,
        height: height,
        color: AppColors.mintSoft,
        child: const Icon(Icons.person, size: 44, color: AppColors.tealMuted),
      );

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: path.isEmpty
          ? _fallback()
          : Image.asset(
              path,
              width: width,
              height: height,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, __, ___) => _fallback(),
            ),
    );
  }
}
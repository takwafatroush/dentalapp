import 'package:flutter/material.dart';

/// عنصر واحد في قائمة البروفايل: أيقونة + عنوان + وظيفة عند الضغط.
class ProfileMenuItem {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDanger; // مثل Log Out (أحمر)

  const ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDanger = false,
  });
}

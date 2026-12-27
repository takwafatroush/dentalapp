import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// حقل إدخال بتصميم التطبيق الأخضر. يُستعمل في الدخول والتسجيل.
class AuthField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType keyboardType;
  final bool obscure;
  final Widget? suffix;
  final String? helper;
  final TextInputAction action;
  final VoidCallback? onSubmitted;

  const AuthField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.obscure = false,
    this.suffix,
    this.helper,
    this.action = TextInputAction.next,
    this.onSubmitted,
  });

  OutlineInputBorder _border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color, width: width),
  );

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure,
      textInputAction: action,
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      style: const TextStyle(color: AppColors.tealDark, fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        labelStyle: const TextStyle(color: AppColors.tealMuted),
        helperStyle: const TextStyle(color: AppColors.tealMuted),
        prefixIcon: Icon(icon, color: AppColors.teal),
        suffixIcon: suffix,
        filled: true,
        fillColor: AppColors.mint,
        enabledBorder: _border(AppColors.cardBorder, 1),
        focusedBorder: _border(AppColors.teal, 2),
        border: _border(AppColors.cardBorder, 1),
      ),
    );
  }
}

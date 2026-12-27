import 'package:flutter/material.dart';

class HomeSearchBar extends StatelessWidget {
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final String hintText;

  const HomeSearchBar({
    super.key,
    this.onChanged,
    this.onTap,
    this.hintText = 'ابحث عن طبيب أو خدمة علاجية...',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F8FE),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFD2E2F5), width: 1),
        ),
        child: TextField(
          textDirection: TextDirection.rtl,
          onChanged: onChanged,
          onTap: onTap,
          readOnly: onTap != null && onChanged == null,
          style: const TextStyle(fontSize: 13.5, color: Color(0xFF15314B)),
          decoration: InputDecoration(
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 11,
            ),
            prefixIcon: const Icon(
              Icons.search_rounded,
              size: 20,
              color: Color(0xFF5A748E),
            ),
            hintText: hintText,
            hintTextDirection: TextDirection.rtl,
            hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF6B8299)),
          ),
        ),
      ),
    );
  }
}

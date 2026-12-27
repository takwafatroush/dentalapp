import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// الهيدر الأخضر في أعلى الشاشة الرئيسية: البحث + زر التقويم + الشعار والترحيب.
/// النصوص والوظائف تجي من برا، فالـ component ما يعرف شي عن العيادة.
class HomeTopBar extends StatelessWidget {
  final String welcomeText;
  final String clinicName;
  final String searchHint;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onCalendarPressed;
  final String logoAsset;

  const HomeTopBar({
    super.key,
    required this.welcomeText,
    required this.clinicName,
    required this.onSearchChanged,
    required this.onCalendarPressed,
    this.searchHint = 'Search services...',
    this.logoAsset = 'assets/images/logo_header.png',
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        width: double.infinity,
        // نترك مكان لشريط الحالة (الساعة والبطارية) فوق
        padding: EdgeInsets.fromLTRB(
          20,
          MediaQuery.of(context).padding.top + 12,
          20,
          24,
        ),
        decoration: const BoxDecoration(
          color: AppColors.teal,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _SearchField(
                    hint: searchHint,
                    onChanged: onSearchChanged,
                  ),
                ),
                const SizedBox(width: 12),
                _CalendarButton(onPressed: onCalendarPressed),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                _LogoBox(asset: logoAsset),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        welcomeText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        clinicName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// حقل البحث الأبيض المدور.
class _SearchField extends StatelessWidget {
  final String hint;
  final ValueChanged<String> onChanged;

  const _SearchField({required this.hint, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: const TextStyle(color: AppColors.tealDark, fontSize: 16),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.tealMuted, fontSize: 16),
        prefixIcon: const Icon(Icons.search, color: AppColors.tealMuted),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

/// الدائرة البيضاء اللي فيها أيقونة التقويم.
class _CalendarButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _CalendarButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: const SizedBox(
          width: 52,
          height: 52,
          child: Icon(
            Icons.calendar_month_outlined,
            color: AppColors.teal,
            size: 26,
          ),
        ),
      ),
    );
  }
}

/// مربع أبيض فيه الشعار.
class _LogoBox extends StatelessWidget {
  final String asset;

  const _LogoBox({required this.asset});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Image.asset(
        asset,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.medical_services_outlined, color: AppColors.teal),
      ),
    );
  }
}

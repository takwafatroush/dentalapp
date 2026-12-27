import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// الهيدر الأخضر لشاشة الخدمات: رجوع + عنوان + بحث + زر تقويم + وصف.
/// النصوص والوظائف تجي من برا، فالـ component ما يعرف شي عن الخدمات.
class ServicesTopBar extends StatelessWidget {
  final String title;
  final String subtitle;
  final String searchHint;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onCalendarPressed;
  final VoidCallback? onBack;

  const ServicesTopBar({
    super.key,
    required this.title,
    required this.onSearchChanged,
    required this.onCalendarPressed,
    this.subtitle = '',
    this.searchHint = 'Search dental services...',
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
          16,
          MediaQuery.of(context).padding.top + 8,
          16,
          22,
        ),
        decoration: const BoxDecoration(
          color: AppColors.teal,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                // زر الرجوع يظهر بس لو اتمررت له وظيفة
                SizedBox(
                  width: 48,
                  child: onBack == null
                      ? null
                      : IconButton(
                          onPressed: onBack,
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                ),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const _HeaderIcons(),
              ],
            ),
            const SizedBox(height: 12),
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
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// أيقونتين على اليمين (فلتر وحفظ). شكلية في التصميم.
class _HeaderIcons extends StatelessWidget {
  const _HeaderIcons();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 48,
      child: Icon(Icons.tune, color: Colors.white, size: 24),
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

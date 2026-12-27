import 'package:flutter/material.dart';

import '../Classes/profile_menu_item.dart';
import '../theme/colors.dart';

/// قسم في قائمة البروفايل: عنوان + صفوف (كل صف من كائن ProfileMenuItem).
class ProfileMenuSection extends StatelessWidget {
  final String title;
  final List<ProfileMenuItem> items;

  const ProfileMenuSection({
    super.key,
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) {
        rows.add(const Divider(height: 1, color: AppColors.cardBorder));
      }
      rows.add(_MenuRow(item: items[i]));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.tealDark,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          ...rows,
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final ProfileMenuItem item;

  const _MenuRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final color = item.isDanger ? Colors.red.shade700 : AppColors.tealDark;
    return InkWell(
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Row(
          children: [
            Icon(
              item.icon,
              size: 24,
              color: item.isDanger ? Colors.red.shade700 : AppColors.teal,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                item.title,
                style: TextStyle(
                  color: color,
                  fontSize: 16,
                  fontWeight: item.isDanger ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (!item.isDanger)
              const Icon(Icons.chevron_right, color: AppColors.tealMuted),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// رقم إحصائي واحد: أيقونة + قيمة + اسم.
class ProfileStat {
  final IconData icon;
  final String label;
  final String value;

  const ProfileStat({
    required this.icon,
    required this.label,
    required this.value,
  });
}

/// كارت أبيض فيه الإحصائيات جنب بعض بفواصل. القائمة تجي من برا.
class ProfileStatsCard extends StatelessWidget {
  final List<ProfileStat> stats;

  const ProfileStatsCard({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < stats.length; i++) {
      if (i > 0) {
        children.add(
          Container(width: 1, height: 64, color: AppColors.cardBorder),
        );
      }
      children.add(Expanded(child: _StatItem(stat: stats[i])));
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.teal.withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(children: children),
    );
  }
}

class _StatItem extends StatelessWidget {
  final ProfileStat stat;

  const _StatItem({required this.stat});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: AppColors.mintSoft,
            shape: BoxShape.circle,
          ),
          child: Icon(stat.icon, size: 20, color: AppColors.teal),
        ),
        const SizedBox(height: 6),
        Text(
          stat.value,
          style: const TextStyle(
            color: AppColors.tealDark,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          stat.label,
          style: const TextStyle(color: AppColors.tealMuted, fontSize: 12),
        ),
      ],
    );
  }
}

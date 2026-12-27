import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// شرائح تصنيفات أفقية. الشريحة المختارة تتلون بالأخضر.
/// القائمة والمختار والوظيفة تجي من برا، فنفس الـ component يخدم أي فلتر.
class CategoryFilterBar extends StatelessWidget {
  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelected;

  const CategoryFilterBar({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: 44,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (_, i) => _FilterChip(
            label: categories[i],
            isSelected: categories[i] == selected,
            onTap: () => onSelected(categories[i]),
          ),
        ),
      ),
    );
  }
}

/// شريحة واحدة: أخضر ممتلئ لو مختارة، وأبيض بحدود لو لا.
class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.teal : Colors.white,
      shape: StadiumBorder(
        side: BorderSide(
          color: isSelected ? AppColors.teal : AppColors.cardBorder,
          width: 1.5,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.tealDark,
              fontSize: 15,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

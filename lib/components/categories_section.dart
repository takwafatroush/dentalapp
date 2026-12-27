import 'package:flutter/material.dart';

import '../Classes/service_category.dart';
import '../theme/colors.dart';
import 'home_header.dart';

/// قسم "Categories": عنوان + صف دوائر. الضغط على دائرة ينفذ onSelected.
class CategoriesSection extends StatelessWidget {
  final List<ServiceCategory> categories;
  final ValueChanged<ServiceCategory> onSelected;

  const CategoriesSection({
    super.key,
    required this.categories,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SectionHeader(title: 'Categories'),
        const SizedBox(height: 14),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: categories
                  .map(
                    (c) => Expanded(
                      child: _CategoryItem(
                        category: c,
                        onTap: () => onSelected(c),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }
}

/// دائرة واحدة: أيقونة داخل دائرة ومعاها اسم تحتها.
class _CategoryItem extends StatelessWidget {
  final ServiceCategory category;
  final VoidCallback onTap;

  const _CategoryItem({required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.mint,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.cardBorder, width: 1.5),
            ),
            child: Image.asset(
              category.image,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.medical_services_outlined,
                color: AppColors.teal,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            category.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.tealDark,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

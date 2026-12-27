import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// الهيدر الأخضر لشاشة المفضلة: عنوان + مفتاح تبديل (Services / Doctors) + العدد.
/// كل شي يجي من برا، والـ component ما يعرف شي عن الخدمات أو الدكاترة.
class FavoritesTopBar extends StatelessWidget {
  final String title;
  final List<String> tabs;
  final int selectedTab;
  final ValueChanged<int> onTabChanged;
  final String countText;
  final VoidCallback? onBack;

  const FavoritesTopBar({
    super.key,
    required this.title,
    required this.tabs,
    required this.selectedTab,
    required this.onTabChanged,
    required this.countText,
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
          20,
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.favorite_border,
                        color: Colors.white,
                        size: 26,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
            const SizedBox(height: 14),
            _SegmentedTabs(
              labels: tabs,
              selected: selectedTab,
              onChanged: onTabChanged,
            ),
            const SizedBox(height: 12),
            Text(
              countText,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

/// مفتاح التبديل: المختار كبسولة بيضاء بكتابة خضراء، والباقي شفاف بكتابة بيضاء.
class _SegmentedTabs extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  const _SegmentedTabs({
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.22),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final isSelected = i == selected;
          return Expanded(
            child: Material(
              color: isSelected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(26),
              child: InkWell(
                borderRadius: BorderRadius.circular(26),
                onTap: () => onChanged(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isSelected ? AppColors.teal : Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

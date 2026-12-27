import 'package:flutter/material.dart';

import '../theme/colors.dart';
import 'segmented_tabs.dart';

/// الهيدر الأخضر لشاشة الحجوزات: عنوان + زر حجز جديد + تبويبات + عدد.
/// زر الحجز يظهر بس لو اتمررت له وظيفة (يعني المستخدم عنده صلاحية الحجز).
class BookingsTopBar extends StatelessWidget {
  final String title;
  final List<String> tabs;
  final int selectedTab;
  final ValueChanged<int> onTabChanged;
  final String countText;
  final VoidCallback? onAdd;

  const BookingsTopBar({
    super.key,
    required this.title,
    required this.tabs,
    required this.selectedTab,
    required this.onTabChanged,
    required this.countText,
    this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
              const SizedBox(width: 48),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.confirmation_number_outlined,
                      color: Colors.white,
                      size: 26,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        title,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 48,
                child: onAdd == null
                    ? null
                    : IconButton(
                        tooltip: 'Book appointment',
                        onPressed: onAdd,
                        icon: const Icon(
                          Icons.edit_calendar_outlined,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SegmentedTabs(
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
    );
  }
}

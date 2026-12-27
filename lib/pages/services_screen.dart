import 'package:flutter/material.dart';

import '../components/category_filter_bar.dart';
import '../components/service_list_card.dart';
import '../components/services_top_bar.dart';
import '../controllers/favorites_manager.dart';
import '../controllers/service_manager.dart';
import '../theme/colors.dart';

/// شاشة الخدمات: الخدمات من قاعدة البيانات (ServiceManager).
/// لما الأدمن يضيف أو يحذف خدمة، الشاشة والشرائح تتحدث لوحدها.
class ServicesScreen extends StatefulWidget {
  final VoidCallback onBook;
  final FavoritesManager favorites;
  final ServiceManager services;

  const ServicesScreen({
    super.key,
    required this.onBook,
    required this.favorites,
    required this.services,
  });

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  String _query = '';
  String _category = ServiceManager.allCategories;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.services, widget.favorites]),
      builder: (context, _) {
        final filters = widget.services.filters;
        // لو التصنيف المختار اختفى (انحذفت خدماته)، نرجع للكل
        final selected = filters.contains(_category)
            ? _category
            : ServiceManager.allCategories;
        final items = widget.services.services
            .where((s) => s.inCategory(selected) && s.matches(_query))
            .toList();

        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.mint, Colors.white],
            ),
          ),
          child: Column(
            children: [
              ServicesTopBar(
                title: 'Dental Services',
                subtitle: 'Explore treatments & specialized dental care',
                onSearchChanged: (text) => setState(() => _query = text),
                onCalendarPressed: widget.onBook,
              ),
              const SizedBox(height: 14),
              CategoryFilterBar(
                categories: filters,
                selected: selected,
                onSelected: (c) => setState(() => _category = c),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: items.isEmpty
                    ? const _EmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (_, i) => ServiceListCard(
                          service: items[i],
                          onBook: widget.onBook,
                          isFavorite: widget.favorites.isFavorite(items[i]),
                          onToggleFavorite: () =>
                              widget.favorites.toggle(items[i]),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// تظهر لما البحث أو الفلتر ما يلقى أي خدمة.
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off, size: 56, color: AppColors.tealMuted),
          SizedBox(height: 12),
          Text(
            'No services found',
            style: TextStyle(
              color: AppColors.tealMuted,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

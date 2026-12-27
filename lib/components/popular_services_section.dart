import 'package:flutter/material.dart';

import '../Classes/clinic_service.dart';
import '../controllers/favorites_manager.dart';
import '../theme/colors.dart';
import 'home_header.dart';
import 'service_card.dart';

/// قسم "Popular Services": عنوان + قائمة كروت تتسحب أفقياً.
/// الخدمات والمفضلة والوظائف تجي من برا.
class PopularServicesSection extends StatelessWidget {
  final List<ClinicService> services;
  final FavoritesManager favorites;
  final ValueChanged<ClinicService> onAdd;
  final VoidCallback? onSeeAll;

  const PopularServicesSection({
    super.key,
    required this.services,
    required this.favorites,
    required this.onAdd,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionHeader(title: 'Popular Services', onSeeAll: onSeeAll),
        const SizedBox(height: 12),
        if (services.isEmpty)
          const _EmptyMessage()
        else
          SizedBox(
            height: 250,
            // نسمع الـ manager عشان القلوب تتحدث لما تتغير المفضلة
            child: ListenableBuilder(
              listenable: favorites,
              builder: (context, _) => ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                itemCount: services.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (_, i) => Align(
                  alignment: Alignment.topCenter,
                  child: ServiceCard(
                    service: services[i],
                    onAdd: () => onAdd(services[i]),
                    isFavorite: favorites.isFavorite(services[i]),
                    onToggleFavorite: () => favorites.toggle(services[i]),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// تظهر لما البحث ما يلقى أي خدمة.
class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Text(
        'No services match your search',
        style: TextStyle(color: AppColors.tealMuted, fontSize: 15),
      ),
    );
  }
}

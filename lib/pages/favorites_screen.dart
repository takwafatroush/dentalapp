import 'package:flutter/material.dart';

import '../Classes/clinic_service.dart';
import '../Classes/doctor.dart';
import '../components/category_filter_bar.dart';
import '../components/doctor_card.dart';
import '../components/favorite_card.dart';
import '../components/favorites_top_bar.dart';
import '../controllers/appointmentcontrol.dart';
import '../controllers/favorites_manager.dart';
import '../controllers/service_manager.dart';
import '../data/doctor_photos.dart';
import '../theme/colors.dart';

/// شاشة المفضلة: تبويب Services وتبويب Doctors.
/// الخدمات والدكاترة من القاعدة، فلو انحذف أحدهم يختفي من المفضلة تلقائياً.
class FavoritesScreen extends StatefulWidget {
  final FavoritesManager favorites;
  final AppointmentManager manager; // مصدر قائمة الدكاترة
  final ServiceManager services; // مصدر قائمة الخدمات
  final VoidCallback onBook;

  const FavoritesScreen({
    super.key,
    required this.favorites,
    required this.manager,
    required this.services,
    required this.onBook,
  });

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  static const List<String> _tabs = ['Services', 'Doctors'];

  int _tab = 0; // 0 = Services، 1 = Doctors
  String _category = ServiceManager.allCategories;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.favorites,
        widget.manager,
        widget.services,
      ]),
      builder: (context, _) {
        final savedServices = widget.favorites.pick(widget.services.services);
        final savedDoctors = widget.favorites.pickDoctors(
          widget.manager.doctors,
        );

        final filters = widget.services.filters;
        final selected = filters.contains(_category)
            ? _category
            : ServiceManager.allCategories;
        final services = savedServices
            .where((s) => s.inCategory(selected))
            .toList();
        final total = _tab == 0 ? savedServices.length : savedDoctors.length;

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
              FavoritesTopBar(
                title: 'Favorites',
                tabs: _tabs,
                selectedTab: _tab,
                onTabChanged: (i) => setState(() => _tab = i),
                countText: 'Favorites ($total)',
              ),
              if (_tab == 0) ...[
                const SizedBox(height: 14),
                CategoryFilterBar(
                  categories: filters,
                  selected: selected,
                  onSelected: (c) => setState(() => _category = c),
                ),
              ],
              const SizedBox(height: 8),
              Expanded(
                child: _tab == 0
                    ? _servicesBody(services, savedServices.isEmpty)
                    : _doctorsBody(savedDoctors),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _servicesBody(List<ClinicService> items, bool nothingSaved) {
    if (nothingSaved) {
      return const _EmptyState(
        icon: Icons.favorite_border,
        title: 'No favorites yet',
        hint: 'Tap the heart on any service to save it here',
      );
    }
    if (items.isEmpty) {
      return const _EmptyState(
        icon: Icons.search_off,
        title: 'No favorites in this category',
        hint: 'Try another category',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (_, i) => FavoriteCard(
        service: items[i],
        onRemove: () => widget.favorites.toggle(items[i]),
        onBook: widget.onBook,
      ),
    );
  }

  Widget _doctorsBody(List<Doctor> doctors) {
    if (doctors.isEmpty) {
      return const _EmptyState(
        icon: Icons.medical_services_outlined,
        title: 'No favorite doctors yet',
        hint: 'Tap the heart on any doctor to save them here',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      itemCount: doctors.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (_, i) => DoctorCard(
        doctor: doctors[i],
        photo: doctorPhoto(doctors[i].email),
        isFavorite: true,
        onToggleFavorite: () => widget.favorites.toggleDoctor(doctors[i]),
        onBook: widget.onBook,
      ),
    );
  }
}

/// رسالة تظهر لما ما فيه شي يتعرض.
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String hint;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.tealMuted),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.tealDark,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.tealMuted, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

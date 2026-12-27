import 'package:flutter/material.dart';

import '../Classes/clinic_service.dart';
import '../Classes/service_category.dart';
import '../components/categories_section.dart';
import '../components/home_top_bar.dart';
import '../components/offers_section.dart';
import '../components/our_doctors_section.dart';
import '../components/popular_services_section.dart';
import '../components/video_card.dart';
import '../controllers/appointmentcontrol.dart';
import '../controllers/favorites_manager.dart';
import '../controllers/service_manager.dart';
import '../data/doctor_photos.dart';
import '../data/homedata.dart';
import '../theme/colors.dart';

/// الشاشة الرئيسية: تجمع الأقسام (components) وتربط البحث والتصنيفات.
/// الخدمات والدكاترة من القاعدة. كل ضغطة تنفذ وظيفة تجيها من برا.
class HomeScreen extends StatefulWidget {
  final VoidCallback onBook;
  final VoidCallback onSeeAllServices;
  final VoidCallback onSeeAllDoctors;
  final FavoritesManager favorites;
  final AppointmentManager manager; // مصدر قائمة الدكاترة
  final ServiceManager services; // مصدر قائمة الخدمات

  const HomeScreen({
    super.key,
    required this.onBook,
    required this.onSeeAllServices,
    required this.onSeeAllDoctors,
    required this.favorites,
    required this.manager,
    required this.services,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';
  String? _category; // التصنيف المختار (null = ما فيه)

  /// أول 3 خدمات بعد تطبيق البحث والتصنيف.
  /// نطبق البحث والتصنيف على كل الخدمات، وبعدها نعرض أول 3 نتائج.
  /// نطبق البحث والتصنيف على كل الخدمات.
  List<ClinicService> _visibleServices(List<ClinicService> all) => all
      .where(
        (s) =>
            s.matches(_query) && (_category == null || s.matches(_category!)),
      )
      .toList();

  void _toggleCategory(ServiceCategory c) {
    setState(() => _category = _category == c.label ? null : c.label);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.mint, Colors.white],
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            HomeTopBar(
              welcomeText: 'Welcome to',
              clinicName: 'Dental Clinic',
              onSearchChanged: (text) => setState(() => _query = text),
              onCalendarPressed: widget.onBook,
            ),
            const SizedBox(height: 20),
            ListenableBuilder(
              listenable: widget.services,
              builder: (context, _) => PopularServicesSection(
                services: _visibleServices(widget.services.services),
                favorites: widget.favorites,
                onAdd: (_) => widget.onBook(),
                onSeeAll: widget.onSeeAllServices,
              ),
            ),
            if (_category != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: InputChip(
                    label: Text('Filter: $_category'),
                    onDeleted: () => setState(() => _category = null),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            CategoriesSection(
              categories: sampleCategories,
              onSelected: _toggleCategory,
            ),
            const SizedBox(height: 24),
            // الدكاترة من القاعدة، والقسم يختفي لو البحث ما يلقى أحد
            ListenableBuilder(
              listenable: widget.manager,
              builder: (context, _) {
                final doctors = widget.manager.doctors
                    .where((d) => d.matches(_query))
                    .toList();
                if (doctors.isEmpty) return const SizedBox.shrink();
                return Column(
                  children: [
                    OurDoctorsSection(
                      doctors: doctors,
                      favorites: widget.favorites,
                      photoOf: (d) => doctorPhoto(d.email),
                      onSelected: (_) => widget.onBook(),
                      onSeeAll: widget.onSeeAllDoctors,
                    ),
                    const SizedBox(height: 24),
                  ],
                );
              },
            ),
            const VideoCard(
              title: 'Clinic Tour',
              asset: 'assets/videos/21936-322869299_medium.mp4',
            ),
            const SizedBox(height: 24),
            OffersSection(
              offers: sampleOffers,
              onSelected: (_) => widget.onBook(),
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../Classes/doctor.dart';
import '../controllers/favorites_manager.dart';
import 'doctor_mini_card.dart';
import 'home_header.dart';

/// قسم "Our Doctors" في الرئيسية: عنوان + كروت تتسحب أفقياً.
/// الدكاترة والمفضلة والوظائف تجي من برا.
class OurDoctorsSection extends StatelessWidget {
  final List<Doctor> doctors;
  final FavoritesManager favorites;
  final String Function(Doctor) photoOf;
  final ValueChanged<Doctor> onSelected;
  final VoidCallback? onSeeAll;

  const OurDoctorsSection({
    super.key,
    required this.doctors,
    required this.favorites,
    required this.photoOf,
    required this.onSelected,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionHeader(title: 'Our Doctors', onSeeAll: onSeeAll),
        const SizedBox(height: 12),
        SizedBox(
          height: 250,
          // نسمع الـ manager عشان القلوب تتحدث لما تتغير المفضلة
          child: ListenableBuilder(
            listenable: favorites,
            builder: (context, _) => ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              itemCount: doctors.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (_, i) => Align(
                alignment: Alignment.topCenter,
                child: DoctorMiniCard(
                  doctor: doctors[i],
                  photo: photoOf(doctors[i]),
                  isFavorite: favorites.isDoctorFavorite(doctors[i]),
                  onToggleFavorite: () => favorites.toggleDoctor(doctors[i]),
                  onTap: () => onSelected(doctors[i]),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
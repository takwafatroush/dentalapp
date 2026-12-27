import 'package:flutter/material.dart';

//import '../Classes/doctor.dart';
import '../components/category_filter_bar.dart';
import '../components/doctor_card.dart';
import '../components/services_top_bar.dart';
import '../controllers/appointmentcontrol.dart';
import '../controllers/favorites_manager.dart';
import '../data/doctor_photos.dart';
import '../theme/colors.dart';

/// شاشة الأطباء: الدكاترة من قاعدة البيانات (JOIN بين users و doctors).
/// البحث والفلتر بالتخصص يشتغلوا مع بعض، والقلب يتحفظ في FavoritesManager.
class DoctorsScreen extends StatefulWidget {
  final AppointmentManager manager;
  final FavoritesManager favorites;
  final VoidCallback onBook;
  final VoidCallback? onBack;

  const DoctorsScreen({
    super.key,
    required this.manager,
    required this.favorites,
    required this.onBook,
    this.onBack,
  });

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  static const String _all = 'All Doctors';

  String _query = '';
  String _specialty = _all;

  @override
  void initState() {
    super.initState();
    // نتأكد إن الدكاترة محملين من القاعدة
    widget.manager.load();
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
      // نسمع الـ manager (الدكاترة) والمفضلة
      child: ListenableBuilder(
        listenable: Listenable.merge([widget.manager, widget.favorites]),
        builder: (context, _) {
          final all = widget.manager.doctors;
          // شرائح التخصصات تتبني من الدكاترة اللي في القاعدة
          final filters = <String>[
            _all,
            ...{for (final d in all) d.specialty},
          ];
          final selected = filters.contains(_specialty) ? _specialty : _all;
          final items = all
              .where(
                (d) =>
                    (selected == _all || d.specialty == selected) &&
                    d.matches(_query),
              )
              .toList();

          return Column(
            children: [
              ServicesTopBar(
                title: 'Our Doctors',
                subtitle: 'Meet our dental specialists',
                searchHint: 'Search doctors...',
                onSearchChanged: (text) => setState(() => _query = text),
                onCalendarPressed: widget.onBook,
                onBack: widget.onBack,
              ),
              const SizedBox(height: 14),
              CategoryFilterBar(
                categories: filters,
                selected: selected,
                onSelected: (s) => setState(() => _specialty = s),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: items.isEmpty
                    ? const _EmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (_, i) => DoctorCard(
                          doctor: items[i],
                          photo: doctorPhoto(items[i].email),
                          isFavorite: widget.favorites.isDoctorFavorite(
                            items[i],
                          ),
                          onToggleFavorite: () =>
                              widget.favorites.toggleDoctor(items[i]),
                          onBook: widget.onBook,
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// تظهر لما البحث أو الفلتر ما يلقى أي دكتور.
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
            'No doctors found',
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

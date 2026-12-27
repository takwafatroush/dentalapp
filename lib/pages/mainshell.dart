import 'package:flutter/material.dart';

import '../controllers/appointmentcontrol.dart';
import '../controllers/authcontrol.dart';
import '../controllers/doctor_manager.dart';
import '../controllers/favorites_manager.dart';
import '../controllers/service_manager.dart';
import '../database/dentalDB.dart';
import '../repositories/doctor_repository.dart';
import '../repositories/favorites_repository.dart';
import '../repositories/service_repository.dart';
import '../repositories/user_repository.dart';
import '../theme/colors.dart';
import 'bookings_screen.dart';
import 'doctors_screen.dart';
import 'favorites_screen.dart';
import 'home.dart';
import 'manage_doctors_screen.dart';
import 'manage_services_screen.dart';
import 'profile_screen.dart';
import 'services_screen.dart';

/// كائن يمثل تبويب واحد في الشريط السفلي.
class AppTab {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget screen;

  const AppTab({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.screen,
  });
}

class MainShell extends StatefulWidget {
  final AuthManager auth;
  final AppointmentManager appointments;
  final VoidCallback onLogout;

  const MainShell({
    super.key,
    required this.auth,
    required this.appointments,
    required this.onLogout,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const int _servicesTab = 1;
  static const int _bookingsTab = 2;
  static const int _favoritesTab = 3;

  int _index = 0;

  /// التبويبات اللي اتفتحت (باقي التبويبات ما تتبني إلا لما نفتحها).
  final Set<int> _visited = {0};

  // الـ managers: ننشئها مرة وحدة ونشاركها بين كل الشاشات.
  late final FavoritesManager _favorites;
  late final ServiceManager _services;
  late final DoctorManager _doctorManager;

  @override
  void initState() {
    super.initState();
    final db = DatabaseHelper.instance;

    // نحمّل الدكاترة والمواعيد من القاعدة أول ما نفتح التطبيق
    widget.appointments.load();

    // مفضلات المستخدم اللي سجل دخول، والخدمات: نحملهم من القاعدة
    _favorites = FavoritesManager(FavoritesRepository(db), widget.auth)..load();
    _services = ServiceManager(ServiceRepository(db), widget.auth)..load();

    // إدارة الدكاترة (للأدمن): بعد كل عملية يحدّث قائمة الدكاترة
    _doctorManager = DoctorManager(
      DoctorRepository(db),
      UserRepository(db),
      widget.auth,
      widget.appointments,
    );
  }

  @override
  void dispose() {
    _favorites.dispose();
    _services.dispose();
    super.dispose();
  }

  void _goToTab(int i) => setState(() {
    _index = i;
    _visited.add(i);
  });

  void _logout() {
    widget.auth.logout();
    widget.onLogout();
  }

  /// شاشة الأطباء تنفتح كصفحة فوق الشريط السفلي (فيها زر رجوع).
  void _openDoctors() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (routeContext) => Scaffold(
          body: DoctorsScreen(
            manager: widget.appointments,
            favorites: _favorites,
            onBack: () => Navigator.of(routeContext).pop(),
            onBook: () {
              Navigator.of(routeContext).pop();
              _goToTab(_bookingsTab);
            },
          ),
        ),
      ),
    );
  }

  /// إدارة الدكاترة (للأدمن): تنفتح من البروفايل.
  void _openManageDoctors() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ManageDoctorsScreen(
          appointments: widget.appointments,
          manager: _doctorManager,
        ),
      ),
    );
  }

  /// إدارة الخدمات (للأدمن): تنفتح من البروفايل.
  void _openManageServices() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ManageServicesScreen(manager: _services),
      ),
    );
  }

  late final List<AppTab> _tabs = [
    AppTab(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      screen: HomeScreen(
        onBook: () => _goToTab(_bookingsTab),
        onSeeAllServices: () => _goToTab(_servicesTab),
        onSeeAllDoctors: _openDoctors,
        favorites: _favorites,
        manager: widget.appointments,
        services: _services,
      ),
    ),
    AppTab(
      label: 'Services',
      icon: Icons.format_list_bulleted,
      selectedIcon: Icons.format_list_bulleted,
      screen: ServicesScreen(
        onBook: () => _goToTab(_bookingsTab),
        favorites: _favorites,
        services: _services,
      ),
    ),
    AppTab(
      label: 'Bookings',
      icon: Icons.confirmation_number_outlined,
      selectedIcon: Icons.confirmation_number,
      screen: BookingsScreen(
        auth: widget.auth,
        manager: widget.appointments,
        services: _services,
      ),
    ),
    AppTab(
      label: 'Favorites',
      icon: Icons.favorite_border,
      selectedIcon: Icons.favorite,
      screen: FavoritesScreen(
        favorites: _favorites,
        manager: widget.appointments,
        services: _services,
        onBook: () => _goToTab(_bookingsTab),
      ),
    ),
    AppTab(
      label: 'Profile',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      screen: ProfileScreen(
        auth: widget.auth,
        manager: widget.appointments,
        favorites: _favorites,
        onOpenBookings: () => _goToTab(_bookingsTab),
        onOpenFavorites: () => _goToTab(_favoritesTab),
        onManageDoctors: _openManageDoctors,
        onManageServices: _openManageServices,
        onLogout: _logout,
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // نبني التبويب لما نفتحه بس، وبعدها يبقى محفوظ بحالته
      body: IndexedStack(
        index: _index,
        children: [
          for (var i = 0; i < _tabs.length; i++)
            _visited.contains(i) ? _tabs[i].screen : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          height: 72,
          backgroundColor: Colors.white,
          indicatorColor: AppColors.mintSoft,
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return IconThemeData(
              color: selected ? AppColors.teal : AppColors.tealMuted,
            );
          }),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? AppColors.teal : AppColors.tealMuted,
            );
          }),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _goToTab,
          destinations: _tabs
              .map(
                (t) => NavigationDestination(
                  icon: Icon(t.icon),
                  selectedIcon: Icon(t.selectedIcon),
                  label: t.label,
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

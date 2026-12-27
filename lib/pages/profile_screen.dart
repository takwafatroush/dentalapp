import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../Classes/user.dart';
import '../Classes/profile_menu_item.dart';
import '../components/profile_header.dart';
import '../components/profile_menu_section.dart';
import '../components/profile_stats_card.dart';
import '../controllers/appointmentcontrol.dart';
import '../controllers/authcontrol.dart';
import '../controllers/favorites_manager.dart';
import '../data/clinic_contact.dart';
import '../theme/colors.dart';
import '../Classes/role.dart';

/// شاشة البروفايل: كل الأرقام حقيقية (من المواعيد والمفضلة)، والأزرار تنفذ وظائف من برا.
class ProfileScreen extends StatelessWidget {
  final AuthManager auth;
  final AppointmentManager manager;
  final FavoritesManager favorites;
  final VoidCallback onOpenBookings;
  final VoidCallback onOpenFavorites;
  final VoidCallback onLogout;
  final VoidCallback onManageDoctors;
  final VoidCallback onManageServices;

  const ProfileScreen({
    super.key,
    required this.auth,
    required this.manager,
    required this.favorites,
    required this.onOpenBookings,
    required this.onOpenFavorites,
    required this.onLogout,
    required this.onManageDoctors,
    required this.onManageServices,
  });

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  /// رقم المستخدم بصيغة #DE-00007 (يتحسب من رقمه في القاعدة).
  String _userId(AppUser user) =>
      '#DE-${(user.id ?? 0).toString().padLeft(5, '0')}';

  void _showSheet(BuildContext context, String title, List<Widget> children) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppColors.tealDark,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  void _showPersonalInfo(BuildContext context, AppUser user) {
    _showSheet(context, 'Personal Information', [
      _InfoRow('Name', user.name),
      _InfoRow('Email', user.email),
      _InfoRow('Role', _capitalize(user.userRole.name)),
      _InfoRow('User ID', _userId(user)),
    ]);
  }

  void _showHelp(BuildContext context) {
    _showSheet(context, 'Help & Support', [
      const _ContactRow(
        icon: Icons.location_on_outlined,
        text: ClinicContact.address,
      ),
      for (final p in ClinicContact.phones)
        _ContactRow(icon: Icons.phone_outlined, text: p),
      for (final e in ClinicContact.emails)
        _ContactRow(icon: Icons.email_outlined, text: e),
      for (final h in ClinicContact.hours)
        _ContactRow(icon: Icons.access_time, text: h, copyable: false),
      const SizedBox(height: 8),
      const Text(
        'Tap an address, phone or email to copy it',
        style: TextStyle(color: AppColors.tealMuted, fontSize: 13),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;
    if (user == null) return const SizedBox.shrink();

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.mint, Colors.white],
        ),
      ),
      // نسمع المواعيد والمفضلة: الأرقام تتحدث لوحدها
      child: ListenableBuilder(
        listenable: Listenable.merge([manager, favorites]),
        builder: (context, _) {
          final all = manager.appointments;
          final visits = all.where((a) => a.isPast && a.isConfirmed).length;
          final saved = favorites.count + favorites.doctorCount;

          return SingleChildScrollView(
            child: Column(
              children: [
                // الكارت يتداخل مع الهيدر: ينحط بـ Positioned فوق Stack
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Column(
                      children: [
                        ProfileHeader(
                          name: user.name,
                          subtitle: 'ID: ${_userId(user)}  •  ${user.email}',
                          badge: _capitalize(user.userRole.name),
                        ),
                        const SizedBox(height: 48),
                      ],
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 0,
                      child: ProfileStatsCard(
                        stats: [
                          ProfileStat(
                            icon: Icons.calendar_month_outlined,
                            label: 'Appointments',
                            value: '${all.length}',
                          ),
                          ProfileStat(
                            icon: Icons.check_circle_outline,
                            label: 'Visits',
                            value: '$visits',
                          ),
                          ProfileStat(
                            icon: Icons.favorite_border,
                            label: 'Favorites',
                            value: '$saved',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ProfileMenuSection(
                  title: 'Account Settings',
                  items: [
                    ProfileMenuItem(
                      icon: Icons.person_outline,
                      title: 'Personal Information',
                      onTap: () => _showPersonalInfo(context, user),
                    ),
                    ProfileMenuItem(
                      icon: Icons.confirmation_number_outlined,
                      title: 'My Bookings & Appointments',
                      onTap: onOpenBookings,
                    ),
                    ProfileMenuItem(
                      icon: Icons.favorite_border,
                      title: 'My Favorites',
                      onTap: onOpenFavorites,
                    ),
                  ],
                ),
                if (user.can(Permission.manageDoctors) ||
                    user.can(Permission.manageServices)) ...[
                  const SizedBox(height: 12),
                  ProfileMenuSection(
                    title: 'Administration',
                    items: [
                      if (user.can(Permission.manageDoctors))
                        ProfileMenuItem(
                          icon: Icons.medical_services_outlined,
                          title: 'Manage Doctors',
                          onTap: onManageDoctors,
                        ),
                      if (user.can(Permission.manageServices))
                        ProfileMenuItem(
                          icon: Icons.list_alt_outlined,
                          title: 'Manage Services',
                          onTap: onManageServices,
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                ProfileMenuSection(
                  title: 'Support',
                  items: [
                    ProfileMenuItem(
                      icon: Icons.headset_mic_outlined,
                      title: 'Help & Support',
                      onTap: () => _showHelp(context),
                    ),
                    ProfileMenuItem(
                      icon: Icons.logout,
                      title: 'Log Out',
                      isDanger: true,
                      onTap: onLogout,
                    ),
                  ],
                ),
                const SizedBox(height: 28),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// سطر في نافذة المعلومات الشخصية: عنوان + قيمة.
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.tealMuted, fontSize: 15),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.tealDark,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// سطر تواصل: أيقونة + نص. الضغط ينسخ النص ويظهر علامة صح ثانية ونص.
class _ContactRow extends StatefulWidget {
  final IconData icon;
  final String text;
  final bool copyable;

  const _ContactRow({
    required this.icon,
    required this.text,
    this.copyable = true,
  });

  @override
  State<_ContactRow> createState() => _ContactRowState();
}

class _ContactRowState extends State<_ContactRow> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.copyable ? _copy : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(widget.icon, size: 22, color: AppColors.teal),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.text,
                style: const TextStyle(color: AppColors.tealDark, fontSize: 15),
              ),
            ),
            if (widget.copyable)
              Icon(
                _copied ? Icons.check : Icons.copy,
                size: 18,
                color: _copied ? AppColors.teal : AppColors.tealMuted,
              ),
          ],
        ),
      ),
    );
  }
}

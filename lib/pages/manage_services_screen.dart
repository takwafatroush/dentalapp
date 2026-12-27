import 'package:flutter/material.dart';

import '../Classes/clinic_service.dart';
import '../components/confirm_dialog.dart';
import '../components/manage_tile.dart';
import '../components/service_form_sheet.dart';
import '../controllers/appointmentcontrol.dart' show PermissionDeniedException;
import '../controllers/service_manager.dart';
import '../theme/colors.dart';

/// شاشة إدارة الخدمات (للأدمن): قائمة + إضافة + تعديل + حذف.
/// كل عملية تمر عبر ServiceManager (يتحقق من الصلاحية ويحفظ في sqflite).
class ManageServicesScreen extends StatelessWidget {
  final ServiceManager manager;

  const ManageServicesScreen({super.key, required this.manager});

  void _snack(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _add(BuildContext context) async {
    final ok = await ServiceFormSheet.show(context, manager);
    if (ok == true && context.mounted) _snack(context, 'Service added');
  }

  Future<void> _edit(BuildContext context, ClinicService service) async {
    final ok = await ServiceFormSheet.show(context, manager, service: service);
    if (ok == true && context.mounted) _snack(context, 'Service updated');
  }

  Future<void> _delete(BuildContext context, ClinicService service) async {
    final sure = await confirmAction(
      context,
      title: 'Delete service',
      message:
          'Delete ${service.name}? Existing bookings keep the service name.',
    );
    if (!sure || !context.mounted) return;
    try {
      await manager.delete(service);
      if (context.mounted) _snack(context, 'Service deleted');
    } on PermissionDeniedException catch (e) {
      if (context.mounted) _snack(context, e.message);
    }
  }

  Widget _thumb(ClinicService s) {
    final placeholder = Container(
      width: 56,
      height: 56,
      color: AppColors.mintSoft,
      child: const Icon(
        Icons.medical_services_outlined,
        color: AppColors.tealMuted,
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: s.image.isEmpty
          ? placeholder
          : Image.asset(
              s.image,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => placeholder,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mint,
      appBar: AppBar(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        title: const Text('Manage Services'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context),
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Service'),
      ),
      body: ListenableBuilder(
        listenable: manager,
        builder: (context, _) {
          final services = manager.services;
          if (services.isEmpty) {
            return const Center(
              child: Text(
                'No services yet',
                style: TextStyle(color: AppColors.tealMuted, fontSize: 18),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
            itemCount: services.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final s = services[i];
              return ManageTile(
                leading: _thumb(s),
                title: s.name,
                subtitle: '${s.category} • ${s.priceLabel}',
                onEdit: () => _edit(context, s),
                onDelete: () => _delete(context, s),
              );
            },
          );
        },
      ),
    );
  }
}

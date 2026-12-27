import 'package:flutter/material.dart';

import '../Classes/doctor.dart';
import '../components/confirm_dialog.dart';
import '../components/doctor_form_sheet.dart';
import '../components/doctor_photo.dart';
import '../components/manage_tile.dart';
import '../controllers/appointmentcontrol.dart';
import '../controllers/doctor_manager.dart';
import '../data/doctor_photos.dart';
import '../theme/colors.dart';

/// شاشة إدارة الدكاترة (للأدمن): قائمة + إضافة + تعديل + حذف.
/// الشاشة ما تحتوي منطق: كل عملية تمر عبر DoctorManager (يتحقق من الصلاحية).
class ManageDoctorsScreen extends StatefulWidget {
  final AppointmentManager appointments; // مصدر قائمة الدكاترة
  final DoctorManager manager;

  const ManageDoctorsScreen({
    super.key,
    required this.appointments,
    required this.manager,
  });

  @override
  State<ManageDoctorsScreen> createState() => _ManageDoctorsScreenState();
}

class _ManageDoctorsScreenState extends State<ManageDoctorsScreen> {
  @override
  void initState() {
    super.initState();
    widget.appointments.load();
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _add() async {
    final ok = await DoctorFormSheet.show(context, widget.manager);
    if (ok == true && mounted) _snack('Doctor added');
  }

  Future<void> _edit(Doctor doctor) async {
    final ok = await DoctorFormSheet.show(
      context,
      widget.manager,
      doctor: doctor,
    );
    if (ok == true && mounted) _snack('Doctor updated');
  }

  Future<void> _delete(Doctor doctor) async {
    final sure = await confirmAction(
      context,
      title: 'Delete doctor',
      message: 'Delete ${doctor.name}? Their appointments will be deleted too.',
    );
    if (!sure || !mounted) return;
    try {
      await widget.manager.delete(doctor);
      if (mounted) _snack('Doctor deleted');
    } on PermissionDeniedException catch (e) {
      if (mounted) _snack(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mint,
      appBar: AppBar(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        title: const Text('Manage Doctors'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Doctor'),
      ),
      body: ListenableBuilder(
        listenable: widget.appointments,
        builder: (context, _) {
          final doctors = widget.appointments.doctors;
          if (doctors.isEmpty) {
            return const Center(
              child: Text(
                'No doctors yet',
                style: TextStyle(color: AppColors.tealMuted, fontSize: 18),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
            itemCount: doctors.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final d = doctors[i];
              return ManageTile(
                leading: DoctorPhoto(
                  path: doctorPhoto(d.email),
                  width: 56,
                  height: 56,
                ),
                title: d.name,
                subtitle: '${d.specialty}\n${d.email}',
                onEdit: () => _edit(d),
                onDelete: () => _delete(d),
              );
            },
          );
        },
      ),
    );
  }
}

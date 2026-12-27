import 'package:flutter/material.dart';

import '../Classes/doctor.dart';
import '../controllers/appointmentcontrol.dart' show PermissionDeniedException;
import '../controllers/doctor_manager.dart';
import '../controllers/exceptions.dart';
import '../theme/colors.dart';
import 'appbutton.dart';
import 'auth_field.dart';

/// نافذة إضافة أو تعديل دكتور (لو doctor مش null تكون تعديل).
/// ما فيها منطق: تمرر الحقول لـ DoctorManager وتعرض أخطاءه.
class DoctorFormSheet extends StatefulWidget {
  final DoctorManager manager;
  final Doctor? doctor;

  const DoctorFormSheet({super.key, required this.manager, this.doctor});

  /// تفتح النافذة وترجع true لو الحفظ نجح.
  static Future<bool?> show(
    BuildContext context,
    DoctorManager manager, {
    Doctor? doctor,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DoctorFormSheet(manager: manager, doctor: doctor),
    );
  }

  @override
  State<DoctorFormSheet> createState() => _DoctorFormSheetState();
}

class _DoctorFormSheetState extends State<DoctorFormSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.doctor?.name ?? '',
  );
  late final TextEditingController _specialty = TextEditingController(
    text: widget.doctor?.specialty ?? '',
  );
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  bool _loading = false;
  String? _error;

  bool get _isEdit => widget.doctor != null;

  @override
  void dispose() {
    _name.dispose();
    _specialty.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (_isEdit) {
        await widget.manager.update(
          widget.doctor!,
          name: _name.text,
          specialty: _specialty.text,
        );
      } else {
        await widget.manager.add(
          name: _name.text,
          email: _email.text,
          password: _password.text,
          specialty: _specialty.text,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ValidationException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on PermissionDeniedException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          24 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEdit ? 'Edit Doctor' : 'Add Doctor',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.tealDark,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),
              AuthField(
                controller: _name,
                label: 'Doctor name',
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 14),
              AuthField(
                controller: _specialty,
                label: 'Specialty',
                icon: Icons.medical_services_outlined,
                helper: 'e.g. Orthodontist',
                action: _isEdit ? TextInputAction.done : TextInputAction.next,
              ),
              // الإيميل وكلمة السر عند الإضافة بس (ما نغيرها بالتعديل)
              if (!_isEdit) ...[
                const SizedBox(height: 14),
                AuthField(
                  controller: _email,
                  label: 'Login email',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 14),
                AuthField(
                  controller: _password,
                  label: 'Password',
                  icon: Icons.lock_outline,
                  helper: 'At least 6 characters',
                  action: TextInputAction.done,
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 14),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.red.shade800,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              AppButton(
                label: _isEdit ? 'Save Changes' : 'Add Doctor',
                isLoading: _loading,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

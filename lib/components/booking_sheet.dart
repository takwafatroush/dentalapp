import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../pages//bookingcheck.dart';
import '../Classes/clinic_service.dart';
import '../Classes/doctor.dart';
import '../controllers/appointmentcontrol.dart';
import '../controllers/service_manager.dart';
import '../theme/colors.dart';

/// نافذة حجز موعد: اختيار الخدمة والدكتور والتاريخ والوقت.
/// ما تحتوي منطق حجز: تمرر البيانات لـ AppointmentManager وتعرض أخطاءه.
class BookingSheet extends StatefulWidget {
  final AppointmentManager manager;
  final ServiceManager services;

  const BookingSheet({
    super.key,
    required this.manager,
    required this.services,
  });

  /// تفتح النافذة وترجع true لو الحجز نجح.
  static Future<bool?> show(
    BuildContext context,
    AppointmentManager manager,
    ServiceManager services,
  ) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => BookingSheet(manager: manager, services: services),
    );
  }

  @override
  State<BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<BookingSheet> {
  ClinicService? _service;
  Doctor? _doctor;
  DateTime? _date;
  TimeOfDay? _time;
  bool _loading = false;
  String? _error;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 10, minute: 0),
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _submit() async {
    if (_service == null || _doctor == null || _date == null || _time == null) {
      setState(() => _error = 'Please choose service, doctor, date and time');
      return;
    }

    final dateTime = DateTime(
      _date!.year,
      _date!.month,
      _date!.day,
      _time!.hour,
      _time!.minute,
    );
    if (dateTime.isBefore(DateTime.now())) {
      setState(() => _error = 'Appointment time must be in the future');
      return;
    }

    setState(() => _error = null);

    // نفتح صفحة Checkout، والحجز الفعلي يتم هناك
    final booked = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BookingSummaryScreen(
          manager: widget.manager,
          doctor: _doctor!,
          service: _service!,
          dateTime: dateTime,
        ),
      ),
    );
    if (booked == true && mounted) Navigator.of(context).pop(true);
  }

  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: AppColors.tealMuted),
    prefixIcon: Icon(icon, color: AppColors.teal),
    filled: true,
    fillColor: AppColors.mint,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final doctors = widget.manager.doctors;

    return Padding(
      // نرفع النافذة فوق الكيبورد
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
            const Text(
              'Book an appointment',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.tealDark,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<ClinicService>(
              value: _service,
              isExpanded: true,
              decoration: _decoration(
                'Service',
                Icons.medical_services_outlined,
              ),
              items: widget.services.services
                  .map(
                    (s) => DropdownMenuItem(
                      value: s,
                      child: Text(s.name, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (s) => setState(() => _service = s),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<Doctor>(
              value: _doctor,
              isExpanded: true,
              decoration: _decoration('Doctor', Icons.person_outline),
              items: doctors
                  .map(
                    (d) => DropdownMenuItem(
                      value: d,
                      child: Text(
                        '${d.name} - ${d.specialty}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (d) => setState(() => _doctor = d),
            ),
            const SizedBox(height: 12),
            _PickerTile(
              icon: Icons.calendar_month_outlined,
              label: 'Date',
              value: _date == null
                  ? null
                  : DateFormat('EEE, MMM dd').format(_date!),
              onTap: _pickDate,
            ),
            const SizedBox(height: 12),
            _PickerTile(
              icon: Icons.access_time,
              label: 'Time',
              value: _time?.format(context),
              onTap: _pickTime,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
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
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: _loading ? null : _submit,
                style: FilledButton.styleFrom(backgroundColor: AppColors.teal),
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Confirm booking',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// صف نضغط عليه يفتح اختيار التاريخ أو الوقت.
class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback onTap;

  const _PickerTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.mint,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.teal),
            const SizedBox(width: 12),
            Text(
              value ?? label,
              style: TextStyle(
                color: value == null ? AppColors.tealMuted : AppColors.tealDark,
                fontSize: 16,
                fontWeight: value == null ? FontWeight.w400 : FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

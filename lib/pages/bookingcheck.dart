import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:dentalapp/Classes/clinic_service.dart';
import 'package:dentalapp/Classes/doctor.dart';
import 'package:dentalapp/components/appbutton.dart';
import 'package:dentalapp/controllers/appointmentcontrol.dart';
import 'package:dentalapp/theme/colors.dart';

/// صفحة Checkout: مراجعة تفاصيل الموعد والسعر قبل التأكيد.
/// الحجز الفعلي يتم هنا عبر AppointmentManager (يتحقق من الصلاحية والوقت).
class BookingSummaryScreen extends StatefulWidget {
  final AppointmentManager manager;
  final Doctor doctor;
  final ClinicService service;
  final DateTime dateTime;

  const BookingSummaryScreen({
    super.key,
    required this.manager,
    required this.doctor,
    required this.service,
    required this.dateTime,
  });

  @override
  State<BookingSummaryScreen> createState() => _BookingSummaryScreenState();
}

class _BookingSummaryScreenState extends State<BookingSummaryScreen> {
  bool _loading = false;
  String? _error;

  Future<void> _confirm() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.manager.book(widget.doctor, widget.dateTime, widget.service);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on AppointmentException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on PermissionDeniedException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dt = widget.dateTime;

    return Scaffold(
      backgroundColor: AppColors.mint,
      appBar: AppBar(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        title: const Text('Checkout'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _SectionCard(
            title: 'Appointment details',
            children: [
              _Row('Service', widget.service.name),
              _Row('Doctor', widget.doctor.name),
              _Row('Specialty', widget.doctor.specialty),
              _Row('Date', DateFormat('EEEE, dd MMMM yyyy').format(dt)),
              _Row('Time', DateFormat('hh:mm a').format(dt)),
              if (widget.service.durationMins > 0)
                _Row('Duration', widget.service.durationLabel),
            ],
          ),
          const SizedBox(height: 16),
          const _SectionCard(
            title: 'Payment',
            children: [
              Row(
                children: [
                  Icon(Icons.radio_button_checked, color: AppColors.teal),
                  SizedBox(width: 10),
                  Icon(Icons.storefront_outlined, color: AppColors.tealDark),
                  SizedBox(width: 8),
                  Text(
                    'Pay at Clinic',
                    style: TextStyle(
                      color: AppColors.tealDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Total',
                    style: TextStyle(
                      color: AppColors.tealDark,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  widget.service.priceLabel,
                  style: const TextStyle(
                    color: AppColors.teal,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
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
          const SizedBox(height: 22),
          AppButton(
            label: 'Confirm Booking',
            isLoading: _loading,
            onPressed: _confirm,
          ),
        ],
      ),
    );
  }
}

/// كارت أبيض بعنوان وصفوف.
class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.tealDark,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

/// صف: عنوان + قيمة.
class _Row extends StatelessWidget {
  final String label;
  final String value;

  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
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

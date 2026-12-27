import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../Classes/appointment.dart';
import '../theme/colors.dart';

/// كارت موعد واحد زي التصميم.
/// كل زر يظهر بس لو اتمررت له وظيفة (الشاشة تسأل الـ manager عن الصلاحية).
class BookingCard extends StatelessWidget {
  final Appointment appointment;
  final String? priceLabel;
  final String location;
  final bool showPatient;
  final bool showDoctor;
  final VoidCallback onDetails;
  final VoidCallback? onConfirm;
  final VoidCallback? onReschedule;
  final VoidCallback? onCancel;

  const BookingCard({
    super.key,
    required this.appointment,
    required this.onDetails,
    this.priceLabel,
    this.location = '',
    this.showPatient = false,
    this.showDoctor = true,
    this.onConfirm,
    this.onReschedule,
    this.onCancel,
  });

  /// Today / Tomorrow / Wed, Nov 01
  String _dayLabel(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(dt.year, dt.month, dt.day);
    final diff = day.difference(today).inDays;
    final short = DateFormat('MMM dd').format(dt);
    if (diff == 0) return 'Today, $short';
    if (diff == 1) return 'Tomorrow, $short';
    return DateFormat('EEE, MMM dd').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final doctorLine = a.doctorSpecialty.isEmpty
        ? a.doctorName
        : '${a.doctorName} • ${a.doctorSpecialty}';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.teal.withOpacity(0.10),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // الشريط العلوي: اليوم + الحالة
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.vertical(top: Radius.circular(19)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _dayLabel(a.dateTime),
                    style: const TextStyle(
                      color: AppColors.tealDark,
                      fontSize: 15,
                    ),
                  ),
                ),
                _StatusChip(confirmed: a.isConfirmed),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a.serviceName.isEmpty ? 'Dental appointment' : a.serviceName,
                  style: const TextStyle(
                    color: AppColors.tealDark,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                if (showDoctor) _PersonLine(text: doctorLine),
                if (showPatient) _PersonLine(text: 'Patient: ${a.patientName}'),
                const SizedBox(height: 8),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: AppColors.tealMuted,
                    ),
                    Text(
                      DateFormat('EEEE, dd MMMM').format(a.dateTime),
                      style: _bodyStyle,
                    ),
                    const Text('•', style: _bodyStyle),
                    const Icon(
                      Icons.access_time,
                      size: 18,
                      color: AppColors.tealMuted,
                    ),
                    Text(
                      DateFormat('hh:mm a').format(a.dateTime),
                      style: _bodyStyle,
                    ),
                  ],
                ),
                if (priceLabel != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        priceLabel!,
                        style: const TextStyle(
                          color: AppColors.teal,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const _PayChip(),
                    ],
                  ),
                ],
                if (location.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: AppColors.tealMuted,
                      ),
                      const SizedBox(width: 6),
                      Text(location, style: _bodyStyle),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (onConfirm != null)
                      OutlinedButton(
                        onPressed: onConfirm,
                        style: _outlinedStyle,
                        child: const Text('Confirm'),
                      ),
                    if (onReschedule != null)
                      OutlinedButton(
                        onPressed: onReschedule,
                        style: _outlinedStyle,
                        child: const Text('Reschedule'),
                      ),
                    if (onCancel != null)
                      TextButton(
                        onPressed: onCancel,
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            color: AppColors.tealMuted,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    FilledButton(
                      onPressed: onDetails,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.teal,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('View Details'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const TextStyle _bodyStyle = TextStyle(
    color: AppColors.tealDark,
    fontSize: 15,
  );

  static final ButtonStyle _outlinedStyle = OutlinedButton.styleFrom(
    foregroundColor: AppColors.teal,
    side: const BorderSide(color: AppColors.teal, width: 1.5),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  );
}

/// سطر شخص: دائرة فيها أول حرف + النص.
class _PersonLine extends StatelessWidget {
  final String text;

  const _PersonLine({required this.text});

  @override
  Widget build(BuildContext context) {
    final trimmed = text.trim();
    final initial = trimmed.isEmpty
        ? '?'
        : String.fromCharCode(trimmed.runes.first);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: AppColors.mintSoft,
            child: Text(
              initial,
              style: const TextStyle(
                color: AppColors.tealDark,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.tealDark, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}

/// كبسولة الحالة: أخضر للمؤكد وبرتقالي للمعلق.
class _StatusChip extends StatelessWidget {
  final bool confirmed;

  const _StatusChip({required this.confirmed});

  @override
  Widget build(BuildContext context) {
    final fg = confirmed ? const Color(0xFF0B6B2E) : const Color(0xFF8A4B00);
    final bg = confirmed ? const Color(0xFFDDF5E4) : const Color(0xFFFFF1DC);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            confirmed ? Icons.check_circle : Icons.schedule,
            size: 16,
            color: fg,
          ),
          const SizedBox(width: 4),
          Text(
            confirmed ? 'CONFIRMED' : 'PENDING',
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

/// كبسولة "Pay at Clinic".
class _PayChip extends StatelessWidget {
  const _PayChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.credit_card_outlined,
            size: 16,
            color: AppColors.tealMuted,
          ),
          SizedBox(width: 4),
          Text(
            'Pay at Clinic',
            style: TextStyle(color: AppColors.tealMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

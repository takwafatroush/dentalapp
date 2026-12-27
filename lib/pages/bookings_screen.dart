import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../Classes/appointment.dart';
import '../Classes/role.dart';
import '../components/booking_card.dart';
import '../components/booking_sheet.dart';
import '../components/bookings_top_bar.dart';
import '../controllers/appointmentcontrol.dart';
import '../controllers/authcontrol.dart';
import '../controllers/service_manager.dart';
import '../theme/colors.dart';

/// شاشة الحجوزات: نفس الشاشة لكل الأدوار، والمحتوى والأزرار تتحدد من الصلاحيات.
/// كل العمليات تمر عبر AppointmentManager (يتحقق من الصلاحية ويحفظ في sqflite).
class BookingsScreen extends StatefulWidget {
  final AuthManager auth;
  final AppointmentManager manager;
  final ServiceManager services;

  const BookingsScreen({
    super.key,
    required this.auth,
    required this.manager,
    required this.services,
  });
  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  static const String _location = 'Janzour, Tripoli';
  static const List<String> _tabs = ['Upcoming', 'Past / History'];

  int _tab = 0; // 0 = Upcoming، 1 = Past
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await widget.manager.load();
    if (mounted) setState(() => _loading = false);
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// ننفذ العملية ونعرض رسالة النجاح أو سبب الرفض.
  Future<void> _run(Future<void> Function() action, String success) async {
    try {
      await action();
      if (mounted) _snack(success);
    } on PermissionDeniedException catch (e) {
      if (mounted) _snack(e.message);
    } on AppointmentException catch (e) {
      if (mounted) _snack(e.message);
    }
  }

  Future<void> _book() async {
    final ok = await BookingSheet.show(
      context,
      widget.manager,
      widget.services,
    );
    if (ok == true && mounted) _snack('Appointment booked');
  }

  Future<void> _reschedule(Appointment a) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: a.dateTime.isAfter(now) ? a.dateTime : now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(a.dateTime),
    );
    if (time == null || !mounted) return;

    final newTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    await _run(
      () => widget.manager.reschedule(a, newTime),
      'Appointment rescheduled',
    );
  }

  Future<void> _cancel(Appointment a) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel booking'),
        content: const Text('Are you sure you want to cancel this booking?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );
    if (sure == true) {
      await _run(() => widget.manager.cancel(a), 'Booking cancelled');
    }
  }

  /// سعر الخدمة من قائمة الخدمات (حسب الاسم)، أو null لو ما لقيناها.
  /// سعر الخدمة من الـ ServiceManager (حسب الاسم)، أو null لو الخدمة انحذفت.
  String? _priceFor(String serviceName) =>
      widget.services.priceLabelFor(serviceName);

  void _showDetails(Appointment a, bool showPatient, bool showDoctor) {
    final price = _priceFor(a.serviceName);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              a.serviceName.isEmpty ? 'Dental appointment' : a.serviceName,
              style: const TextStyle(
                color: AppColors.tealDark,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            _DetailRow('Status', a.status.label),
            if (showDoctor) _DetailRow('Doctor', a.doctorName),
            if (showDoctor && a.doctorSpecialty.isNotEmpty)
              _DetailRow('Specialty', a.doctorSpecialty),
            if (showPatient) _DetailRow('Patient', a.patientName),
            _DetailRow(
              'Date',
              DateFormat('EEEE, dd MMMM yyyy').format(a.dateTime),
            ),
            _DetailRow('Time', DateFormat('hh:mm a').format(a.dateTime)),
            if (price != null) _DetailRow('Price', price),
            _DetailRow('Location', _location),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.auth.currentUser;
    if (user == null) return const SizedBox.shrink();

    // العنوان وشكل الكروت يتحددوا من الصلاحيات، مش من اسم الدور
    final seesAll = user.can(Permission.viewAllAppointments);
    final seesAssigned = user.can(Permission.viewAssignedAppointments);
    final title = seesAll
        ? 'All Bookings'
        : seesAssigned
        ? 'My Schedule'
        : 'My Bookings';

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.mint, Colors.white],
        ),
      ),
      // نسمع الـ manager: القائمة تتحدث لوحدها بعد أي حجز أو تأكيد أو إلغاء
      child: ListenableBuilder(
        listenable: widget.manager,
        builder: (context, _) {
          final all = widget.manager.appointments;
          final upcoming = all.where((a) => !a.isPast).toList();
          final history = all.where((a) => a.isPast).toList().reversed.toList();
          final items = _tab == 0 ? upcoming : history;

          final countText = _tab == 0
              ? 'You have ${upcoming.length} upcoming '
                    'appointment${upcoming.length == 1 ? '' : 's'}'
              : '${history.length} past '
                    'appointment${history.length == 1 ? '' : 's'}';

          return Column(
            children: [
              BookingsTopBar(
                title: title,
                tabs: _tabs,
                selectedTab: _tab,
                onTabChanged: (i) => setState(() => _tab = i),
                countText: countText,
                // زر الحجز يظهر بس لو المستخدم عنده صلاحية الحجز
                onAdd: widget.manager.canBook ? _book : null,
              ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: widget.manager.load,
                        child: items.isEmpty
                            ? ListView(
                                children: [_EmptyState(isUpcoming: _tab == 0)],
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  20,
                                  20,
                                  24,
                                ),
                                itemCount: items.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 16),
                                itemBuilder: (_, i) {
                                  final a = items[i];
                                  final showPatient = seesAll || seesAssigned;
                                  final showDoctor = !seesAssigned;
                                  final m = widget.manager;
                                  return BookingCard(
                                    appointment: a,
                                    priceLabel: _priceFor(a.serviceName),
                                    location: _location,
                                    showPatient: showPatient,
                                    showDoctor: showDoctor,
                                    onDetails: () => _showDetails(
                                      a,
                                      showPatient,
                                      showDoctor,
                                    ),
                                    // الأزرار تظهر بس لو الـ manager يسمح
                                    onConfirm: m.canConfirm(a)
                                        ? () => _run(
                                            () => m.confirm(a),
                                            'Booking confirmed',
                                          )
                                        : null,
                                    onReschedule: m.canReschedule(a)
                                        ? () => _reschedule(a)
                                        : null,
                                    onCancel: m.canCancel(a)
                                        ? () => _cancel(a)
                                        : null,
                                  );
                                },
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

/// سطر في نافذة التفاصيل: عنوان + قيمة.
class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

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

/// تظهر لما ما يكون في مواعيد.
class _EmptyState extends StatelessWidget {
  final bool isUpcoming;

  const _EmptyState({required this.isUpcoming});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 80),
      child: Column(
        children: [
          const Icon(Icons.event_busy, size: 60, color: AppColors.tealMuted),
          const SizedBox(height: 12),
          Text(
            isUpcoming ? 'No upcoming bookings' : 'No past bookings',
            style: const TextStyle(
              color: AppColors.tealDark,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

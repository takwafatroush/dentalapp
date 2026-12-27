import 'package:flutter/material.dart';

import '../Classes/clinic_service.dart';
import '../controllers/appointmentcontrol.dart' show PermissionDeniedException;
import '../controllers/exceptions.dart';
import '../controllers/service_manager.dart';
import '../theme/colors.dart';
import 'appbutton.dart';
import 'auth_field.dart';

/// الصور المتاحة للخدمة (الأدمن يختار منها، لأن التطبيق ما فيه رفع صور).
const Map<String, String> _imageOptions = {
  'No image': '',
  'Whitening': 'assets/images/TeethWhitening.jpg',
  'Cleaning': 'assets/images/TeethClean.jpg',
  'Implants': 'assets/images/tdg-philippines-uTUsnv_UCSQ-unsplash.jpg',
  'Braces': 'assets/images/pexels-cedric-fauntleroy-4269700.jpg',
  'Kids': 'assets/images/pexels-theplanetx-8224633.jpg',
  'Checkup': 'assets/images/Teethcheckup.jpg',
};

/// نافذة إضافة أو تعديل خدمة (لو service مش null تكون تعديل).
class ServiceFormSheet extends StatefulWidget {
  final ServiceManager manager;
  final ClinicService? service;

  const ServiceFormSheet({super.key, required this.manager, this.service});

  /// تفتح النافذة وترجع true لو الحفظ نجح.
  static Future<bool?> show(
    BuildContext context,
    ServiceManager manager, {
    ClinicService? service,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ServiceFormSheet(manager: manager, service: service),
    );
  }

  @override
  State<ServiceFormSheet> createState() => _ServiceFormSheetState();
}

class _ServiceFormSheetState extends State<ServiceFormSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.service?.name ?? '',
  );
  late final TextEditingController _category = TextEditingController(
    text: widget.service?.category ?? '',
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.service?.description ?? '',
  );
  late final TextEditingController _price = TextEditingController(
    text: widget.service == null ? '' : _formatNumber(widget.service!.price),
  );
  late final TextEditingController _duration = TextEditingController(
    text: widget.service == null || widget.service!.durationMins == 0
        ? ''
        : '${widget.service!.durationMins}',
  );

  late String _image = _imageOptions.containsValue(widget.service?.image)
      ? widget.service!.image
      : '';

  bool _loading = false;
  String? _error;

  bool get _isEdit => widget.service != null;

  static String _formatNumber(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    _description.dispose();
    _price.dispose();
    _duration.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final price = double.tryParse(_price.text.trim());
    if (price == null || price < 0) {
      setState(() => _error = 'Please enter a valid price');
      return;
    }
    final durationText = _duration.text.trim();
    final duration = durationText.isEmpty ? 0 : int.tryParse(durationText);
    if (duration == null || duration < 0) {
      setState(() => _error = 'Please enter a valid duration in minutes');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final old = widget.service;
    final service = old == null
        ? ClinicService(
            name: _name.text.trim(),
            price: price,
            image: _image,
            category: _category.text.trim(),
            description: _description.text.trim(),
            durationMins: duration,
          )
        : old.copyWith(
            name: _name.text.trim(),
            price: price,
            image: _image,
            category: _category.text.trim(),
            description: _description.text.trim(),
            durationMins: duration,
          );

    try {
      if (old == null) {
        await widget.manager.add(service);
      } else {
        await widget.manager.update(service);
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
                _isEdit ? 'Edit Service' : 'Add Service',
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
                label: 'Service name',
                icon: Icons.medical_services_outlined,
              ),
              const SizedBox(height: 14),
              AuthField(
                controller: _category,
                label: 'Category',
                icon: Icons.category_outlined,
                helper: 'e.g. Cosmetic, Preventive, Orthodontics',
              ),
              const SizedBox(height: 14),
              AuthField(
                controller: _description,
                label: 'Description',
                icon: Icons.notes_outlined,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: AuthField(
                      controller: _price,
                      label: 'Price (LD)',
                      icon: Icons.payments_outlined,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AuthField(
                      controller: _duration,
                      label: 'Minutes',
                      icon: Icons.access_time,
                      keyboardType: TextInputType.number,
                      action: TextInputAction.done,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _image,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Image',
                  labelStyle: const TextStyle(color: AppColors.tealMuted),
                  prefixIcon: const Icon(
                    Icons.image_outlined,
                    color: AppColors.teal,
                  ),
                  filled: true,
                  fillColor: AppColors.mint,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: _imageOptions.entries
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e.value, child: Text(e.key)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _image = v ?? ''),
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
              const SizedBox(height: 20),
              AppButton(
                label: _isEdit ? 'Save Changes' : 'Add Service',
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

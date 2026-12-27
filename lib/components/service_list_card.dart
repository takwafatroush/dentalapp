import 'package:flutter/material.dart';

import '../Classes/clinic_service.dart';
import '../theme/colors.dart';

/// كارت خدمة أفقي: صورة + تصنيف + اسم + وصف + تقييم + سعر + زر Book.
/// الخدمة وحالة القلب والوظائف كلها تجي من برا، فالكارت ما يحفظ شي بنفسه.
class ServiceListCard extends StatelessWidget {
  final ClinicService service;
  final VoidCallback onBook;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  const ServiceListCard({
    super.key,
    required this.service,
    required this.onBook,
    this.isFavorite = false,
    this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final s = service;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.teal.withOpacity(0.10),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                s.image,
                width: 100,
                height: 110,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 100,
                  height: 110,
                  color: AppColors.mintSoft,
                  child: const Icon(
                    Icons.image_not_supported_outlined,
                    color: AppColors.tealMuted,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: _CategoryTag(label: s.category)),
                      if (onToggleFavorite != null)
                        InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onToggleFavorite,
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 22,
                              color: isFavorite
                                  ? Colors.red.shade600
                                  : AppColors.tealMuted,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.tealDark,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    s.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.tealMuted,
                      fontSize: 13,
                      height: 1.3,
                    ),
                  ),
                  if (s.hasRating) ...[
                    const SizedBox(height: 4),
                    _RatingLine(service: s),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.priceLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.teal,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      _BookButton(onPressed: onBook),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// شريحة التصنيف الصغيرة (Cosmetic، Preventive...).
class _CategoryTag extends StatelessWidget {
  final String label;

  const _CategoryTag({required this.label});

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.mintSoft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.tealDark,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// سطر التقييم والمدة: ★ 4.9 (124) • ⏱ 45 mins
class _RatingLine extends StatelessWidget {
  final ClinicService service;

  const _RatingLine({required this.service});

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(color: AppColors.tealDark, fontSize: 13);
    return Row(
      children: [
        const Icon(Icons.star, size: 16, color: AppColors.star),
        const SizedBox(width: 3),
        Text(
          '${service.rating}',
          style: style.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(' (${service.reviewCount})', style: style),
        const Text('  •  ', style: style),
        const Icon(Icons.access_time, size: 14, color: AppColors.tealMuted),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            service.durationLabel,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }
}

/// زر "+ Book" الأخضر.
class _BookButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _BookButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.teal,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onPressed,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add, size: 16, color: Colors.white),
              SizedBox(width: 2),
              Text(
                'Book',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

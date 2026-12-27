import 'package:flutter/material.dart';

import '../Classes/clinic_service.dart';
import '../theme/colors.dart';

/// كارت خدمة في شاشة المفضلة: صورة + تصنيف + اسم + تقييم + سعر + Book Now.
/// الخدمة والوظائف تجي من برا.
class FavoriteCard extends StatelessWidget {
  final ClinicService service;
  final VoidCallback onRemove;
  final VoidCallback onBook;

  const FavoriteCard({
    super.key,
    required this.service,
    required this.onRemove,
    required this.onBook,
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
                height: 115,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 100,
                  height: 115,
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
                      Expanded(
                        child: Text(
                          s.category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.tealMuted,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      // القلب الأحمر: الضغط عليه يشيل الخدمة من المفضلة
                      InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onRemove,
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: Icon(
                            Icons.favorite,
                            size: 26,
                            color: Colors.red.shade600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    s.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.tealDark,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  if (s.hasRating) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 18, color: AppColors.star),
                        const SizedBox(width: 3),
                        Text(
                          '${s.rating}',
                          style: const TextStyle(
                            color: AppColors.tealDark,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            ' (${s.reviewCount} reviews)',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.tealMuted,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.priceLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.teal,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      _BookNowButton(onPressed: onBook),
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

/// زر "Book Now": أبيض بحدود وكتابة خضراء.
class _BookNowButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _BookNowButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.teal,
        side: const BorderSide(color: AppColors.teal, width: 1.5),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        minimumSize: const Size(0, 36),
      ),
      child: const Text(
        'Book Now',
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    );
  }
}

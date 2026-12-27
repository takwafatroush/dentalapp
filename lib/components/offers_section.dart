import 'package:flutter/material.dart';

import '../Classes/special_offer.dart';
import '../theme/colors.dart';
import 'home_header.dart';

/// قسم "Special Offers": عنوان + بانرات عروض تتسحب أفقياً.
/// عرض الكارت يتحدد من عرض الشاشة، فما ينحت على أي جهاز.
class OffersSection extends StatelessWidget {
  final List<SpecialOffer> offers;
  final ValueChanged<SpecialOffer> onSelected;
  final VoidCallback? onSeeAll;

  const OffersSection({
    super.key,
    required this.offers,
    required this.onSelected,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    // نترك 60 بكسل عشان طرف الكارت اللي بعده يبان (يعني القائمة تتسحب)
    final cardWidth = MediaQuery.of(context).size.width - 60;

    return Column(
      children: [
        SectionHeader(title: 'Special Offers', onSeeAll: onSeeAll),
        const SizedBox(height: 12),
        SizedBox(
          height: 172,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            itemCount: offers.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (_, i) => _OfferCard(
              offer: offers[i],
              width: cardWidth,
              onTap: () => onSelected(offers[i]),
            ),
          ),
        ),
      ],
    );
  }
}

/// بانر عرض واحد: النص يأخذ المساحة المتبقية، والصورة ثابتة على اليمين.
class _OfferCard extends StatelessWidget {
  final SpecialOffer offer;
  final double width;
  final VoidCallback onTap;

  const _OfferCard({
    required this.offer,
    required this.width,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: width,
        child: Material(
          color: AppColors.teal,
          borderRadius: BorderRadius.circular(22),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Ink(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.teal, Color(0xFF3AA69C)],
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // النص: Expanded يعني ياخذ كل المساحة اللي ما ياخذها الصورة
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            offer.tag,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 2),
                          // FittedBox يصغر العنوان لو كان أعرض من المكان
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              offer.title,
                              maxLines: 1,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            offer.details,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // الصورة: عرض ثابت 140، وتملأ الارتفاع كله
                  SizedBox(
                    width: 140,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(70),
                      ),
                      child: Image.asset(
                        offer.image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Container(color: AppColors.mintSoft),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

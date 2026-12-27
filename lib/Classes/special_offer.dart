/// عرض خاص (يظهر في بانر أخضر مع صورة).
class SpecialOffer {
  final String tag; // مثل: Special deal
  final String title; // مثل: 25% OFF
  final String details; // مثل: Hollywood Smile • 500 LD
  final String image;

  const SpecialOffer({
    required this.tag,
    required this.title,
    required this.details,
    required this.image,
  });
}

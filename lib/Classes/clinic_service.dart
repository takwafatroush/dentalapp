/// خدمة تقدمها العيادة (تتخزن في جدول services).
class ClinicService {
  final int? id;
  final String name;
  final String image; // مسار الصورة (ممكن يكون فاضي)
  final String category; // مثل: Cosmetic
  final String description;
  final double rating;
  final int reviewCount;
  final int durationMins;
  final String pricePrefix; // مثل: "From " قبل السعر
  final String? priceNote; // نص بدل السعر، مثل: Consultation Free
  final double _price; // private: نقراه عبر getter

  const ClinicService({
    this.id,
    required this.name,
    required double price,
    required this.image,
    this.category = '',
    this.description = '',
    this.rating = 0,
    this.reviewCount = 0,
    this.durationMins = 0,
    this.pricePrefix = '',
    this.priceNote,
  }) : assert(price >= 0),
       _price = price;

  double get price => _price;

  /// السعر كنص للعرض: 250 LD أو From 1200 LD أو Consultation Free
  String get priceLabel {
    final note = priceNote;
    if (note != null && note.isNotEmpty) return note;
    return '$pricePrefix${_price.toStringAsFixed(0)} LD';
  }

  String get durationLabel => '$durationMins mins';

  bool get hasRating => rating > 0;

  /// هل الخدمة ضمن التصنيف؟ ("All Services" تعني الكل)
  bool inCategory(String selected) =>
      selected == 'All Services' ||
      category.toLowerCase() == selected.toLowerCase();

  /// هل الخدمة تطابق كلمة البحث؟ (الاسم أو التصنيف أو الوصف)
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return q.isEmpty ||
        name.toLowerCase().contains(q) ||
        category.toLowerCase().contains(q) ||
        description.toLowerCase().contains(q);
  }

  /// نسخة بقيم معدلة (الكائن نفسه ما يتغير). نستعملها في التعديل.
  ClinicService copyWith({
    String? name,
    double? price,
    String? image,
    String? category,
    String? description,
    int? durationMins,
  }) => ClinicService(
    id: id,
    name: name ?? this.name,
    price: price ?? _price,
    image: image ?? this.image,
    category: category ?? this.category,
    description: description ?? this.description,
    durationMins: durationMins ?? this.durationMins,
    rating: rating,
    reviewCount: reviewCount,
    pricePrefix: pricePrefix,
    priceNote: priceNote,
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'image': image,
    'category': category,
    'description': description,
    'rating': rating,
    'review_count': reviewCount,
    'duration_mins': durationMins,
    'price': _price,
    'price_prefix': pricePrefix,
    'price_note': priceNote,
  };

  factory ClinicService.fromMap(Map<String, Object?> map) => ClinicService(
    id: map['id'] as int?,
    name: map['name'] as String,
    image: (map['image'] as String?) ?? '',
    category: (map['category'] as String?) ?? '',
    description: (map['description'] as String?) ?? '',
    rating: (map['rating'] as num?)?.toDouble() ?? 0,
    reviewCount: (map['review_count'] as int?) ?? 0,
    durationMins: (map['duration_mins'] as int?) ?? 0,
    price: (map['price'] as num?)?.toDouble() ?? 0,
    pricePrefix: (map['price_prefix'] as String?) ?? '',
    priceNote: map['price_note'] as String?,
  );
}

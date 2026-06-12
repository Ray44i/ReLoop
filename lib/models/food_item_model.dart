class FoodItem {
  final int? id;
  final String title;
  final String description;
  final String category;
  final double originalPrice;
  final double discountedPrice;
  final int providerId;
  final String expiryTime;
  final bool isAvailable;
  final int quantity;
  final String? imagePath;
  final double rating;
  final int ratingCount;

  FoodItem({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.originalPrice,
    required this.discountedPrice,
    required this.providerId,
    required this.expiryTime,
    required this.isAvailable,
    required this.quantity,
    this.imagePath,
    this.rating = 0.0,
    this.ratingCount = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'original_price': originalPrice,
      'discounted_price': discountedPrice,
      'provider_id': providerId,
      'expiry_time': expiryTime,
      'is_available': isAvailable ? 1 : 0,
      'quantity': quantity,
      'image_path': imagePath,
      'rating': rating,
      'rating_count': ratingCount,
    };
  }

  factory FoodItem.fromMap(Map<String, dynamic> map) {
    return FoodItem(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String,
      category: map['category'] as String,
      originalPrice: (map['original_price'] as num).toDouble(),
      discountedPrice: (map['discounted_price'] as num).toDouble(),
      providerId: map['provider_id'] as int,
      expiryTime: map['expiry_time'] as String,
      isAvailable: map['is_available'] == 1,
      quantity: map['quantity'] as int,
      imagePath: map['image_path'] as String?,
      rating: ((map['rating'] ?? 0.0) as num).toDouble(),
      ratingCount: (map['rating_count'] ?? 0) as int,
    );
  }

  FoodItem copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    double? originalPrice,
    double? discountedPrice,
    int? providerId,
    String? expiryTime,
    bool? isAvailable,
    int? quantity,
    String? imagePath,
    double? rating,
    int? ratingCount,
  }) {
    return FoodItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      originalPrice: originalPrice ?? this.originalPrice,
      discountedPrice: discountedPrice ?? this.discountedPrice,
      providerId: providerId ?? this.providerId,
      expiryTime: expiryTime ?? this.expiryTime,
      isAvailable: isAvailable ?? this.isAvailable,
      quantity: quantity ?? this.quantity,
      imagePath: imagePath ?? this.imagePath,
      rating: rating ?? this.rating,
      ratingCount: ratingCount ?? this.ratingCount,
    );
  }
}
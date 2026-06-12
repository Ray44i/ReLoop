class RatingModel {
  final int? id;
  final int userId;
  final int foodItemId;
  final double rating;
  final String? comment;
  final String createdAt;

  RatingModel({
    this.id,
    required this.userId,
    required this.foodItemId,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'food_item_id': foodItemId,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt,
    };
  }

  factory RatingModel.fromMap(Map<String, dynamic> map) {
    return RatingModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      foodItemId: map['food_item_id'] as int,
      rating: (map['rating'] as num).toDouble(),
      comment: map['comment'] as String?,
      createdAt: map['created_at'] as String,
    );
  }
}
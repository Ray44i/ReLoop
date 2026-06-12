class FavoriteModel {
  final int? id;
  final int userId;
  final int foodItemId;

  FavoriteModel({
    this.id,
    required this.userId,
    required this.foodItemId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'food_item_id': foodItemId,
    };
  }

  factory FavoriteModel.fromMap(Map<String, dynamic> map) {
    return FavoriteModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      foodItemId: map['food_item_id'] as int,
    );
  }
}
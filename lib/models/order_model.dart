class OrderModel {
  final int? id;
  final int userId;
  final int foodItemId;
  final int quantity;
  final String status;
  final String createdAt;

  OrderModel({
    this.id,
    required this.userId,
    required this.foodItemId,
    required this.quantity,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'food_item_id': foodItemId,
      'quantity': quantity,
      'status': status,
      'created_at': createdAt,
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      foodItemId: map['food_item_id'] as int,
      quantity: map['quantity'] as int,
      status: map['status'] as String,
      createdAt: map['created_at'] as String,
    );
  }
}
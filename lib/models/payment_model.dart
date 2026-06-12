class PaymentModel {
  final int? id;
  final int orderId;
  final int userId;
  final String method;
  final double amount;
  final String status;
  final String transactionRef;
  final String createdAt;

  PaymentModel({
    this.id,
    required this.orderId,
    required this.userId,
    required this.method,
    required this.amount,
    required this.status,
    required this.transactionRef,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'user_id': userId,
      'method': method,
      'amount': amount,
      'status': status,
      'transaction_ref': transactionRef,
      'created_at': createdAt,
    };
  }

  factory PaymentModel.fromMap(Map<String, dynamic> map) {
    return PaymentModel(
      id: map['id'] as int?,
      orderId: map['order_id'] as int,
      userId: map['user_id'] as int,
      method: map['method'] as String,
      amount: (map['amount'] as num).toDouble(),
      status: map['status'] as String,
      transactionRef: map['transaction_ref'] as String,
      createdAt: map['created_at'] as String,
    );
  }
}
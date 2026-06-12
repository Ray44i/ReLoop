import 'package:flutter/material.dart';

import '../../data/repositories/payment_repository.dart';
import '../../models/payment_model.dart';

class PaymentProvider extends ChangeNotifier {
  final PaymentRepository _repository =
  PaymentRepository();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<PaymentModel> _payments = [];
  List<PaymentModel> get payments => _payments;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // save payment transaction after successful checkout
  Future<int> addPayment({
    required int orderId,
    required int userId,
    required String method,
    required double amount,
    required String status,
    required String transactionRef,
  }) async {
    final payment = PaymentModel(
      orderId: orderId,
      userId: userId,
      method: method,
      amount: amount,
      status: status,
      transactionRef: transactionRef,
      createdAt: DateTime.now().toIso8601String(),
    );

    return await _repository.insertPayment(
      payment,
    );
  }

  // load payment history for current user
  Future<void> loadPaymentsByUser(
      int userId,
      ) async {
    _setLoading(true);

    try {
      _payments = await _repository
          .getPaymentsByUser(userId);
    } finally {
      _setLoading(false);
    }
  }
}
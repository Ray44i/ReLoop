import '../../models/payment_model.dart';
import '../dao/payment_dao.dart';

class PaymentRepository {
  final PaymentDao _paymentDao = PaymentDao();

  // save payment transaction after successful checkout
  Future<int> insertPayment(
      PaymentModel payment,
      ) async {
    return await _paymentDao.insertPayment(
      payment,
    );
  }

  // load payment history for one user
  Future<List<PaymentModel>> getPaymentsByUser(
      int userId,
      ) async {
    return await _paymentDao.getPaymentsByUser(
      userId,
    );
  }

  // load all payments for admin dashboard
  Future<List<PaymentModel>> getAllPayments() async {
    return await _paymentDao.getAllPayments();
  }

  // get payment linked to specific order
  Future<PaymentModel?> getPaymentByOrderId(
      int orderId,
      ) async {
    return await _paymentDao.getPaymentByOrderId(
      orderId,
    );
  }
}
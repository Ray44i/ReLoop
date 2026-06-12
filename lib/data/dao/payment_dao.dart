import 'package:sqflite/sqflite.dart';

import '../../models/payment_model.dart';
import '../database/app_database.dart';

class PaymentDao {
  // save payment transaction into database
  Future<int> insertPayment(
      PaymentModel payment,
      ) async {
    final db =
    await AppDatabase.instance.database;

    return await db.insert(
      'payments',
      payment.toMap(),
      conflictAlgorithm:
      ConflictAlgorithm.replace,
    );
  }

  // load payment history for one user
  Future<List<PaymentModel>>
  getPaymentsByUser(
      int userId,
      ) async {
    final db =
    await AppDatabase.instance.database;

    final result = await db.query(
      'payments',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );

    return result
        .map(
          (map) => PaymentModel.fromMap(map),
    )
        .toList();
  }

  // load all payment records for admin dashboard
  Future<List<PaymentModel>>
  getAllPayments() async {
    final db =
    await AppDatabase.instance.database;

    final result = await db.query(
      'payments',
      orderBy: 'id DESC',
    );

    return result
        .map(
          (map) => PaymentModel.fromMap(map),
    )
        .toList();
  }

  // get payment linked to specific order
  Future<PaymentModel?> getPaymentByOrderId(
      int orderId,
      ) async {
    final db =
    await AppDatabase.instance.database;

    final result = await db.query(
      'payments',
      where: 'order_id = ?',
      whereArgs: [orderId],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return PaymentModel.fromMap(
      result.first,
    );
  }
}
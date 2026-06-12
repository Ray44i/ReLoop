import 'package:sqflite/sqflite.dart';

import '../../models/order_model.dart';
import '../database/app_database.dart';

class OrderDao {
  // insert new order into database
  Future<int> insertOrder(
      OrderModel order,
      ) async {
    final db =
    await AppDatabase.instance.database;

    return await db.insert(
      'orders',
      order.toMap(),
      conflictAlgorithm:
      ConflictAlgorithm.replace,
    );
  }

  // load orders related to one user
  Future<List<OrderModel>>
  getOrdersByUserId(
      int userId,
      ) async {
    final db =
    await AppDatabase.instance.database;

    final result = await db.query(
      'orders',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );

    return result
        .map(
          (map) => OrderModel.fromMap(map),
    )
        .toList();
  }

  // load all orders for admin dashboard
  Future<List<OrderModel>>
  getAllOrders() async {
    final db =
    await AppDatabase.instance.database;

    final result = await db.query(
      'orders',
      orderBy: 'id DESC',
    );

    return result
        .map(
          (map) => OrderModel.fromMap(map),
    )
        .toList();
  }

  // get orders connected to provider food items
  Future<List<OrderModel>>
  getOrdersByProviderId(
      int providerId,
      ) async {
    final db =
    await AppDatabase.instance.database;

    // join orders with food items table
    final result = await db.rawQuery(
      '''
      SELECT orders.*
      FROM orders
      INNER JOIN food_items 
      ON food_items.id = orders.food_item_id
      WHERE food_items.provider_id = ?
      ORDER BY orders.id DESC
      ''',
      [providerId],
    );

    return result
        .map(
          (map) => OrderModel.fromMap(map),
    )
        .toList();
  }

  // load completed provider orders for earnings/statistics
  Future<List<OrderModel>>
  getCompletedOrdersByProviderId(
      int providerId,
      ) async {
    final db =
    await AppDatabase.instance.database;

    final result = await db.rawQuery(
      '''
      SELECT orders.*
      FROM orders
      INNER JOIN food_items 
      ON food_items.id = orders.food_item_id
      WHERE food_items.provider_id = ?
      AND LOWER(orders.status) = ?
      ORDER BY orders.id DESC
      ''',
      [providerId, 'completed'],
    );

    return result
        .map(
          (map) => OrderModel.fromMap(map),
    )
        .toList();
  }

  // update order status like pending/completed/cancelled
  Future<int> updateOrderStatus(
      int id,
      String status,
      ) async {
    final db =
    await AppDatabase.instance.database;

    return await db.update(
      'orders',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteOrder(int id) async {
    final db =
    await AppDatabase.instance.database;

    return await db.delete(
      'orders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // remove all orders related to deleted user
  Future<int> deleteOrdersByUserId(
      int userId,
      ) async {
    final db =
    await AppDatabase.instance.database;

    return await db.delete(
      'orders',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  // check if user completed order before allowing review
  Future<bool> hasCompletedOrderForFood({
    required int userId,
    required int foodItemId,
  }) async {
    final db =
    await AppDatabase.instance.database;

    final result = await db.query(
      'orders',
      where:
      'user_id = ? AND food_item_id = ? AND LOWER(status) = ?',
      whereArgs: [
        userId,
        foodItemId,
        'completed',
      ],
      limit: 1,
    );

    return result.isNotEmpty;
  }
}
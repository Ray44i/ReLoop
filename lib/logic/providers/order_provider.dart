import 'package:flutter/material.dart';

import '../../data/repositories/food_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  final OrderRepository _orderRepository = OrderRepository();
  final FoodRepository _foodRepository = FoodRepository();

  List<OrderModel> _orders = [];
  List<OrderModel> get orders => _orders;

  List<OrderModel> _providerCompletedOrders = [];
  List<OrderModel> get providerCompletedOrders =>
      _providerCompletedOrders;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // load orders for current user
  Future<void> loadOrders(int userId) async {
    _setLoading(true);

    try {
      _orders =
      await _orderRepository.getOrdersByUserId(
        userId,
      );
    } finally {
      _setLoading(false);
    }
  }

  // load all orders for admin panel
  Future<void> loadAllOrders() async {
    _setLoading(true);

    try {
      _orders =
      await _orderRepository.getAllOrders();
    } finally {
      _setLoading(false);
    }
  }

  // load orders related to one provider
  Future<void> loadOrdersByProvider(
      int providerId,
      ) async {
    _setLoading(true);

    try {
      _orders = await _orderRepository
          .getOrdersByProviderId(providerId);
    } finally {
      _setLoading(false);
    }
  }

  // load completed provider orders for earnings/statistics
  Future<void> loadCompletedOrdersByProvider(
      int providerId,
      ) async {
    _setLoading(true);

    try {
      _providerCompletedOrders =
      await _orderRepository
          .getCompletedOrdersByProviderId(
        providerId,
      );
    } finally {
      _setLoading(false);
    }
  }

  // create order and reduce food quantity
  Future<int?> addOrder(
      OrderModel order,
      ) async {
    final food = await _foodRepository
        .getFoodById(order.foodItemId);

    if (food == null) return null;

    // prevent ordering unavailable items
    if (!food.isAvailable ||
        food.quantity < order.quantity) {
      return null;
    }

    final orderId =
    await _orderRepository.addOrder(order);

    final updatedQuantity =
        food.quantity - order.quantity;

    final safeQuantity =
    updatedQuantity < 0
        ? 0
        : updatedQuantity;

    await _foodRepository.updateFood(
      food.copyWith(
        quantity: safeQuantity,
        isAvailable: safeQuantity > 0,
      ),
    );

    await loadOrders(order.userId);

    return orderId;
  }

  Future<void> updateOrderStatus(
      int id,
      String status,
      int userId,
      ) async {
    await _orderRepository.updateOrderStatus(
      id,
      status,
    );

    await loadOrders(userId);
  }

  // admin controls final order status
  Future<void> updateOrderStatusAsAdmin(
      int id,
      String status,
      ) async {
    await _orderRepository.updateOrderStatus(
      id,
      status,
    );

    await loadAllOrders();
  }

  // provider can confirm incoming orders
  Future<void> updateProviderOrderStatus({
    required int id,
    required String status,
    required int providerId,
  }) async {
    await _orderRepository.updateOrderStatus(
      id,
      status,
    );

    await loadOrdersByProvider(providerId);
    await loadCompletedOrdersByProvider(
      providerId,
    );
  }

  // user can cancel pending orders only
  Future<void> cancelOrder({
    required OrderModel order,
    required int userId,
  }) async {
    if (order.id == null) return;

    if (order.status.toLowerCase() !=
        'pending') {
      return;
    }

    await _orderRepository.updateOrderStatus(
      order.id!,
      'cancelled',
    );

    await loadOrders(userId);
  }

  Future<void> deleteOrder(
      int id,
      int userId,
      ) async {
    await _orderRepository.deleteOrder(id);
    await loadOrders(userId);
  }

  // allow rating only after completed orders
  Future<bool> hasCompletedOrderForFood({
    required int userId,
    required int foodItemId,
  }) {
    return _orderRepository
        .hasCompletedOrderForFood(
      userId: userId,
      foodItemId: foodItemId,
    );
  }
}
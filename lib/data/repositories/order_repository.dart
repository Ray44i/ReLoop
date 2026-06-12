import '../../models/order_model.dart';
import '../dao/order_dao.dart';

class OrderRepository {
  final OrderDao _orderDao = OrderDao();

  // create new order in database
  Future<int> addOrder(
      OrderModel order,
      ) async {
    return await _orderDao.insertOrder(
      order,
    );
  }

  // load orders related to one user
  Future<List<OrderModel>> getOrdersByUserId(
      int userId,
      ) async {
    return await _orderDao.getOrdersByUserId(
      userId,
    );
  }

  // load all orders for admin dashboard
  Future<List<OrderModel>> getAllOrders() async {
    return await _orderDao.getAllOrders();
  }

  // load provider orders based on provider food items
  Future<List<OrderModel>> getOrdersByProviderId(
      int providerId,
      ) async {
    return await _orderDao.getOrdersByProviderId(
      providerId,
    );
  }

  // load completed provider orders for earnings/statistics
  Future<List<OrderModel>>
  getCompletedOrdersByProviderId(
      int providerId,
      ) async {
    return await _orderDao
        .getCompletedOrdersByProviderId(
      providerId,
    );
  }

  Future<int> updateOrderStatus(
      int id,
      String status,
      ) async {
    return await _orderDao
        .updateOrderStatus(id, status);
  }

  Future<int> deleteOrder(int id) async {
    return await _orderDao.deleteOrder(id);
  }

  // check if user completed order before allowing rating
  Future<bool> hasCompletedOrderForFood({
    required int userId,
    required int foodItemId,
  }) {
    return _orderDao.hasCompletedOrderForFood(
      userId: userId,
      foodItemId: foodItemId,
    );
  }
}
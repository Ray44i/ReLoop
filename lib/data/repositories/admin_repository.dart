import '../../models/user_model.dart';
import '../dao/favorite_dao.dart';
import '../dao/order_dao.dart';
import '../dao/store_dao.dart';
import '../dao/user_dao.dart';

// Repository layer responsible for admin-related database operations.
class AdminRepository {
  // DAO classes provide direct access to SQLite database tables.
  final UserDao _userDao = UserDao();
  final OrderDao _orderDao = OrderDao();
  final FavoriteDao _favoriteDao = FavoriteDao();
  final StoreDao _storeDao = StoreDao();

  // Retrieve all registered users from the database.
  Future<List<UserModel>> getAllUsers() async {
    return await _userDao.getAllUsers();
  }

  // Returns the total number of registered accounts.
  Future<int> getTotalUsers() async {
    final users = await _userDao.getAllUsers();
    return users.length;
  }

  // Count all consumer accounts.
  Future<int> getTotalConsumers() async {
    final users = await _userDao.getAllUsers();

    return users.where((user) {
      return user.role.toLowerCase() == 'consumer';
    }).length;
  }

  // Count all provider accounts.
  Future<int> getTotalProviders() async {
    final users = await _userDao.getAllUsers();

    return users.where((user) {
      return user.role.toLowerCase() == 'provider';
    }).length;
  }

  // Count all admin accounts.
  Future<int> getTotalAdmins() async {
    final users = await _userDao.getAllUsers();

    return users.where((user) {
      return user.role.toLowerCase() == 'admin';
    }).length;
  }

  // Delete user-related data before removing the account itself.
  Future<int> deleteUser(int id) async {
    // Remove all orders associated with the user.
    await _orderDao.deleteOrdersByUserId(id);

    // Remove favorite items linked to the user.
    await _favoriteDao.deleteFavoritesByUserId(id);

    // Remove provider store data if the account belongs to a provider.
    await _storeDao.deleteStoreByProviderId(id);

    // Finally remove the user account from the database.
    return await _userDao.deleteUser(id);
  }
}
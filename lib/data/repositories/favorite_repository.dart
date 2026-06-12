import '../../models/favorite_model.dart';
import '../../models/food_item_model.dart';
import '../dao/favorite_dao.dart';

class FavoriteRepository {
  final FavoriteDao _favoriteDao = FavoriteDao();

  // save food item to favorites
  Future<int> addFavorite(
      FavoriteModel favorite,
      ) async {
    return await _favoriteDao.insertFavorite(
      favorite,
    );
  }

  // load user favorite records
  Future<List<FavoriteModel>>
  getFavoritesByUserId(
      int userId,
      ) async {
    return await _favoriteDao.getFavoritesByUserId(
      userId,
    );
  }

  // load favorite food items for favorites page
  Future<List<FoodItem>>
  getFavoriteFoodsByUserId(
      int userId,
      ) async {
    return await _favoriteDao
        .getFavoriteFoodsByUserId(userId);
  }

  // check if food item already exists in favorites
  Future<FavoriteModel?>
  getFavoriteByUserAndFood(
      int userId,
      int foodItemId,
      ) async {
    return await _favoriteDao
        .getFavoriteByUserAndFood(
      userId,
      foodItemId,
    );
  }

  Future<int> removeFavorite(int id) async {
    return await _favoriteDao.deleteFavorite(
      id,
    );
  }

  // remove food item from favorites
  Future<int> removeFavoriteByUserAndFood(
      int userId,
      int foodItemId,
      ) async {
    return await _favoriteDao
        .deleteFavoriteByUserAndFood(
      userId,
      foodItemId,
    );
  }
}
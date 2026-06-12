import '../../models/food_item_model.dart';
import '../dao/food_dao.dart';

// handles all food related database operations
class FoodRepository {
  final FoodDao _foodDao = FoodDao();

  // add new food item
  Future<int> addFood(FoodItem food) async {
    return await _foodDao.insertFood(food);
  }

  // load all available food items
  Future<List<FoodItem>> getFoods() async {
    return await _foodDao.getAllFoods();
  }

  // load food items created by one provider
  Future<List<FoodItem>> getFoodsByProviderId(
      int providerId,
      ) async {
    return await _foodDao.getFoodsByProviderId(
      providerId,
    );
  }

  // get single food item details
  Future<FoodItem?> getFoodById(int id) async {
    return await _foodDao.getFoodById(id);
  }

  // update existing food item
  Future<int> updateFood(FoodItem food) async {
    return await _foodDao.updateFood(food);
  }

  Future<int> deleteFood(int id) async {
    return await _foodDao.deleteFood(id);
  }

  // update food rating after user review
  Future<int> rateFood({
    required int foodId,
    required double ratingValue,
  }) async {
    return await _foodDao.rateFood(
      foodId: foodId,
      ratingValue: ratingValue,
    );
  }
}
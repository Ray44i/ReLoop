import 'package:flutter/material.dart';

import '../../data/repositories/favorite_repository.dart';
import '../../data/repositories/food_repository.dart';
import '../../models/favorite_model.dart';
import '../../models/food_item_model.dart';

class FoodProvider extends ChangeNotifier {
  final FoodRepository _foodRepository = FoodRepository();
  final FavoriteRepository _favoriteRepository = FavoriteRepository();

  List<FoodItem> _foods = [];
  List<FoodItem> get foods => _foods;

  List<FavoriteModel> _favorites = [];
  List<FavoriteModel> get favorites => _favorites;

  List<FoodItem> _favoriteFoods = [];
  List<FoodItem> get favoriteFoods => _favoriteFoods;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // load all food items
  Future<void> loadFoods() async {
    _setLoading(true);

    try {
      _foods = await _foodRepository.getFoods();
    } finally {
      _setLoading(false);
    }
  }

  // load food items created by one provider
  Future<void> loadFoodsByProvider(int providerId) async {
    _setLoading(true);

    try {
      _foods = await _foodRepository.getFoodsByProviderId(providerId);
    } finally {
      _setLoading(false);
    }
  }

  // load foods and user favorites for home/favorites pages
  Future<void> loadHomeData(int userId) async {
    _setLoading(true);

    try {
      _foods = await _foodRepository.getFoods();
      _favorites = await _favoriteRepository.getFavoritesByUserId(userId);
      _favoriteFoods =
      await _favoriteRepository.getFavoriteFoodsByUserId(userId);
    } finally {
      _setLoading(false);
    }
  }

  // reload only favorites
  Future<void> loadFavorites(int userId) async {
    _favorites = await _favoriteRepository.getFavoritesByUserId(userId);
    _favoriteFoods =
    await _favoriteRepository.getFavoriteFoodsByUserId(userId);

    notifyListeners();
  }

  // reload foods after rating changes
  Future<void> refreshAfterRating() async {
    _foods = await _foodRepository.getFoods();
    notifyListeners();
  }

  Future<void> addFood(FoodItem food) async {
    await _foodRepository.addFood(food);
    await loadFoodsByProvider(food.providerId);
  }

  Future<void> updateFood(FoodItem food) async {
    await _foodRepository.updateFood(food);
    await loadFoodsByProvider(food.providerId);
  }

  Future<void> deleteFood(int id, {int? providerId}) async {
    await _foodRepository.deleteFood(id);

    if (providerId != null) {
      await loadFoodsByProvider(providerId);
    } else {
      await loadFoods();
    }
  }

  FoodItem? getFoodById(int id) {
    try {
      return _foods.firstWhere((food) => food.id == id);
    } catch (_) {
      return null;
    }
  }

  bool isFavorite(int userId, int foodItemId) {
    return _favorites.any(
          (favorite) =>
      favorite.userId == userId && favorite.foodItemId == foodItemId,
    );
  }

  // add favorite if not saved, remove it if already saved
  Future<void> toggleFavorite({
    required int userId,
    required int foodItemId,
  }) async {
    final existingFavorite =
    await _favoriteRepository.getFavoriteByUserAndFood(
      userId,
      foodItemId,
    );

    if (existingFavorite == null) {
      await _favoriteRepository.addFavorite(
        FavoriteModel(
          userId: userId,
          foodItemId: foodItemId,
        ),
      );
    } else {
      await _favoriteRepository.removeFavoriteByUserAndFood(
        userId,
        foodItemId,
      );
    }

    await loadFavorites(userId);
  }

  List<FoodItem> getFavoriteFoods(int userId) {
    return _favoriteFoods;
  }
}
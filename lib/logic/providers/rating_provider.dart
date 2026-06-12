import 'package:flutter/material.dart';

import '../../data/repositories/rating_repository.dart';
import '../../models/rating_model.dart';

class RatingProvider extends ChangeNotifier {
  final RatingRepository _ratingRepository =
  RatingRepository();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  RatingModel? _userRating;
  RatingModel? get userRating => _userRating;

  List<RatingModel> _ratings = [];
  List<RatingModel> get ratings => _ratings;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // load current user rating for selected food item
  Future<void> loadUserRating({
    required int userId,
    required int foodItemId,
  }) async {
    _setLoading(true);

    try {
      _userRating =
      await _ratingRepository.getUserRating(
        userId: userId,
        foodItemId: foodItemId,
      );
    } finally {
      _setLoading(false);
    }
  }

  // load all ratings related to one food item
  Future<void> loadRatingsForFood(
      int foodItemId,
      ) async {
    _ratings = await _ratingRepository
        .getRatingsForFood(foodItemId);

    notifyListeners();
  }

  // submit or update user rating
  Future<void> submitRating({
    required int userId,
    required int foodItemId,
    required double rating,
    String? comment,
  }) async {
    _setLoading(true);

    try {
      await _ratingRepository.submitRating(
        userId: userId,
        foodItemId: foodItemId,
        rating: rating,
        comment: comment,
      );

      // refresh latest user rating
      _userRating =
      await _ratingRepository.getUserRating(
        userId: userId,
        foodItemId: foodItemId,
      );

      // refresh food reviews list
      _ratings = await _ratingRepository
          .getRatingsForFood(foodItemId);
    } finally {
      _setLoading(false);
    }
  }
}
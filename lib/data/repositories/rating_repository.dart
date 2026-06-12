import 'package:reloop/models/rating_model.dart';
import 'package:reloop/data/dao/rating_dao.dart';

class RatingRepository {
  final RatingDao _ratingDao = RatingDao();

  // save new rating or update existing user rating
  Future<void> submitRating({
    required int userId,
    required int foodItemId,
    required double rating,
    String? comment,
  }) async {
    final model = RatingModel(
      userId: userId,
      foodItemId: foodItemId,
      rating: rating,
      comment: comment,
      createdAt: DateTime.now().toIso8601String(),
    );

    await _ratingDao.upsertRating(model);
  }

  // get current user rating for selected food item
  Future<RatingModel?> getUserRating({
    required int userId,
    required int foodItemId,
  }) {
    return _ratingDao.getUserRating(
      userId: userId,
      foodItemId: foodItemId,
    );
  }

  // load all reviews related to one food item
  Future<List<RatingModel>> getRatingsForFood(
      int foodItemId,
      ) {
    return _ratingDao.getRatingsForFood(
      foodItemId,
    );
  }
}
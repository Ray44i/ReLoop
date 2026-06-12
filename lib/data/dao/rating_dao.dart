import 'package:sqflite/sqflite.dart';

import '../../models/rating_model.dart';
import '../database/app_database.dart';

class RatingDao {
  // insert or update user rating
  Future<void> upsertRating(
      RatingModel rating,
      ) async {
    final db =
    await AppDatabase.instance.database;

    await db.insert(
      'ratings',
      rating.toMap(),
      conflictAlgorithm:
      ConflictAlgorithm.replace,
    );

    // refresh average food rating after new review
    await _refreshFoodRating(
      rating.foodItemId,
    );
  }

  // get current user rating for selected food item
  Future<RatingModel?> getUserRating({
    required int userId,
    required int foodItemId,
  }) async {
    final db =
    await AppDatabase.instance.database;

    final result = await db.query(
      'ratings',
      where:
      'user_id = ? AND food_item_id = ?',
      whereArgs: [userId, foodItemId],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return RatingModel.fromMap(
      result.first,
    );
  }

  // load all reviews related to one food item
  Future<List<RatingModel>>
  getRatingsForFood(
      int foodItemId,
      ) async {
    final db =
    await AppDatabase.instance.database;

    final result = await db.query(
      'ratings',
      where: 'food_item_id = ?',
      whereArgs: [foodItemId],
      orderBy: 'created_at DESC',
    );

    return result
        .map(
          (map) => RatingModel.fromMap(map),
    )
        .toList();
  }

  // update average rating and total review count
  Future<void> _refreshFoodRating(
      int foodItemId,
      ) async {
    final db =
    await AppDatabase.instance.database;

    final result = await db.rawQuery(
      '''
      SELECT 
        AVG(rating) AS average_rating,
        COUNT(*) AS rating_count
      FROM ratings
      WHERE food_item_id = ?
      ''',
      [foodItemId],
    );

    final average =
        (result.first['average_rating']
        as num?)
            ?.toDouble() ??
            0.0;

    final count =
        (result.first['rating_count']
        as int?) ??
            0;

    await db.update(
      'food_items',
      {
        'rating': average,
        'rating_count': count,
      },
      where: 'id = ?',
      whereArgs: [foodItemId],
    );
  }
}
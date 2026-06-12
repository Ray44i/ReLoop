import 'package:sqflite/sqflite.dart';

import '../../models/food_item_model.dart';
import '../database/app_database.dart';

class FoodDao {
  // insert new food item into database
  Future<int> insertFood(
      FoodItem food,
      ) async {
    final db =
    await AppDatabase.instance.database;

    return await db.insert(
      'food_items',
      food.toMap(),
      conflictAlgorithm:
      ConflictAlgorithm.replace,
    );
  }

  // load all food items
  Future<List<FoodItem>> getAllFoods() async {
    final db =
    await AppDatabase.instance.database;

    final result = await db.query(
      'food_items',
      orderBy: 'id DESC',
    );

    return result
        .map(
          (map) => FoodItem.fromMap(map),
    )
        .toList();
  }

  // load food items created by one provider
  Future<List<FoodItem>>
  getFoodsByProviderId(
      int providerId,
      ) async {
    final db =
    await AppDatabase.instance.database;

    final result = await db.query(
      'food_items',
      where: 'provider_id = ?',
      whereArgs: [providerId],
      orderBy: 'id DESC',
    );

    return result
        .map(
          (map) => FoodItem.fromMap(map),
    )
        .toList();
  }

  // get single food item details
  Future<FoodItem?> getFoodById(
      int id,
      ) async {
    final db =
    await AppDatabase.instance.database;

    final result = await db.query(
      'food_items',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return FoodItem.fromMap(
      result.first,
    );
  }

  // update food item information
  Future<int> updateFood(
      FoodItem food,
      ) async {
    final db =
    await AppDatabase.instance.database;

    return await db.update(
      'food_items',
      food.toMap(),
      where: 'id = ?',
      whereArgs: [food.id],
    );
  }

  // delete food and related records
  Future<int> deleteFood(int id) async {
    final db =
    await AppDatabase.instance.database;

    // remove related orders first
    await db.delete(
      'orders',
      where: 'food_item_id = ?',
      whereArgs: [id],
    );

    // remove related favorites
    await db.delete(
      'favorites',
      where: 'food_item_id = ?',
      whereArgs: [id],
    );

    return await db.delete(
      'food_items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // update food rating after review submission
  Future<int> rateFood({
    required int foodId,
    required double ratingValue,
  }) async {
    final db =
    await AppDatabase.instance.database;

    final result = await db.query(
      'food_items',
      where: 'id = ?',
      whereArgs: [foodId],
      limit: 1,
    );

    if (result.isEmpty) return 0;

    final food = FoodItem.fromMap(
      result.first,
    );

    final oldTotal =
        food.rating * food.ratingCount;

    final newCount =
        food.ratingCount + 1;

    final newRating =
        (oldTotal + ratingValue) /
            newCount;

    return await db.update(
      'food_items',
      {
        'rating': newRating,
        'rating_count': newCount,
      },
      where: 'id = ?',
      whereArgs: [foodId],
    );
  }
}
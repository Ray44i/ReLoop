import 'package:sqflite/sqflite.dart';

import '../../models/favorite_model.dart';
import '../../models/food_item_model.dart';
import '../database/app_database.dart';

class FavoriteDao {
  // save food item to favorites
  Future<int> insertFavorite(
      FavoriteModel favorite,
      ) async {
    final db = await AppDatabase.instance.database;

    return await db.insert(
      'favorites',
      favorite.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // load user favorite records
  Future<List<FavoriteModel>> getFavoritesByUserId(
      int userId,
      ) async {
    final db = await AppDatabase.instance.database;

    final result = await db.query(
      'favorites',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );

    return result.map((map) => FavoriteModel.fromMap(map)).toList();
  }

  // load full food items saved by user
  Future<List<FoodItem>> getFavoriteFoodsByUserId(
      int userId,
      ) async {
    final db = await AppDatabase.instance.database;

    final result = await db.rawQuery(
      '''
      SELECT food_items.*
      FROM favorites
      INNER JOIN food_items
      ON favorites.food_item_id = food_items.id
      WHERE favorites.user_id = ?
      ORDER BY favorites.id DESC
      ''',
      [userId],
    );

    return result.map((map) => FoodItem.fromMap(map)).toList();
  }

  // check if food item already exists in favorites
  Future<FavoriteModel?> getFavoriteByUserAndFood(
      int userId,
      int foodItemId,
      ) async {
    final db = await AppDatabase.instance.database;

    final result = await db.query(
      'favorites',
      where: 'user_id = ? AND food_item_id = ?',
      whereArgs: [userId, foodItemId],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return FavoriteModel.fromMap(result.first);
  }

  Future<int> deleteFavorite(int id) async {
    final db = await AppDatabase.instance.database;

    return await db.delete(
      'favorites',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // remove one food item from user favorites
  Future<int> deleteFavoriteByUserAndFood(
      int userId,
      int foodItemId,
      ) async {
    final db = await AppDatabase.instance.database;

    return await db.delete(
      'favorites',
      where: 'user_id = ? AND food_item_id = ?',
      whereArgs: [userId, foodItemId],
    );
  }

  // remove all favorites when user account is deleted
  Future<int> deleteFavoritesByUserId(
      int userId,
      ) async {
    final db = await AppDatabase.instance.database;

    return await db.delete(
      'favorites',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
}
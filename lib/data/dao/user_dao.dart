import 'package:sqflite/sqflite.dart';

import '../../models/user_model.dart';
import '../database/app_database.dart';

class UserDao {
  // clean email before saving/checking in database
  String _cleanEmail(String email) =>
      email.trim().toLowerCase();

  String _cleanPassword(String password) =>
      password.trim();

  // insert new user into database
  Future<int> insertUser(
      UserModel user,
      ) async {
    final db =
    await AppDatabase.instance.database;

    final cleanUser = UserModel(
      id: user.id,
      name: user.name.trim(),
      email: _cleanEmail(user.email),
      password:
      _cleanPassword(user.password),
      role: user.role.trim().toLowerCase(),
      locationName:
      user.locationName?.trim(),
      latitude: user.latitude,
      longitude: user.longitude,
    );

    return await db.insert(
      'users',
      cleanUser.toMap(),
      conflictAlgorithm:
      ConflictAlgorithm.abort,
    );
  }

  // search user by email
  Future<UserModel?> getUserByEmail(
      String email,
      ) async {
    final db =
    await AppDatabase.instance.database;

    final result = await db.query(
      'users',
      // compare emails in lowercase format
      where: 'LOWER(email) = ?',
      whereArgs: [_cleanEmail(email)],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return UserModel.fromMap(
      result.first,
    );
  }

  // login using email and password
  Future<UserModel?> loginUser(
      String email,
      String password,
      ) async {
    final db =
    await AppDatabase.instance.database;

    final result = await db.query(
      'users',
      where:
      'LOWER(email) = ? AND password = ?',
      whereArgs: [
        _cleanEmail(email),
        _cleanPassword(password),
      ],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return UserModel.fromMap(
      result.first,
    );
  }

  // update password using email
  Future<int> updatePasswordByEmail(
      String email,
      String newPassword,
      ) async {
    final db =
    await AppDatabase.instance.database;

    return await db.update(
      'users',
      {
        'password':
        _cleanPassword(newPassword),
      },
      where: 'LOWER(email) = ?',
      whereArgs: [_cleanEmail(email)],
    );
  }

  // save selected user location
  Future<int> updateUserLocation({
    required int userId,
    required String locationName,
    required double latitude,
    required double longitude,
  }) async {
    final db =
    await AppDatabase.instance.database;

    return await db.update(
      'users',
      {
        'location_name':
        locationName.trim(),
        'latitude': latitude,
        'longitude': longitude,
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // load all users for admin dashboard
  Future<List<UserModel>> getAllUsers() async {
    final db =
    await AppDatabase.instance.database;

    final result = await db.query(
      'users',
      orderBy: 'id DESC',
    );

    return result
        .map(
          (map) => UserModel.fromMap(map),
    )
        .toList();
  }

  Future<int> deleteUser(int id) async {
    final db =
    await AppDatabase.instance.database;

    return await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
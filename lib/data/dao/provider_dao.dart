import 'package:sqflite/sqflite.dart';

import '../../data/database/app_database.dart';
import '../../models/provider_model.dart';

class ProviderDao {
  final AppDatabase _appDatabase = AppDatabase.instance;

  // insert new provider into database
  Future<int> insertProvider(ProviderModel provider) async {
    final db = await _appDatabase.database;

    return await db.insert(
      'providers',
      provider.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // get all providers ordered by business name
  Future<List<ProviderModel>> getAllProviders() async {
    final db = await _appDatabase.database;

    final maps = await db.query(
      'providers',
      orderBy: 'business_name ASC',
    );

    return maps.map((map) => ProviderModel.fromMap(map)).toList();
  }

  // get one provider by id
  Future<ProviderModel?> getProviderById(int id) async {
    final db = await _appDatabase.database;

    final maps = await db.query(
      'providers',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;

    return ProviderModel.fromMap(maps.first);
  }

  // get only active providers
  Future<List<ProviderModel>> getActiveProviders() async {
    final db = await _appDatabase.database;

    final maps = await db.query(
      'providers',
      where: 'is_active = ?',
      whereArgs: [1],
      orderBy: 'business_name ASC',
    );

    return maps.map((map) => ProviderModel.fromMap(map)).toList();
  }

  // filter providers by category
  Future<List<ProviderModel>> getProvidersByCategory(String category) async {
    final db = await _appDatabase.database;

    final maps = await db.query(
      'providers',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'business_name ASC',
    );

    return maps.map((map) => ProviderModel.fromMap(map)).toList();
  }

  // update provider data
  Future<int> updateProvider(ProviderModel provider) async {
    if (provider.id == null) {
      throw Exception('Provider id cannot be null for update.');
    }

    final db = await _appDatabase.database;

    return await db.update(
      'providers',
      provider.toMap(),
      where: 'id = ?',
      whereArgs: [provider.id],
    );
  }

  // delete provider by id
  Future<int> deleteProvider(int id) async {
    final db = await _appDatabase.database;

    return await db.delete(
      'providers',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // count all providers
  Future<int> countProviders() async {
    final db = await _appDatabase.database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM providers',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  // count active providers only
  Future<int> countActiveProviders() async {
    final db = await _appDatabase.database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM providers WHERE is_active = 1',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }
}
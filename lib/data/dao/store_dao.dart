import '../../models/store_model.dart';
import '../database/app_database.dart';

class StoreDao {
  // insert new store into database
  Future<int> insertStore(
      StoreModel store,
      ) async {
    final db =
    await AppDatabase.instance.database;

    return await db.insert(
      'stores',
      store.toMap(),
    );
  }

  // update existing store information
  Future<int> updateStore(
      StoreModel store,
      ) async {
    final db =
    await AppDatabase.instance.database;

    return await db.update(
      'stores',
      store.toMap(),
      where: 'id = ?',
      whereArgs: [store.id],
    );
  }

  // get store linked to provider account
  Future<StoreModel?> getStoreByProviderId(
      int providerId,
      ) async {
    final db =
    await AppDatabase.instance.database;

    final result = await db.query(
      'stores',
      where: 'provider_id = ?',
      whereArgs: [providerId],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return StoreModel.fromMap(
      result.first,
    );
  }

  // load all stores for map and home pages
  Future<List<StoreModel>> getAllStores() async {
    final db =
    await AppDatabase.instance.database;

    final result = await db.query(
      'stores',
      orderBy: 'id DESC',
    );

    return result
        .map(
          (map) => StoreModel.fromMap(map),
    )
        .toList();
  }

  Future<int> deleteStore(int id) async {
    final db =
    await AppDatabase.instance.database;

    return await db.delete(
      'stores',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // remove store when provider account gets deleted
  Future<int> deleteStoreByProviderId(
      int providerId,
      ) async {
    final db =
    await AppDatabase.instance.database;

    return await db.delete(
      'stores',
      where: 'provider_id = ?',
      whereArgs: [providerId],
    );
  }
}
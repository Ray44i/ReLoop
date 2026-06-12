import '../../models/store_model.dart';
import '../dao/store_dao.dart';

class StoreRepository {
  final StoreDao _storeDao = StoreDao();

  // add new store to database
  Future<int> addStore(StoreModel store) {
    return _storeDao.insertStore(store);
  }

  // update existing store information
  Future<int> updateStore(StoreModel store) {
    return _storeDao.updateStore(store);
  }

  // get store linked to provider account
  Future<StoreModel?> getStoreByProviderId(
      int providerId,
      ) {
    return _storeDao.getStoreByProviderId(
      providerId,
    );
  }

  // load all stores for map and home pages
  Future<List<StoreModel>> getAllStores() {
    return _storeDao.getAllStores();
  }

  Future<int> deleteStore(int id) {
    return _storeDao.deleteStore(id);
  }
}
import 'package:flutter/material.dart';

import '../../data/repositories/store_repository.dart';
import '../../models/store_model.dart';

class StoreProvider extends ChangeNotifier {
  final StoreRepository _storeRepository =
  StoreRepository();

  StoreModel? _store;
  StoreModel? get store => _store;

  List<StoreModel> _stores = [];
  List<StoreModel> get stores => _stores;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // load store information for current provider
  Future<void> loadStoreByProviderId(
      int providerId,
      ) async {
    _setLoading(true);

    try {
      _store = await _storeRepository
          .getStoreByProviderId(providerId);
    } finally {
      _setLoading(false);
    }
  }

  // load all stores for map and home pages
  Future<void> loadAllStores() async {
    _setLoading(true);

    try {
      _stores =
      await _storeRepository.getAllStores();
    } finally {
      _setLoading(false);
    }
  }

  // create new store or update existing one
  Future<void> saveStore(
      StoreModel store,
      ) async {
    if (store.id == null) {
      await _storeRepository.addStore(store);
    } else {
      await _storeRepository.updateStore(store);
    }

    await loadStoreByProviderId(
      store.providerId,
    );

    await loadAllStores();
  }

  Future<void> deleteStore(
      int id,
      int providerId,
      ) async {
    await _storeRepository.deleteStore(id);

    await loadStoreByProviderId(
      providerId,
    );

    await loadAllStores();
  }
}
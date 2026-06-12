import 'package:flutter/material.dart';

import '../../data/repositories/admin_repository.dart';
import '../../models/user_model.dart';

class AdminProvider extends ChangeNotifier {
  // Repository layer used to communicate with the local SQLite database.
  final AdminRepository _adminRepository = AdminRepository();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Cached user list used across admin management screens.
  List<UserModel> _users = [];
  List<UserModel> get users => _users;

  int _totalUsers = 0;
  int get totalUsers => _totalUsers;

  int _totalConsumers = 0;
  int get totalConsumers => _totalConsumers;

  int _totalProviders = 0;
  int get totalProviders => _totalProviders;

  int _totalAdmins = 0;
  int get totalAdmins => _totalAdmins;

  // Loads all users and recalculates dashboard statistics.
  Future<void> loadAdminData() async {
    _setLoading(true);

    try {
      // Retrieve all registered users from SQLite storage.
      _users = await _adminRepository.getAllUsers();

      // Recalculate statistics dynamically for dashboard cards.
      _totalUsers = _users.length;
      _totalConsumers = _countUsersByRole('consumer');
      _totalProviders = _countUsersByRole('provider');
      _totalAdmins = _countUsersByRole('admin');
    } finally {
      _setLoading(false);
    }
  }

  // Deletes a user account and refreshes admin statistics.
  Future<void> deleteUser(int id) async {
    _setLoading(true);

    try {
      await _adminRepository.deleteUser(id);

      // Refresh dashboard and management data after deletion.
      await loadAdminData();
    } finally {
      _setLoading(false);
    }
  }

  // Counts users by role for analytics and dashboard summaries.
  int _countUsersByRole(String role) {
    return _users.where((user) {
      return user.role.toLowerCase() == role.toLowerCase();
    }).length;
  }

  // Centralized loading state handler for cleaner UI updates.
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/repositories/auth_repository.dart';
import '../../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Color _avatarColor = Colors.green;
  Color get avatarColor => _avatarColor;

  bool _rememberMe = false;
  bool get rememberMe => _rememberMe;

  String _rememberedEmail = '';
  String get rememberedEmail => _rememberedEmail;

  void setAvatarColor(Color color) {
    _avatarColor = color;
    notifyListeners();
  }

  Future<void> loadRememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();

    _rememberMe = prefs.getBool('remember_me') ?? false;
    _rememberedEmail = prefs.getString('remembered_email') ?? '';

    notifyListeners();
  }

  Future<void> saveRememberMe({
    required bool rememberMe,
    required String email,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    _rememberMe = rememberMe;

    if (rememberMe) {
      _rememberedEmail = email.trim().toLowerCase();
      await prefs.setBool('remember_me', true);
      await prefs.setString('remembered_email', _rememberedEmail);
    } else {
      _rememberedEmail = '';
      await prefs.setBool('remember_me', false);
      await prefs.remove('remembered_email');
    }

    notifyListeners();
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    _setLoading(true);

    final user = UserModel(
      name: name,
      email: email,
      password: password,
      role: role,
    );

    final result = await _authRepository.registerUser(user);

    _setLoading(false);

    if (result != null) {
      _errorMessage = result;
      notifyListeners();
      return false;
    }

    return true;
  }

  Future<bool> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    _setLoading(true);

    final user = await _authRepository.loginUser(email, password);

    _setLoading(false);

    if (user == null) {
      _errorMessage = 'Invalid email or password';
      notifyListeners();
      return false;
    }

    _currentUser = user;
    _avatarColor = Colors.green;

    await saveRememberMe(
      rememberMe: rememberMe,
      email: email,
    );

    notifyListeners();
    return true;
  }

  Future<bool> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    _setLoading(true);

    final result = await _authRepository.resetPassword(
      email: email,
      newPassword: newPassword,
    );

    _setLoading(false);

    if (result != null) {
      _errorMessage = result;
      notifyListeners();
      return false;
    }

    notifyListeners();
    return true;
  }

  Future<bool> loginWithGoogle() async {
    _setLoading(true);

    try {
      final googleSignIn = GoogleSignIn(scopes: ['email']);
      final googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        _setLoading(false);
        _errorMessage = 'Google login cancelled';
        notifyListeners();
        return false;
      }

      final user = await _authRepository.loginOrRegisterGoogleUser(
        name: googleUser.displayName ?? 'Google User',
        email: googleUser.email,
      );

      _setLoading(false);

      if (user == null) {
        _errorMessage = 'Google login failed';
        notifyListeners();
        return false;
      }

      _currentUser = user;
      _avatarColor = Colors.green;

      await saveRememberMe(
        rememberMe: true,
        email: user.email,
      );

      notifyListeners();
      return true;
    } catch (e) {
      _setLoading(false);
      _errorMessage = 'Google login failed. Check Google Sign-In setup.';
      notifyListeners();
      return false;
    }
  }
  Future<void> updateUserLocation({
    required String locationName,
    required double latitude,
    required double longitude,
  }) async {
    if (_currentUser == null || _currentUser!.id == null) return;

    await _authRepository.updateUserLocation(
      userId: _currentUser!.id!,
      locationName: locationName,
      latitude: latitude,
      longitude: longitude,
    );

    _currentUser = _currentUser!.copyWith(
      locationName: locationName,
      latitude: latitude,
      longitude: longitude,
    );

    notifyListeners();
  }
  Future<void> logout() async {
    try {
      final googleSignIn = GoogleSignIn();
      await googleSignIn.signOut();
    } catch (_) {}

    _currentUser = null;
    _avatarColor = Colors.green;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    _errorMessage = null;
    notifyListeners();
  }
}
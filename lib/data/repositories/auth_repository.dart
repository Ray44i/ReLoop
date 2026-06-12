import '../../models/user_model.dart';
import '../dao/user_dao.dart';

class AuthRepository {
  final UserDao _userDao = UserDao();

  // test accounts used during project testing
  // consumer4@  consumer4@gmail.com
  // consumer5@  consumer5@gmail.com
  // provider44@ provider44@gmail.com
  // provider55@gmail.com
  // sosososo12 ,, soso2@gmail.com
  // burgerhouse@gamil.com  pass: burgerhouse
  // geensmarket@gmail.com  pass: greenmarket1

  static const String adminEmail =
      'greenscom@reloop.com';

  static const String adminPassword =
      'greenscom11';

  // register new user account
  Future<String?> registerUser(
      UserModel user,
      ) async {
    // prevent creating admin accounts manually
    if (user.role == 'admin') {
      return 'Admin accounts cannot be registered';
    }

    final existingUser =
    await _userDao.getUserByEmail(
      user.email,
    );

    if (existingUser != null) {
      return 'Email already exists';
    }

    await _userDao.insertUser(user);

    return null;
  }

  // login using email and password
  Future<UserModel?> loginUser(
      String email,
      String password,
      ) async {
    final cleanEmail =
    email.trim().toLowerCase();

    final cleanPassword =
    password.trim();

    // hardcoded admin login for testing/demo
    if (cleanEmail == adminEmail &&
        cleanPassword == adminPassword) {
      return UserModel(
        id: 0,
        name: 'Admin',
        email: adminEmail,
        password: adminPassword,
        role: 'admin',
      );
    }

    return await _userDao.loginUser(
      cleanEmail,
      cleanPassword,
    );
  }

  // reset user password
  Future<String?> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final cleanEmail =
    email.trim().toLowerCase();

    final cleanPassword =
    newPassword.trim();

    if (cleanEmail == adminEmail) {
      return 'Admin password cannot be changed here';
    }

    if (cleanPassword.length < 6) {
      return 'Password must be at least 6 characters';
    }

    final existingUser =
    await _userDao.getUserByEmail(
      cleanEmail,
    );

    if (existingUser == null) {
      return 'No account found with this email';
    }

    await _userDao.updatePasswordByEmail(
      cleanEmail,
      cleanPassword,
    );

    return null;
  }

  // login or create google account automatically
  Future<UserModel?> loginOrRegisterGoogleUser({
    required String name,
    required String email,
  }) async {
    final cleanName = name.trim().isEmpty
        ? 'Google User'
        : name.trim();

    final cleanEmail =
    email.trim().toLowerCase();

    if (cleanEmail.isEmpty) return null;

    final existingUser =
    await _userDao.getUserByEmail(
      cleanEmail,
    );

    // login directly if account already exists
    if (existingUser != null) {
      return existingUser;
    }

    final googleUser = UserModel(
      name: cleanName,
      email: cleanEmail,
      password: 'google_account',
      role: 'consumer',
    );

    await _userDao.insertUser(googleUser);

    return await _userDao.getUserByEmail(
      cleanEmail,
    );
  }

  // save user location from profile page
  Future<int> updateUserLocation({
    required int userId,
    required String locationName,
    required double latitude,
    required double longitude,
  }) async {
    return await _userDao.updateUserLocation(
      userId: userId,
      locationName: locationName,
      latitude: latitude,
      longitude: longitude,
    );
  }

  Future<List<UserModel>> getAllUsers() async {
    return await _userDao.getAllUsers();
  }
}
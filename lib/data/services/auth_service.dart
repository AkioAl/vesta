import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import 'hive_service.dart';

class AuthService {
  static const String usersBoxName = 'users';
  static const String sessionBoxName = 'session';
  
  static Box<UserModel> get _usersBox => Hive.box<UserModel>(usersBoxName);
  static Box get _sessionBox => Hive.box(sessionBoxName);

  static Future<void> init() async {
    Hive.registerAdapter(UserAdapter());
    await Hive.openBox<UserModel>(usersBoxName);
    await Hive.openBox(sessionBoxName);
  }

  static String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  static Future<bool> register(String name, String email, String password) async {
    // Check if email already exists
    final exists = _usersBox.values.any((user) => user.email == email);
    if (exists) {
      return false; // Email taken
    }

    final id = const Uuid().v4();
    final user = UserModel(
      id: id,
      name: name,
      email: email,
      passwordHash: _hashPassword(password),
      createdAt: DateTime.now(),
    );

    await _usersBox.put(id, user);
    return true;
  }

  static Future<bool> login(String email, String password) async {
    final hash = _hashPassword(password);
    
    try {
      final user = _usersBox.values.firstWhere(
        (u) => u.email == email && u.passwordHash == hash,
      );
      
      // Save session
      await _sessionBox.put('userId', user.id);
      
      // Initialize HiveService for this user
      await HiveService.initForUser(user.id);
      return true;
    } catch (e) {
      return false; // User not found or wrong password
    }
  }

  static Future<void> logout() async {
    await _sessionBox.delete('userId');
    await HiveService.closeForUser();
  }

  static bool isLoggedIn() {
    return _sessionBox.containsKey('userId');
  }

  static UserModel? getCurrentUser() {
    final userId = _sessionBox.get('userId');
    if (userId != null) {
      return _usersBox.get(userId);
    }
    return null;
  }

  static Future<void> updateName(String newName) async {
    final user = getCurrentUser();
    if (user != null) {
      user.name = newName;
      await user.save();
    }
  }

  static bool checkPassword(String password) {
    final user = getCurrentUser();
    if (user != null) {
      return user.passwordHash == _hashPassword(password);
    }
    return false;
  }

  static Future<void> updatePassword(String newPassword) async {
    final user = getCurrentUser();
    if (user != null) {
      user.passwordHash = _hashPassword(newPassword);
      await user.save();
    }
  }

  static Future<void> updateProfilePhoto(String path) async {
    final user = getCurrentUser();
    if (user != null) {
      user.profilePhotoPath = path;
      await user.save();
    }
  }
}

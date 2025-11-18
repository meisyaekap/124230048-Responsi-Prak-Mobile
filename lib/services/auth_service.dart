import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:collection/collection.dart'; 
import '../models/user.dart';

class AuthService {
  static const String _boxName = 'users';
  static const String _sessionKey = 'loggedInUsername';

  Future<void> init() async {
    await Hive.openBox<User>(_boxName);
  }

  Future<bool> registerUser(String username, String password) async {
    final box = Hive.box<User>(_boxName);

    if (box.values.any((user) => user.username == username)) {
      return false; 
    }

    final newUser = User(
      username: username,
      password: password,
    );

    await box.add(newUser);
    return true; 
  }

  Future<User?> loginUser(String username, String password) async {
    final box = Hive.box<User>(_boxName);
    
    final user = box.values.cast<User>().where(
      (u) => u.username == username && u.password == password,
    ).firstOrNull; 

    if (user != null) {
      await _saveSession(username); 
      return user;
    }
    return null; 
  }

  Future<void> _saveSession(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, username);
  }

  Future<String?> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_sessionKey);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
  
  User? getUserByUsername(String username) {
    final box = Hive.box<User>(_boxName);
    return box.values.cast<User>().where(
      (user) => user.username == username,
    ).firstOrNull;
  }
}
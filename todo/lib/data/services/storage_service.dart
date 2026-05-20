import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo/core/constants/app_constants.dart';
import 'package:todo/data/models/todo_model.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> saveLoginState({
    required bool isLoggedIn,
    required String email,
    required String name,
  }) async {
    await _prefs.setBool(AppConstants.keyIsLoggedIn, isLoggedIn);
    await _prefs.setString(AppConstants.keyUserEmail, email);
    await _prefs.setString(AppConstants.keyUserName, name);
  }

  Future<void> saveRememberMe(bool value) async {
    await _prefs.setBool(AppConstants.keyRememberMe, value);
  }

  bool get isLoggedIn => _prefs.getBool(AppConstants.keyIsLoggedIn) ?? false;

  bool get rememberMe => _prefs.getBool(AppConstants.keyRememberMe) ?? false;

  String get savedEmail => _prefs.getString(AppConstants.keyUserEmail) ?? '';

  String get savedName => _prefs.getString(AppConstants.keyUserEmail) ?? '';

  Future<void> clearLoginState() async {
    await _prefs.remove(AppConstants.keyIsLoggedIn);
    await _prefs.remove(AppConstants.keyUserEmail);
    await _prefs.remove(AppConstants.keyUserName);
  }

  Future<void> saveLocalTodos(List<TodoModel> todos) async {
    final localOnly = todos.where((t) => !t.isFromApi).toList();
    final encoded = jsonEncode(localOnly.map((t) => t.toJson()).toList());
    await _prefs.setString(AppConstants.keyLocalTodos, encoded);
  }

  List<TodoModel> loadLocalTodos() {
    final raw = _prefs.getString(AppConstants.keyLocalTodos);
    if (raw == null || raw.isEmpty) return [];

    try {
      final List<dynamic> decoded = jsonDecode(raw);
      return decoded
          .map((item) => TodoModel.fromLocal(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> clearLocalTodos() async {
    await _prefs.remove(AppConstants.keyLocalTodos);
  }
}

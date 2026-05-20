import 'package:flutter/material.dart';
import 'package:todo/core/constants/app_constants.dart';
import 'package:todo/data/models/user_model.dart';
import 'package:todo/data/services/storage_service.dart';

enum AuthStatus { initial, loading, authenticated, error }

class AuthProvider extends ChangeNotifier {
  final StorageService _storage;

  AuthProvider(this._storage);

  AuthStatus _status = AuthStatus.initial;

  UserModel? _user;
  String _errorMessage = '';
  bool _rememberMe = false;
  String _savedEmail = '';

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String get errorMessage => _errorMessage;
  bool get rememberMe => _rememberMe;
  String get savedEmail => _savedEmail;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  void init() {
    _rememberMe = _storage.rememberMe;
    _savedEmail = _storage.rememberMe ? _storage.savedEmail : '';

    if (_storage.isLoggedIn) {
      _user = UserModel(name: _storage.savedName, email: _storage.savedEmail);

      _status = AuthStatus.authenticated;
      notifyListeners();
    }
  }

  Future<void> login({required String email, required String password}) async {
    _setStatus(AuthStatus.loading);

    await Future.delayed(const Duration(seconds: 2));

    if (email.trim() == AppConstants.mockEmail &&
        password == AppConstants.mockPassword) {
      _user = UserModel(name: AppConstants.mockUserName, email: email.trim());

      await _storage.saveLoginState(
        isLoggedIn: true,
        email: email.trim(),
        name: AppConstants.mockUserName,
      );

      if (_rememberMe) {
        await _storage.saveRememberMe(true);
      }

      _setStatus(AuthStatus.authenticated);
    } else {
      _errorMessage = 'Invalid email or password';
      _setStatus(AuthStatus.error);

      await Future.delayed(const Duration(seconds: 3));
      if (_status == AuthStatus.error) {
        _setStatus(AuthStatus.initial);
      }
    }
  }

  Future<void> logout() async {
    await _storage.clearLoginState();
    if (!_rememberMe) {
      _savedEmail = '';
      await _storage.saveRememberMe(false);
    }
    _user = null;
    _setStatus(AuthStatus.initial);
  }

  void toggleRememberMe() {
    _rememberMe = !_rememberMe;
    notifyListeners();
  }

  void _setStatus(AuthStatus status) {
    _status = status;
    notifyListeners();
  }
}

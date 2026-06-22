import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  bool _isAuthenticated = false;
  Map<String, dynamic>? _user;

  bool get isAuthenticated => _isAuthenticated;
  Map<String, dynamic>? get user => _user;

  Future<bool> login(String email, String password) async {
    try {
      final response = await ApiService.login(email, password);
      if (response.containsKey('token')) {
        await ApiService.setToken(response['token']);
        _user = response['user'];
        _isAuthenticated = true;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> register(String email, String password, String fullName) async {
    try {
      final response = await ApiService.register(email, password, fullName);
      if (response.containsKey('token')) {
        await ApiService.setToken(response['token']);
        _user = response['user'];
        _isAuthenticated = true;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  void logout() {
    ApiService.clearToken();
    _isAuthenticated = false;
    _user = null;
    notifyListeners();
  }
}
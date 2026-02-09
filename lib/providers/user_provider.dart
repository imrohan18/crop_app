import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProvider extends ChangeNotifier {
  String? _username;
  String? _email;
  bool _isLoggedIn = false;

  String? get username => _username;
  String? get email => _email;
  bool get isLoggedIn => _isLoggedIn;

  UserProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    _username = prefs.getString('username');
    _email = prefs.getString('email');
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    // Simulating login
    _username = email.split('@')[0];
    _email = email;
    _isLoggedIn = true;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('username', _username!);
    await prefs.setString('email', _email!);
    
    notifyListeners();
  }

  Future<void> loginAsGuest() async {
    _username = "Guest";
    _email = "guest@example.com";
    _isLoggedIn = true;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('username', _username!);
    await prefs.setString('email', _email!);
    
    notifyListeners();
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _username = null;
    _email = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    
    notifyListeners();
  }
}

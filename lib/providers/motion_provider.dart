import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MotionProvider extends ChangeNotifier {
  bool _reduceMotion = false;

  bool get reduceMotion => _reduceMotion;

  MotionProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getBool('reduceMotion');
    if (value == null) return;
    _reduceMotion = value;
    notifyListeners();
  }

  Future<void> setReduceMotion(bool value) async {
    _reduceMotion = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('reduceMotion', value);
    notifyListeners();
  }
}


import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class AuthService with ChangeNotifier {
  UserModel? _currentUser;
  String? _token;

  UserModel? get currentUser => _currentUser;
  String? get token => _token;

  bool get isLoggedIn => _token != null && _currentUser != null;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final result = await ApiService.login(email, password);

    if (result['success'] == true) {
      _token = result['token'];
      // Assuming the user object is nested under 'user'
      if (result['user'] != null) {
        _currentUser = UserModel.fromData(result['user']);
      }
      notifyListeners();
    }

    return result;
  }

  Future<void> logout() async {
    _currentUser = null;
    _token = null;
    // Here you would also clear any stored user data from shared_preferences
    print('User data cleared');
    notifyListeners();
  }

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String name,
    int? age,
    double? weight,
    double? height,
    String? fitnessGoal,
  }) async {
    final Map<String, dynamic> userData = {
      'name': name,
      'email': email,
      'password': password,
      if (age != null) 'age': age,
      if (weight != null) 'weight': weight,
      if (height != null) 'height': height,
      if (fitnessGoal != null) 'fitness_goal': fitnessGoal,
    };

    return await ApiService.register(userData);
  }

  // In a real app, you'd have methods to persist and load user from storage
  // For example:
  // Future<void> tryAutoLogin() async {
  //   // 1. Get token/user from SharedPreferences
  //   // 2. If available, set _token and _currentUser
  //   // 3. notifyListeners()
  // }
}

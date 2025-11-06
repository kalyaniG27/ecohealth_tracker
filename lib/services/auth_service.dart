import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';
import '../models/user_model.dart';

class AuthService with ChangeNotifier {
  User? _currentUser;
  String? _token;
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _token != null;

  // Initialize auth from shared preferences
  Future<void> initialize() async {
    print('🔄 Initializing AuthService...');
    
    // Test backend connection first
    final connected = await ApiService.testConnection();
    if (!connected) {
      print('❌ Backend not available');
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final userData = prefs.getString('user');

    if (token != null && userData != null) {
      _token = token;
      _currentUser = User.fromJson(json.decode(userData));
      notifyListeners();
      print('✅ User restored from storage');
    }
  }

  // User Registration
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String name,
    int? age,
    double? weight,
    double? height,
    String? fitnessGoal,
  }) async {
    _isLoading = true;
    notifyListeners();

    print('📝 Starting registration for: $email');
    
    try {
      final response = await ApiService.register({
        'email': email,
        'password': password,
        'name': name,
        'age': age,
        'weight': weight,
        'height': height,
        'fitness_goal': fitnessGoal,
      });

      _isLoading = false;
      notifyListeners();
      
      return response;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'error': 'Unexpected error: $e'};
    }
  }

  // User Login
  Future<Map<String, dynamic>> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    print('🔐 Starting login for: $email');
    
    try {
      final response = await ApiService.login(email, password);

      if (response['success'] == true) {
        // Save token and user data
        _token = response['token'];
        _currentUser = User.fromJson(response['user']);
        
        // Save to shared preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', _token!);
        await prefs.setString('user', json.encode(response['user']));

        print('✅ Login successful, user saved');
      }

      _isLoading = false;
      notifyListeners();
      return response;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'error': 'Unexpected error: $e'};
    }
  }

  // User Logout
  Future<void> logout() async {
    _currentUser = null;
    _token = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user');
    
    notifyListeners();
    print('👋 User logged out');
  }

  // ADD THIS MISSING METHOD - Update User Profile
  Future<Map<String, dynamic>> updateProfile(User updatedUser) async {
    try {
      // Save updated user to shared preferences (local storage)
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user', json.encode(updatedUser.toJson()));
      
      // Update current user in memory
      _currentUser = updatedUser;
      notifyListeners();
      
      print('✅ Profile updated locally');
      return {'success': true, 'message': 'Profile updated successfully'};
    } catch (e) {
      print('❌ Profile update failed: $e');
      return {'success': false, 'error': 'Failed to update profile: $e'};
    }
  }
}
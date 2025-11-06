import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/user_model.dart';
import '../models/food_log_model.dart';
import '../models/exercise_log_model.dart';

class ApiService {
  // Use this URL for web development
  static const String baseUrl = 'http://localhost:5000/api';

  static Map<String, String> getHeaders(String? token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Enhanced request method with better error handling
  static Future<Map<String, dynamic>> _makeRequest(Future<http.Response> request) async {
    try {
      final response = await request.timeout(Duration(seconds: 10));
      
      print('🌐 Response status: ${response.statusCode}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return data;
      } else {
        return {
          'success': false,
          'error': 'HTTP ${response.statusCode}: ${response.body}'
        };
      }
    } catch (e) {
      print('❌ Network error details: $e');
      return {
        'success': false,
        'error': 'Cannot connect to backend. Make sure:\n1. Backend is running on localhost:5000\n2. You have CORS enabled\n3. Try using Windows/Android instead of Web'
      };
    }
  }

  // Test connection
  static Future<bool> testConnection() async {
    try {
      print('🔍 Testing connection to: $baseUrl');
      final response = await http.get(
        Uri.parse('$baseUrl/health'.replaceFirst('/api', '')),
        headers: {'Accept': 'application/json'},
      ).timeout(Duration(seconds: 5));
      
      final success = response.statusCode == 200;
      print('✅ Connection test: ${success ? 'SUCCESS' : 'FAILED'} (${response.statusCode})');
      return success;
    } catch (e) {
      print('❌ Connection test failed: $e');
      return false;
    }
  }

  // ============ AUTHENTICATION ENDPOINTS ============

  // User Registration
  static Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    print('👤 Registering user: ${userData['email']}');
    
    final request = http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: getHeaders(null),
      body: json.encode(userData),
    );
    
    return await _makeRequest(request);
  }

  // User Login
  static Future<Map<String, dynamic>> login(String email, String password) async {
    print('🔐 Logging in: $email');
    
    final request = http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: getHeaders(null),
      body: json.encode({'email': email, 'password': password}),
    );
    
    return await _makeRequest(request);
  }

  // ============ FOOD LOGGING ENDPOINTS ============

  // Log Food (NLP Processed)
  static Future<Map<String, dynamic>> logFood(Map<String, dynamic> foodData, String token) async {
    print('🍎 Logging food: ${foodData['food_description']}');
    
    try {
      final request = http.post(
        Uri.parse('$baseUrl/food/log'),
        headers: getHeaders(token),
        body: json.encode(foodData),
      );

      final result = await _makeRequest(request);
      
      if (result['success'] == true) {
        print('✅ Food log saved successfully');
      } else {
        print('❌ Food log save failed: ${result['error']}');
      }
      
      return result;
    } catch (e) {
      print('❌ Food logging error: $e');
      return {
        'success': false,
        'error': 'Failed to save food log: $e'
      };
    }
  }

  // Get User Food Logs
  static Future<List<FoodLog>> getFoodLogs(int userId, String token) async {
    print('📊 Getting food logs for user: $userId');
    
    try {
      final request = http.get(
        Uri.parse('$baseUrl/food/user/$userId'),
        headers: getHeaders(token),
      );

      final response = await request.timeout(Duration(seconds: 10));
      final data = json.decode(response.body);
      
      if (data['success'] == true) {
        List<FoodLog> foodLogs = (data['foodLogs'] as List)
            .map((log) => FoodLog.fromJson(log))
            .toList();
        print('✅ Retrieved ${foodLogs.length} food logs');
        return foodLogs;
      }
      return [];
    } catch (e) {
      print('❌ Get food logs error: $e');
      return [];
    }
  }

  // Get Today's Food Summary
  static Future<Map<String, dynamic>> getTodayFoodSummary(int userId, String token) async {
    print('📈 Getting today\'s food summary for user: $userId');
    
    try {
      final request = http.get(
        Uri.parse('$baseUrl/food/summary/$userId/today'),
        headers: getHeaders(token),
      );

      return await _makeRequest(request);
    } catch (e) {
      print('❌ Get today food summary error: $e');
      return {'success': false, 'error': 'Failed to get today\'s summary: $e'};
    }
  }

  // ============ EXERCISE LOGGING ENDPOINTS ============

  // Log Exercise
  static Future<Map<String, dynamic>> logExercise(Map<String, dynamic> exerciseData, String token) async {
    print('🏃 Logging exercise: ${exerciseData['activity_description']}');
    
    try {
      final request = http.post(
        Uri.parse('$baseUrl/exercise/log'),
        headers: getHeaders(token),
        body: json.encode(exerciseData),
      );

      return await _makeRequest(request);
    } catch (e) {
      print('❌ Exercise logging error: $e');
      return {
        'success': false,
        'error': 'Failed to save exercise log: $e'
      };
    }
  }

  // Get User Exercise Logs
  static Future<List<ExerciseLog>> getExerciseLogs(int userId, String token) async {
    print('📊 Getting exercise logs for user: $userId');
    
    try {
      final request = http.get(
        Uri.parse('$baseUrl/exercise/user/$userId'),
        headers: getHeaders(token),
      );

      final response = await request.timeout(Duration(seconds: 10));
      final data = json.decode(response.body);
      
      if (data['success'] == true) {
        List<ExerciseLog> exerciseLogs = (data['exerciseLogs'] as List)
            .map((log) => ExerciseLog.fromJson(log))
            .toList();
        print('✅ Retrieved ${exerciseLogs.length} exercise logs');
        return exerciseLogs;
      }
      return [];
    } catch (e) {
      print('❌ Get exercise logs error: $e');
      return [];
    }
  }

  // Get Environmental Impact
  static Future<Map<String, dynamic>> getEnvironmentalImpact(int userId, String token) async {
    print('🌍 Getting environmental impact for user: $userId');
    
    try {
      final request = http.get(
        Uri.parse('$baseUrl/exercise/environment/$userId'),
        headers: getHeaders(token),
      );

      return await _makeRequest(request);
    } catch (e) {
      print('❌ Get environmental impact error: $e');
      return {'success': false, 'error': 'Failed to get environmental impact: $e'};
    }
  }

  // ============ USER PROFILE ENDPOINTS ============

  // Get User Profile
  static Future<Map<String, dynamic>> getUserProfile(int userId, String token) async {
    print('👤 Getting profile for user: $userId');
    
    try {
      final request = http.get(
        Uri.parse('$baseUrl/user/$userId'),
        headers: getHeaders(token),
      );

      return await _makeRequest(request);
    } catch (e) {
      print('❌ Get user profile error: $e');
      return {'success': false, 'error': 'Failed to get user profile: $e'};
    }
  }

  // Update User Profile
  static Future<Map<String, dynamic>> updateUserProfile(int userId, Map<String, dynamic> userData, String token) async {
    print('✏️ Updating profile for user: $userId');
    
    try {
      final request = http.put(
        Uri.parse('$baseUrl/user/$userId'),
        headers: getHeaders(token),
        body: json.encode(userData),
      );

      return await _makeRequest(request);
    } catch (e) {
      print('❌ Update user profile error: $e');
      return {'success': false, 'error': 'Failed to update user profile: $e'};
    }
  }

  // ============ HEALTH & ANALYTICS ENDPOINTS ============

  // Get Health Progress
  static Future<Map<String, dynamic>> getHealthProgress(int userId, String token) async {
    print('📈 Getting health progress for user: $userId');
    
    try {
      final request = http.get(
        Uri.parse('$baseUrl/analytics/health-progress/$userId'),
        headers: getHeaders(token),
      );

      return await _makeRequest(request);
    } catch (e) {
      print('❌ Get health progress error: $e');
      return {'success': false, 'error': 'Failed to get health progress: $e'};
    }
  }

  // Get Dashboard Summary
  static Future<Map<String, dynamic>> getDashboardSummary(int userId, String token) async {
    print('📊 Getting dashboard summary for user: $userId');
    
    try {
      final request = http.get(
        Uri.parse('$baseUrl/analytics/dashboard/$userId'),
        headers: getHeaders(token),
      );

      return await _makeRequest(request);
    } catch (e) {
      print('❌ Get dashboard summary error: $e');
      return {'success': false, 'error': 'Failed to get dashboard summary: $e'};
    }
  }

  // ============ UTILITY METHODS ============

  // Check Server Health
  static Future<Map<String, dynamic>> checkServerHealth() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/health'.replaceFirst('/api', '')),
        headers: {'Accept': 'application/json'},
      ).timeout(Duration(seconds: 5));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'status': 'error',
          'message': 'Server responded with ${response.statusCode}'
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Cannot connect to server: $e'
      };
    }
  }

  // Generic GET request
  static Future<Map<String, dynamic>> getRequest(String endpoint, String token) async {
    try {
      final request = http.get(
        Uri.parse('$baseUrl/$endpoint'),
        headers: getHeaders(token),
      );

      return await _makeRequest(request);
    } catch (e) {
      return {
        'success': false,
        'error': 'GET request failed: $e'
      };
    }
  }

  // Generic POST request
  static Future<Map<String, dynamic>> postRequest(String endpoint, Map<String, dynamic> data, String token) async {
    try {
      final request = http.post(
        Uri.parse('$baseUrl/$endpoint'),
        headers: getHeaders(token),
        body: json.encode(data),
      );

      return await _makeRequest(request);
    } catch (e) {
      return {
        'success': false,
        'error': 'POST request failed: $e'
      };
    }
  }

  // Generic PUT request
  static Future<Map<String, dynamic>> putRequest(String endpoint, Map<String, dynamic> data, String token) async {
    try {
      final request = http.put(
        Uri.parse('$baseUrl/$endpoint'),
        headers: getHeaders(token),
        body: json.encode(data),
      );

      return await _makeRequest(request);
    } catch (e) {
      return {
        'success': false,
        'error': 'PUT request failed: $e'
      };
    }
  }

  // Generic DELETE request
  static Future<Map<String, dynamic>> deleteRequest(String endpoint, String token) async {
    try {
      final request = http.delete(
        Uri.parse('$baseUrl/$endpoint'),
        headers: getHeaders(token),
      );

      return await _makeRequest(request);
    } catch (e) {
      return {
        'success': false,
        'error': 'DELETE request failed: $e'
      };
    }
  }
}
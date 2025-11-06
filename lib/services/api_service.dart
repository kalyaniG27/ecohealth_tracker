import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiService {
  // Use this for web development
  static const String baseUrl = 'http://localhost:5000/api';

  static Map<String, String> getHeaders(String? token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Enhanced request method with CORS handling
  static Future<Map<String, dynamic>> _makeRequest(Future<http.Response> request) async {
    try {
      final response = await request.timeout(Duration(seconds: 10));
      
      print('🌐 Response status: ${response.statusCode}');
      print('🌐 Response headers: ${response.headers}');
      
      if (response.statusCode == 200) {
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
}
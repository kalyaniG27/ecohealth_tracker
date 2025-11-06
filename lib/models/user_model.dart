import 'package:flutter/foundation.dart';

class UserModel with ChangeNotifier {
  int? _id;
  String? _firstName;
  String? _lastName;
  String? _email;
  String? _token;

  // Private constructor
  UserModel._();

  // Public constructor for creating an empty model
  UserModel();

  // Getters
  int? get id => _id;
  String? get firstName => _firstName;
  String? get lastName => _lastName;
  String? get email => _email;
  String? get token => _token;

  // Factory constructor to create a UserModel from a map (e.g., from API)
  factory UserModel.fromData(Map<String, dynamic> data) {
    final user = UserModel._();
    user._id = data['id'];
    // The name from the backend is a single field, but your model has first/last.
    // We'll put the full name in `firstName` for now.
    user._firstName = data['name'];
    user._lastName = ''; // No last name from backend
    user._email = data['email'];
    user._token = data['token'];
    return user;
  }

  void clear() {
    _id = null;
    _firstName = null;
    _lastName = null;
    _email = null;
    _token = null;
    notifyListeners();
  }
}

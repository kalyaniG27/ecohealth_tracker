import 'dart:convert';

class User {
  final int id;
  final String email;
  final String name;
  final int? age;
  final double? weight;
  final double? height;
  final String? fitnessGoal;

  User({
    required this.id,
    required this.email,
    required this.name,
    this.age,
    this.weight,
    this.height,
    this.fitnessGoal,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      age: json['age'],
      weight: json['weight']?.toDouble(),
      height: json['height']?.toDouble(),
      fitnessGoal: json['fitness_goal'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'age': age,
      'weight': weight,
      'height': height,
      'fitness_goal': fitnessGoal,
    };
  }
}
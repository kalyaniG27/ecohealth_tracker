class FoodLog {
  final int id;
  final int userId;
  final String foodDescription;
  final int calories;
  final double protein;
  final double carbs;
  final double fats;
  final DateTime loggedAt;

  FoodLog({
    required this.id,
    required this.userId,
    required this.foodDescription,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.loggedAt,
  });

  factory FoodLog.fromJson(Map<String, dynamic> json) {
    return FoodLog(
      id: json['id'],
      userId: json['user_id'],
      foodDescription: json['food_description'],
      calories: json['calories'],
      protein: json['protein']?.toDouble() ?? 0.0,
      carbs: json['carbs']?.toDouble() ?? 0.0,
      fats: json['fats']?.toDouble() ?? 0.0,
      loggedAt: DateTime.parse(json['logged_at']),
    );
  }
}
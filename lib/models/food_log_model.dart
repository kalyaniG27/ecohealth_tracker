class FoodLog {
  final int id;
  final int userId;
  final String foodDescription;
  final String foodItem;
  final double quantity;
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double carbonFootprintKg;
  final DateTime loggedAt;

  FoodLog({
    required this.id,
    required this.userId,
    required this.foodDescription,
    required this.foodItem,
    required this.quantity,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.carbonFootprintKg,
    required this.loggedAt,
  });

  factory FoodLog.fromJson(Map<String, dynamic> json) {
    return FoodLog(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      foodDescription: json['food_description'] ?? '',
      foodItem: json['food_item'] ?? 'Unknown',
      quantity: (json['quantity'] ?? 1).toDouble(),
      calories: (json['calories'] ?? 0).toDouble(),
      proteinG: (json['protein_g'] ?? 0).toDouble(),
      carbsG: (json['carbs_g'] ?? 0).toDouble(),
      fatG: (json['fat_g'] ?? 0).toDouble(),
      carbonFootprintKg: (json['carbon_footprint_kg'] ?? 0).toDouble(),
      loggedAt: DateTime.parse(json['logged_at'] ?? DateTime.now().toIso8601String()),
    );
  }
}
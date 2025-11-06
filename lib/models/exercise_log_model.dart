class ExerciseLog {
  final int id;
  final int userId;
  final String activityDescription;
  final String activityType;
  final int durationMinutes;
  final double caloriesBurned;
  final double distanceKm;
  final double carbonSavedKg;
  final DateTime loggedAt;

  ExerciseLog({
    required this.id,
    required this.userId,
    required this.activityDescription,
    required this.activityType,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.distanceKm,
    required this.carbonSavedKg,
    required this.loggedAt,
  });

  factory ExerciseLog.fromJson(Map<String, dynamic> json) {
    return ExerciseLog(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      activityDescription: json['activity_description'] ?? '',
      activityType: json['activity_type'] ?? 'other',
      durationMinutes: json['duration_minutes'] ?? 0,
      caloriesBurned: (json['calories_burned'] ?? 0).toDouble(),
      distanceKm: (json['distance_km'] ?? 0).toDouble(),
      carbonSavedKg: (json['carbon_saved_kg'] ?? 0).toDouble(),
      loggedAt: DateTime.parse(json['logged_at'] ?? DateTime.now().toIso8601String()),
    );
  }
}
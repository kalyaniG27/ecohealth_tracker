class ExerciseLog {
  final int id;
  final int userId;
  final String activityDescription;
  final String activityType;
  final int durationMinutes;
  final int caloriesBurned;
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
      id: json['id'],
      userId: json['user_id'],
      activityDescription: json['activity_description'],
      activityType: json['activity_type'],
      durationMinutes: json['duration_minutes'],
      caloriesBurned: json['calories_burned'],
      distanceKm: json['distance_km']?.toDouble() ?? 0.0,
      carbonSavedKg: json['carbon_saved_kg']?.toDouble() ?? 0.0,
      loggedAt: DateTime.parse(json['logged_at']),
    );
  }
}
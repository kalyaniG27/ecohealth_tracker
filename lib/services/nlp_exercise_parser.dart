class ExerciseNLParser {
  // Activity database with MET (Metabolic Equivalent of Task) values
  final Map<String, Map<String, dynamic>> _activityDatabase = {
    'walking': {
      'met': 3.5,
      'carbon_saving_per_km': 0.16, // kg CO₂ saved per km vs car
      'speed_kmh': 5.0,
    },
    'running': {
      'met': 8.0,
      'carbon_saving_per_km': 0.16,
      'speed_kmh': 10.0,
    },
    'cycling': {
      'met': 7.5,
      'carbon_saving_per_km': 0.12, // kg CO₂ saved per km vs car
      'speed_kmh': 15.0,
    },
    'swimming': {
      'met': 8.0,
      'carbon_saving_per_km': 0.0,
      'speed_kmh': 2.0,
    },
    'yoga': {
      'met': 3.0,
      'carbon_saving_per_km': 0.0,
      'speed_kmh': 0.0,
    },
    'gym': {
      'met': 5.0,
      'carbon_saving_per_km': 0.0,
      'speed_kmh': 0.0,
    },
    'hiking': {
      'met': 6.0,
      'carbon_saving_per_km': 0.16,
      'speed_kmh': 4.0,
    },
    'dancing': {
      'met': 5.0,
      'carbon_saving_per_km': 0.0,
      'speed_kmh': 0.0,
    },
  };

  // Parse natural language exercise input
  Map<String, dynamic> parseExerciseInput(String input) {
    final String cleanedInput = input.toLowerCase().trim();
    
    // Extract activity type
    final String? activityType = _extractActivityType(cleanedInput);
    if (activityType == null) {
      return {
        'success': false,
        'error': 'Could not recognize activity type. Try: walking, running, cycling, etc.'
      };
    }

    // Extract duration and distance
    final DurationInfo duration = _extractDuration(cleanedInput);
    final DistanceInfo distance = _extractDistance(cleanedInput);

    // If no duration but has distance, estimate duration
    final double finalDuration = duration.minutes > 0 
        ? duration.minutes 
        : _estimateDuration(distance.km, activityType);

    // If no distance but has duration, estimate distance
    final double finalDistance = distance.km > 0
        ? distance.km
        : _estimateDistance(finalDuration, activityType);

    // Calculate calories and carbon savings
    final Map<String, dynamic> calculations = _calculateMetrics(
      activityType,
      finalDuration,
      finalDistance,
    );

    return {
      'success': true,
      'input': input,
      'activity_type': activityType,
      'duration_minutes': finalDuration.round(),
      'distance_km': finalDistance,
      'calories_burned': calculations['calories'],
      'carbon_saved_kg': calculations['carbon_saved'],
      'summary': _generateSummary(activityType, finalDuration, finalDistance, calculations),
      'environmental_impact': _getEnvironmentalImpact(calculations['carbon_saved']),
    };
  }

  String? _extractActivityType(String input) {
    for (final activity in _activityDatabase.keys) {
      if (input.contains(activity)) {
        return activity;
      }
    }

    // Try partial matches
    if (input.contains('walk') || input.contains('stroll')) return 'walking';
    if (input.contains('run') || input.contains('jog')) return 'running';
    if (input.contains('cycl') || input.contains('bike')) return 'cycling';
    if (input.contains('swim')) return 'swimming';
    if (input.contains('yoga') || input.contains('pilates')) return 'yoga';
    if (input.contains('gym') || input.contains('workout') || input.contains('lift')) return 'gym';
    if (input.contains('hike') || input.contains('trek')) return 'hiking';
    if (input.contains('dance')) return 'dancing';

    return null;
  }

  DurationInfo _extractDuration(String input) {
    final RegExp durationRegex = RegExp(
      r'(\d+)\s*(min|minutes|mins|hour|hours|hr|hrs)'
    );

    final Match? match = durationRegex.firstMatch(input);
    
    if (match != null) {
      final int amount = int.parse(match.group(1)!);
      final String unit = match.group(2)!;

      if (unit.contains('hour') || unit.contains('hr')) {
        return DurationInfo(minutes: amount * 60, originalText: match.group(0)!);
      } else {
        return DurationInfo(minutes: amount.toDouble(), originalText: match.group(0)!);
      }
    }

    return DurationInfo(minutes: 0, originalText: '');
  }

  DistanceInfo _extractDistance(String input) {
    final RegExp distanceRegex = RegExp(
      r'(\d+(?:\.\d+)?)\s*(km|kilometer|kilometers|mile|miles)'
    );

    final Match? match = distanceRegex.firstMatch(input);
    
    if (match != null) {
      final double amount = double.parse(match.group(1)!);
      final String unit = match.group(2)!;

      if (unit.contains('mile')) {
        return DistanceInfo(km: amount * 1.60934, originalText: match.group(0)!);
      } else {
        return DistanceInfo(km: amount, originalText: match.group(0)!);
      }
    }

    return DistanceInfo(km: 0, originalText: '');
  }

  double _estimateDuration(double distance, String activityType) {
    final double speed = _activityDatabase[activityType]!['speed_kmh'];
    return distance > 0 ? (distance / speed) * 60 : 30.0; // Default 30min if no info
  }

  double _estimateDistance(double duration, String activityType) {
    final double speed = _activityDatabase[activityType]!['speed_kmh'];
    return (duration / 60) * speed;
  }

  Map<String, dynamic> _calculateMetrics(String activityType, double duration, double distance) {
    final Map<String, dynamic> activity = _activityDatabase[activityType]!;
    final double met = activity['met']!;
    final double carbonSavingPerKm = activity['carbon_saving_per_km']!;

    // Calculate calories (simplified: MET * weight(70kg) * hours)
    final double calories = met * 70 * (duration / 60);

    // Calculate carbon savings
    final double carbonSaved = distance * carbonSavingPerKm;

    return {
      'calories': calories.round(),
      'carbon_saved': double.parse(carbonSaved.toStringAsFixed(2)),
    };
  }

  String _generateSummary(String activityType, double duration, double distance, Map<String, dynamic> calculations) {
    final String activityName = activityType[0].toUpperCase() + activityType.substring(1);
    
    if (distance > 0) {
      return '$activityName for ${duration.round()}min (${distance.toStringAsFixed(1)}km) = ${calculations['calories']} cal burned, ${calculations['carbon_saved']}kg CO₂ saved';
    } else {
      return '$activityName for ${duration.round()}min = ${calculations['calories']} cal burned';
    }
  }

  String _getEnvironmentalImpact(double carbonSaved) {
    if (carbonSaved == 0) return 'Great workout! 🏋️';
    if (carbonSaved < 0.5) return 'Small step for planet! 🌱';
    if (carbonSaved < 1.0) return 'Making a difference! 🌍';
    return 'Planet hero! 🌟 ${carbonSaved}kg CO₂ saved!';
  }
}

class DurationInfo {
  final double minutes;
  final String originalText;

  DurationInfo({
    required this.minutes,
    required this.originalText,
  });
}

class DistanceInfo {
  final double km;
  final String originalText;

  DistanceInfo({
    required this.km,
    required this.originalText,
  });
}
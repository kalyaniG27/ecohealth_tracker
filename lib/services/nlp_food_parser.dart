class FoodNLParser {
  // Food database with common items and their nutrition facts
  final Map<String, Map<String, dynamic>> _foodDatabase = {
    'pizza': {
      'calories': 285,
      'protein': 12.0,
      'carbs': 33.0,
      'fats': 10.0,
      'unit': 'slice',
      'serving_size': 1
    },
    'apple': {
      'calories': 95,
      'protein': 0.5,
      'carbs': 25.0,
      'fats': 0.3,
      'unit': 'medium',
      'serving_size': 1
    },
    'banana': {
      'calories': 105,
      'protein': 1.3,
      'carbs': 27.0,
      'fats': 0.4,
      'unit': 'medium',
      'serving_size': 1
    },
    'chicken breast': {
      'calories': 165,
      'protein': 31.0,
      'carbs': 0.0,
      'fats': 3.6,
      'unit': '100g',
      'serving_size': 100
    },
    'rice': {
      'calories': 130,
      'protein': 2.7,
      'carbs': 28.0,
      'fats': 0.3,
      'unit': 'cup cooked',
      'serving_size': 1
    },
    'salad': {
      'calories': 50,
      'protein': 2.0,
      'carbs': 8.0,
      'fats': 1.0,
      'unit': 'cup',
      'serving_size': 1
    },
    'bread': {
      'calories': 80,
      'protein': 3.0,
      'carbs': 15.0,
      'fats': 1.0,
      'unit': 'slice',
      'serving_size': 1
    },
    'egg': {
      'calories': 70,
      'protein': 6.0,
      'carbs': 0.6,
      'fats': 5.0,
      'unit': 'large',
      'serving_size': 1
    },
    'milk': {
      'calories': 120,
      'protein': 8.0,
      'carbs': 12.0,
      'fats': 5.0,
      'unit': 'cup',
      'serving_size': 1
    },
    'pasta': {
      'calories': 200,
      'protein': 7.0,
      'carbs': 42.0,
      'fats': 1.0,
      'unit': 'cup cooked',
      'serving_size': 1
    },
    'yogurt': {
      'calories': 150,
      'protein': 8.0,
      'carbs': 12.0,
      'fats': 8.0,
      'unit': 'cup',
      'serving_size': 1
    },
    'cheese': {
      'calories': 110,
      'protein': 7.0,
      'carbs': 1.0,
      'fats': 9.0,
      'unit': 'slice',
      'serving_size': 1
    },
    'fish': {
      'calories': 120,
      'protein': 22.0,
      'carbs': 0.0,
      'fats': 3.0,
      'unit': '100g',
      'serving_size': 100
    },
    'oatmeal': {
      'calories': 150,
      'protein': 5.0,
      'carbs': 27.0,
      'fats': 3.0,
      'unit': 'cup cooked',
      'serving_size': 1
    },
    'smoothie': {
      'calories': 180,
      'protein': 3.0,
      'carbs': 35.0,
      'fats': 2.0,
      'unit': 'cup',
      'serving_size': 1
    }
  };

  // Parse natural language food input
  Map<String, dynamic> parseFoodInput(String input) {
    final String cleanedInput = input.toLowerCase().trim();
    final List<ParsedFoodItem> parsedItems = [];

    // Split input by common conjunctions
    final List<String> foodParts = _splitFoodInput(cleanedInput);

    for (final part in foodParts) {
      final ParsedFoodItem? item = _parseFoodPart(part);
      if (item != null) {
        parsedItems.add(item);
      }
    }

    // Calculate totals
    final Map<String, dynamic> totals = _calculateTotals(parsedItems);

    return {
      'success': true,
      'input': input,
      'parsed_items': parsedItems.map((item) => item.toJson()).toList(),
      'totals': totals,
      'summary': _generateSummary(parsedItems, totals),
    };
  }

  List<String> _splitFoodInput(String input) {
    // Split by common conjunctions and punctuation
    return input.split(RegExp(r'\s+(and|with|,|&)\s+'));
  }

  ParsedFoodItem? _parseFoodPart(String part) {
    // Extract quantity
    final QuantityInfo quantity = _extractQuantity(part);
    final String remainingText = part.replaceFirst(quantity.originalText, '').trim();

    // Find matching food item
    final String? foodItem = _findMatchingFoodItem(remainingText);
    if (foodItem == null) return null;

    final Map<String, dynamic> foodData = _foodDatabase[foodItem]!;

    // Calculate nutrition based on quantity
    final double multiplier = quantity.amount / foodData['serving_size'];
    
    return ParsedFoodItem(
      foodName: foodItem,
      quantity: quantity.amount,
      unit: quantity.unit ?? foodData['unit'],
      calories: (foodData['calories'] * multiplier).round(),
      protein: (foodData['protein'] * multiplier).toDouble(),
      carbs: (foodData['carbs'] * multiplier).toDouble(),
      fats: (foodData['fats'] * multiplier).toDouble(),
      originalText: part.trim(),
    );
  }

  QuantityInfo _extractQuantity(String text) {
    final RegExp quantityRegex = RegExp(
      r'(\d+(?:\.\d+)?)\s*(slice|slices|cup|cups|gram|grams|kg|kilogram|kilograms|piece|pieces|bowl|bowls|glass|glasses|tbsp|tablespoon|tablespoons|tsp|teaspoon|teaspoons)?'
    );

    final Match? match = quantityRegex.firstMatch(text);
    
    if (match != null) {
      final double amount = double.parse(match.group(1)!);
      final String? unit = match.group(2);
      
      // Convert to standard units
      double standardizedAmount = amount;
      String? standardizedUnit = unit;

      // Handle unit conversions
      if (unit == 'slices') standardizedUnit = 'slice';
      if (unit == 'cups') standardizedUnit = 'cup';
      if (unit == 'grams' || unit == 'gram') {
        standardizedUnit = 'g';
        standardizedAmount = amount;
      }
      if (unit == 'kilograms' || unit == 'kilogram' || unit == 'kg') {
        standardizedUnit = 'g';
        standardizedAmount = amount * 1000;
      }

      return QuantityInfo(
        amount: standardizedAmount,
        unit: standardizedUnit,
        originalText: match.group(0)!,
      );
    }

    // Default to 1 serving if no quantity specified
    return QuantityInfo(amount: 1.0, unit: 'serving', originalText: '');
  }

  String? _findMatchingFoodItem(String text) {
    for (final foodName in _foodDatabase.keys) {
      if (text.contains(foodName)) {
        return foodName;
      }
    }
    return null;
  }

  Map<String, dynamic> _calculateTotals(List<ParsedFoodItem> items) {
    int totalCalories = 0;
    double totalProtein = 0;
    double totalCarbs = 0;
    double totalFats = 0;

    for (final item in items) {
      totalCalories += item.calories;
      totalProtein += item.protein;
      totalCarbs += item.carbs;
      totalFats += item.fats;
    }

    return {
      'calories': totalCalories,
      'protein': totalProtein.toStringAsFixed(1),
      'carbs': totalCarbs.toStringAsFixed(1),
      'fats': totalFats.toStringAsFixed(1),
    };
  }

  String _generateSummary(List<ParsedFoodItem> items, Map<String, dynamic> totals) {
    if (items.isEmpty) return 'No food items recognized';
    
    final List<String> itemSummaries = [];
    for (final item in items) {
      itemSummaries.add('${item.quantity} ${item.unit} ${item.foodName}');
    }

    return '${itemSummaries.join(' + ')} = ${totals['calories']} calories';
  }
}

class ParsedFoodItem {
  final String foodName;
  final double quantity;
  final String unit;
  final int calories;
  final double protein;
  final double carbs;
  final double fats;
  final String originalText;

  ParsedFoodItem({
    required this.foodName,
    required this.quantity,
    required this.unit,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.originalText,
  });

  Map<String, dynamic> toJson() {
    return {
      'food_name': foodName,
      'quantity': quantity,
      'unit': unit,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
      'original_text': originalText,
    };
  }
}

class QuantityInfo {
  final double amount;
  final String? unit;
  final String originalText;

  QuantityInfo({
    required this.amount,
    this.unit,
    required this.originalText,
  });
}
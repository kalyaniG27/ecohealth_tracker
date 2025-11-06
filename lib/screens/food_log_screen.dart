import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/nlp_food_parser.dart';
import '../services/api_service.dart';
import '../models/food_log_model.dart';

class FoodLogScreen extends StatefulWidget {
  const FoodLogScreen({Key? key}) : super(key: key);

  @override
  _FoodLogScreenState createState() => _FoodLogScreenState();
}

class _FoodLogScreenState extends State<FoodLogScreen> {
  final TextEditingController _foodInputController = TextEditingController();
  final FoodNLParser _nlpParser = FoodNLParser();
  Map<String, dynamic>? _parsedResult;
  bool _isLoading = false;

  // Example suggestions for users
  final List<String> _exampleInputs = [
    '2 slices of pizza',
    '1 apple and 1 banana',
    '1 cup of oatmeal',
    '2 eggs with bread',
    'chicken breast with rice',
    'yogurt with banana',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header - Fixed height
              _buildHeader(),
              SizedBox(height: 16),

              // Food Input Section - Fixed height
              _buildFoodInputSection(),
              SizedBox(height: 12),

              // Example Inputs - Fixed height with limited content
              _buildExampleInputs(),
              SizedBox(height: 16),

              // Parsed Results - Expand to fill remaining space
              Expanded(
                child: _buildResultsSection(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.restaurant, size: 32, color: Colors.orange),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Food Log',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Describe your meal in simple English',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFoodInputSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'What did you eat?',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 12),
            TextField(
              controller: _foodInputController,
              decoration: InputDecoration(
                hintText: 'e.g., "2 slices of pizza and a salad"',
                border: OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(Icons.analytics),
                  onPressed: _parseFoodInput,
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              onSubmitted: (_) => _parseFoodInput(),
            ),
            SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton(
                onPressed: _parseFoodInput,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
                child: _isLoading
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        'Analyze Food',
                        style: TextStyle(fontSize: 14),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExampleInputs() {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Try these examples:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _exampleInputs.take(4).map((example) {
                return InputChip(
                  label: Text(
                    example,
                    style: TextStyle(fontSize: 11),
                  ),
                  onPressed: () {
                    _foodInputController.text = example;
                    _parseFoodInput();
                  },
                  backgroundColor: Colors.orange[50],
                  labelStyle: TextStyle(color: Colors.orange[800]),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsSection() {
    if (_parsedResult == null) {
      return _buildEmptyState();
    }

    return _buildParsedResults();
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.fastfood_outlined,
            size: 64,
            color: Colors.grey[300],
          ),
          SizedBox(height: 16),
          Text(
            'Describe your meal',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[400],
            ),
          ),
          SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              'Type what you ate in simple English and tap "Analyze Food"',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParsedResults() {
    final bool success = _parsedResult!['success'] == true;
    final List<dynamic> parsedItems = _parsedResult!['parsed_items'] ?? [];
    final Map<String, dynamic> totals = _parsedResult!['totals'] ?? {};
    final String summary = _parsedResult!['summary'] ?? '';

    return SingleChildScrollView(
      child: Card(
        elevation: 3,
        color: success ? Colors.green[50] : Colors.red[50],
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    success ? Icons.check_circle : Icons.error,
                    color: success ? Colors.green : Colors.red,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      success ? 'Food Analyzed!' : 'Analysis Result',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: success ? Colors.green[800] : Colors.red[800],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),

              if (success) ...[
                // Summary
                Text(
                  summary,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 16),

                // Nutrition Breakdown - FIXED OVERFLOW
                _buildNutritionBreakdown(totals),
                SizedBox(height: 16),

                // Individual Items
                if (parsedItems.length > 1) ...[
                  Text(
                    'Breakdown:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: 150,
                    ),
                    child: ListView(
                      shrinkWrap: true,
                      children: parsedItems.map((item) => _buildFoodItemCard(item)).toList(),
                    ),
                  ),
                  SizedBox(height: 16),
                ],

                // Save Button
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: ElevatedButton(
                    onPressed: _saveFoodLog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      'Save Food Log',
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ),
              ] else ...[
                Text(
                  'Could not recognize food items. Try being more specific.',
                  style: TextStyle(fontSize: 13),
                ),
                SizedBox(height: 8),
                Text(
                  'Examples: "2 slices of pizza", "1 apple and 1 banana"',
                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNutritionBreakdown(Map<String, dynamic> totals) {
    return Container(
      padding: EdgeInsets.all(8), // Reduced padding
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange[100]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNutritionItem('Calories', '${totals['calories']}', 'kcal', Colors.orange),
          _buildNutritionItem('Protein', '${totals['protein']}', 'g', Colors.blue),
          _buildNutritionItem('Carbs', '${totals['carbs']}', 'g', Colors.green),
          _buildNutritionItem('Fats', '${totals['fats']}', 'g', Colors.red),
        ],
      ),
    );
  }

  Widget _buildNutritionItem(String label, String value, String unit, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4), // Reduced horizontal padding
      child: Column(
        mainAxisSize: MainAxisSize.min, // Important: prevents expansion
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 12, // Smaller font
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 2), // Reduced spacing
          Text(
            unit,
            style: TextStyle(
              fontSize: 8, // Smaller font
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 2), // Reduced spacing
          Text(
            label,
            style: TextStyle(
              fontSize: 8, // Smaller font
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodItemCard(Map<String, dynamic> item) {
    return Card(
      elevation: 1,
      margin: EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item['quantity']} ${item['unit']} ${item['food_name']}',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    '${item['calories']} cal • P:${item['protein']}g • C:${item['carbs']}g • F:${item['fats']}g',
                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _parseFoodInput() async {
    final String input = _foodInputController.text.trim();
    if (input.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    // Simulate processing time
    await Future.delayed(Duration(milliseconds: 500));

    final Map<String, dynamic> result = _nlpParser.parseFoodInput(input);

    setState(() {
      _parsedResult = result;
      _isLoading = false;
    });
  }

  void _saveFoodLog() async {
    if (_parsedResult == null || _parsedResult!['success'] != true) return;

    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.currentUser;

    if (user == null || authService.token == null) return;

    final Map<String, dynamic> totals = _parsedResult!['totals'];

    // Create food log data
    final Map<String, dynamic> foodData = {
      'user_id': user.id,
      'food_description': _foodInputController.text.trim(),
      'calories': totals['calories'],
      'protein': double.parse(totals['protein']),
      'carbs': double.parse(totals['carbs']),
      'fats': double.parse(totals['fats']),
    };

    // Show loading
    setState(() {
      _isLoading = true;
    });

    // Save to backend
    final result = await ApiService.logFood(foodData, authService.token!);

    setState(() {
      _isLoading = false;
    });

    if (result['success'] == true) {
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Food log saved successfully!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      // Clear input
      setState(() {
        _foodInputController.clear();
        _parsedResult = null;
      });
    } else {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save: ${result['error']}'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  void dispose() {
    _foodInputController.dispose();
    super.dispose();
  }
}
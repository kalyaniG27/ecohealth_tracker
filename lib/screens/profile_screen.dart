import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _weightController;
  late TextEditingController _heightController;
  String? _fitnessGoal;
  bool _isEditing = false;

  final List<String> fitnessGoals = [
    'weight_loss',
    'maintenance',
    'muscle_gain'
  ];

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthService>(context, listen: false).currentUser;
    _nameController = TextEditingController(text: user?.name ?? '');
    _ageController = TextEditingController(text: user?.age?.toString() ?? '');
    _weightController = TextEditingController(text: user?.weight?.toString() ?? '');
    _heightController = TextEditingController(text: user?.height?.toString() ?? '');
    _fitnessGoal = user?.fitnessGoal;
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.save : Icons.edit),
            onPressed: () {
              if (_isEditing) {
                _saveProfile(context);
              } else {
                setState(() {
                  _isEditing = true;
                });
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // User Avatar
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.green[100],
                child: Icon(
                  Icons.person,
                  size: 50,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 16),
              Text(
                user?.email ?? '',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: 24),

              // Profile Form
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildEditableField(
                        'Name',
                        Icons.person,
                        _nameController,
                        isEditable: _isEditing,
                      ),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildEditableField(
                              'Age',
                              Icons.cake,
                              _ageController,
                              isNumber: true,
                              isEditable: _isEditing,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: _buildEditableField(
                              'Weight (kg)',
                              Icons.monitor_weight,
                              _weightController,
                              isNumber: true,
                              isEditable: _isEditing,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      _buildEditableField(
                        'Height (cm)',
                        Icons.height,
                        _heightController,
                        isNumber: true,
                        isEditable: _isEditing,
                      ),
                      SizedBox(height: 12),
                      _buildFitnessGoalDropdown(),
                    ],
                  ),
                ),
              ),

              if (_isEditing) ...[
                SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _isEditing = false;
                            _resetForm(authService.currentUser!);
                          });
                        },
                        child: Text('Cancel'),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        child: Text('Save'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEditableField(
    String label,
    IconData icon,
    TextEditingController controller, {
    bool isNumber = false,
    required bool isEditable,
  }) {
    return TextFormField(
      controller: controller,
      enabled: isEditable,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (isEditable && (value == null || value.isEmpty)) {
          return 'Please enter $label';
        }
        return null;
      },
    );
  }

  Widget _buildFitnessGoalDropdown() {
    return DropdownButtonFormField<String>(
      value: _fitnessGoal,
      decoration: InputDecoration(
        labelText: 'Fitness Goal',
        prefixIcon: Icon(Icons.fitness_center),
        border: OutlineInputBorder(),
      ),
      items: fitnessGoals.map((goal) {
        String displayText = goal.replaceAll('_', ' ');
        displayText = displayText[0].toUpperCase() + displayText.substring(1);
        return DropdownMenuItem(
          value: goal,
          child: Text(displayText),
        );
      }).toList(),
      onChanged: _isEditing
          ? (value) {
              setState(() {
                _fitnessGoal = value;
              });
            }
          : null,
    );
  }

  void _saveProfile([BuildContext? context]) async {
    if (_formKey.currentState!.validate()) {
      final authService = Provider.of<AuthService>(context!, listen: false);
      final currentUser = authService.currentUser!;

      final updatedUser = User(
        id: currentUser.id,
        email: currentUser.email,
        name: _nameController.text.trim(),
        age: _ageController.text.isNotEmpty ? int.parse(_ageController.text) : null,
        weight: _weightController.text.isNotEmpty ? double.parse(_weightController.text) : null,
        height: _heightController.text.isNotEmpty ? double.parse(_heightController.text) : null,
        fitnessGoal: _fitnessGoal,
      );

      final result = await authService.updateProfile(updatedUser);

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        setState(() {
          _isEditing = false;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['error'] ?? 'Failed to update profile'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _resetForm(User user) {
    _nameController.text = user.name;
    _ageController.text = user.age?.toString() ?? '';
    _weightController.text = user.weight?.toString() ?? '';
    _heightController.text = user.height?.toString() ?? '';
    _fitnessGoal = user.fitnessGoal;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }
}
import 'package:flutter/material.dart';

class FoodHistoryScreen extends StatelessWidget {
  const FoodHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food History'),
        backgroundColor: Colors.orange,
      ),
      body: const Center(
        child: Text(
          'Food History Screen',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
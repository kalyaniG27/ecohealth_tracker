import 'package:flutter/material.dart';

class EnvironmentalImpactScreen extends StatelessWidget {
  const EnvironmentalImpactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Environmental Impact'),
        backgroundColor: Colors.green,
      ),
      body: const Center(
        child: Text(
          'Environmental Impact Screen',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
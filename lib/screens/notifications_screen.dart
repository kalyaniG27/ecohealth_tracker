import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.purple,
      ),
      body: const Center(
        child: Text(
          'Notifications Screen',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
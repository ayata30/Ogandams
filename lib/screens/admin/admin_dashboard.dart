
import 'package:flutter/material.dart';

/// Main dashboard displayed to authenticated administrators.
class AdminDashboard extends StatelessWidget {
  /// Creates the admin dashboard.
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ogandams Admin'),
      ),
      body: const Center(
        child: Text(
          'Welcome to the Admin Dashboard',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

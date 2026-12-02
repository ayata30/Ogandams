
import 'package:flutter/material.dart';

import '../screens/request_screen.dart';

/// Main landing page displayed to student accounts.
class HomeScreen extends StatelessWidget {
  /// Creates the student home screen.
  const HomeScreen({super.key});

  /// Builds a card representing a support category.
  Widget _buildCategoryCard(
  IconData icon,
  String title,
  Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, size: 30, color: color),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ogandams',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // Welcome section.
          Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF426B55),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.volunteer_activism,
                color: Colors.white,
                size: 36,
              ),
              SizedBox(height: 18),
              Text(
                'Welcome to Ogandams',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Support is here when you need it. '
                    'Submit a request and let us know how we can help.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
            const SizedBox(height: 28),

            // Request support section.
            const Text(
              'Need a little help?',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Submit a support request in just a few steps.',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RequestScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.add_circle_outline),
                label: const Text(
                  'Request Support',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF426B55),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Available support categories.
            const Text(
              'Ways We Can Help',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.35,
              children: [
                _buildCategoryCard(
                  Icons.shopping_basket_outlined,
                  'Groceries',
                  Colors.orange,
                ),
                _buildCategoryCard(
                  Icons.school_outlined,
                  'School Supplies',
                  Colors.blue,
                ),
                _buildCategoryCard(
                  Icons.directions_bus_outlined,
                  'Transportation',
                  Colors.purple,
                ),
                _buildCategoryCard(
                  Icons.pets_outlined,
                  'Pet Supplies',
                  Colors.teal,
                ),
                _buildCategoryCard(
                  Icons.home_outlined,
                  'Housing',
                  Colors.brown,
                ),
                _buildCategoryCard(
                  Icons.more_horiz,
                  'Other Needs',
                  Colors.blueGrey,
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Explains how the application works.
            const Text(
              'How It Works',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            _buildStep(
              '1',
              'Submit a request',
              'Tell us what kind of support you need.',
            ),
            _buildStep(
              '2',
              'Request review',
              'An administrator reviews your submission.',
            ),
            _buildStep(
              '3',
              'Track your request',
              'Check your request status in My Requests.',
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  /// Builds an individual step in the support process.
  Widget _buildStep(
      String number,
      String title,
      String description,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: const Color(0xFF426B55),
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
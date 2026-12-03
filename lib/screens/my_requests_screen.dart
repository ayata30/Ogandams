
import 'package:flutter/material.dart';

import '../models/request_model.dart';
import '../services/request_service.dart';

/// Displays all support requests submitted by the signed-in user
class MyRequestsScreen extends StatelessWidget {
  MyRequestsScreen({super.key});

  final RequestService _requestService = RequestService();

  /// Returns the color associated with a request status.
  Color _getStatusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  /// Returns an icon representing a support category.
  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'groceries':
        return Icons.shopping_basket_outlined;
      case 'school supplies':
        return Icons.school_outlined;
      case 'transportation':
        return Icons.directions_bus_outlined;
      case 'pet supplies':
        return Icons.pets_outlined;
      case 'housing':
        return Icons.home_outlined;
      default:
        return Icons.volunteer_activism_outlined;
    }
  }

    /// Builds a summary card for the request statistics.
    Widget _buildStatCard(
    String label,
    int count,
    Color color,
    IconData icon,
    ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 23),
            const SizedBox(height: 8),
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );

  }

  /// Displays administrator instructions for approved requests.
  Widget _buildNextSteps(RequestModel request) {
    final instructions = request.nextSteps?.trim();

    if (request.status != 'Approved' ||
        instructions == null ||
        instructions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.green.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.check_circle_outline,
                color: Colors.green,
              ),
              SizedBox(width: 8),
              Text(
                'Your Next Steps',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(instructions),
        ],
      ),
    );
  }


  /// Builds an individual support request card.
  Widget _buildRequestCard(RequestModel request) {
  final statusColor = _getStatusColor(request.status);


      return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.grey.shade200),
      boxShadow: [
      BoxShadow(
      color: Colors.black.withValues(alpha: 0.03),
      blurRadius: 8,
      offset: const Offset(0, 3),
      ),
      ],
      ),
      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,
       children: [
         Text(request.title),
         Text(request.description),

         _buildNextSteps(request),
      // Category and status.
      Row(
      children: [
      Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
      color: const Color(0xFF426B55).withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
      _getCategoryIcon(request.category),
      color: const Color(0xFF426B55),
      size: 23,
      ),
      ),
      const Spacer(),
      Container(
      padding: const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 7,
      ),
      decoration: BoxDecoration(
      color: statusColor.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
      Icon(
      Icons.circle,
      color: statusColor,
      size: 8,
      ),
      const SizedBox(width: 6),
      Text(
      request.status,
      style: TextStyle(
      color: statusColor,
      fontWeight: FontWeight.bold,
      fontSize: 12,
      ),
      ),
      ],
      ),
      ),
      ],
      ),

  const SizedBox(height: 16),

  // Request title.
  Text(
  request.title,
  style: const TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.bold,
  ),
  ),

  const SizedBox(height: 5),

  Text(
  request.category,
  style: TextStyle(
  color: Colors.grey.shade600,
  fontSize: 13,
  ),
  ),
    const SizedBox(height: 12),

    // Request description.
    Text(
      request.description,
      style: TextStyle(
        color: Colors.grey.shade700,
        height: 1.4,
        fontSize: 14,
      ),
    ),

    const SizedBox(height: 16),
    Divider(color: Colors.grey.shade200),
    const SizedBox(height: 8),

    // Request date and optional amount.
    Row(
      children: [
        Icon(
          Icons.calendar_today_outlined,
          size: 15,
          color: Colors.grey.shade600,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            request.createdAt == null
                ? 'Date unavailable'
                : '${request.createdAt!.month}/'
                '${request.createdAt!.day}/'
                '${request.createdAt!.year}',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
            ),
          ),
        ),
        if (request.amount != null)
          Text(
            '\$${request.amount!.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF426B55),
            ),
          ),
      ],
    ),
  ],
  ),
  );
  }


@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Requests',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      /// listens for chnages in that stream. when a user
      /// request status chnages  teh screen updates automatically
      body: StreamBuilder<List<RequestModel>>(
        stream: _requestService.getMyRequests(),
        builder: (context, snapshot) {

          // Show a loading indicator while fetching requests.
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Display an error if Firestore fails.
          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load your requests.'),
            );
          }

          final requests = snapshot.data ?? [];

          // Display a message if the user has no requests.
          if (requests.isEmpty) {
            return  Center(
                child: Padding(
                  padding:  EdgeInsets.all(30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                    Icon(
                        Icons.inbox_outlined,
                        size: 75,
                        color: Colors.grey.shade400,
                  ),
                       SizedBox(height: 20),
                       Text(
                        'No Requests Yet',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                       SizedBox(height: 10),
                      Text(
                        'Your submitted support requests will appear here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
            );
          }

          // Calculate request statistics.
          final total = requests.length;
          final pending = requests
              .where((request) => request.status == 'Pending')
              .length;
          final approved = requests
              .where((request) => request.status == 'Approved')
              .length;
          final rejected = requests
              .where((request) => request.status == 'Rejected')
              .length;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Summary heading.
              const Text(
                'Request Overview',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Request statistics.
              Row(
                children: [
                  _buildStatCard(
                    'Total',
                    total,
                    const Color(0xFF426B55),
                    Icons.assignment_outlined,
                  ),
                  const SizedBox(width: 10),
                  _buildStatCard(
                    'Pending',
                    pending,
                    Colors.orange,
                    Icons.hourglass_empty,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _buildStatCard(
                    'Approved',
                    approved,
                    Colors.green,
                    Icons.check_circle_outline,
                  ),
                  const SizedBox(width: 10),
                  _buildStatCard(
                    'Rejected',
                    rejected,
                    Colors.red,
                    Icons.cancel_outlined,
                  ),
                ],
              ),

              const SizedBox(height: 28),

              const Text(
                'Your Submissions',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Display submitted requests.
              ...requests.map(_buildRequestCard),
            ],
          );
        },
      ),
    );
}
}
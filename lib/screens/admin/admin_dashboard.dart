
import 'package:flutter/material.dart';

import '../../models/request_model.dart';
import '../../services/request_service.dart';


/// Main dashboard displayed to authenticated administrators.
class AdminDashboard extends StatelessWidget {
  /// Creates the admin dashboard.
  const AdminDashboard({super.key});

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

  /// Returns an icon representing a request category.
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

  /// Builds a dashboard card showing a request statistic.
  Widget _buildStatCard(
      String label,
      int count,
      Color color,
      IconData icon,
      ) {
    return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
              Container(
              padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
             child: Icon(icon, color: color, size: 23),
              ),
            const SizedBox(height: 14),
            Text(
              count.toString(),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(color: Colors.grey.shade700,
                fontSize: 13,
              ),
            ),
          ],
        ),
    );
  }

  /// Builds a badge showing the current request status.
  Widget _buildStatusBadge(String status) {
    final color = _getStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }

  /// Builds a card displaying a recent support request.
  Widget _buildRecentRequestCard(RequestModel request) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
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
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  request.category,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  request.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildStatusBadge(request.status),
                    const Spacer(),
                    if (request.createdAt != null)
                      Text(
                        '${request.createdAt!.month}/'
                            '${request.createdAt!.day}/'
                            '${request.createdAt!.year}',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final requestService = RequestService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      // Listens for live changes to Firestore requests.
      body: StreamBuilder<List<RequestModel>>(
        stream: requestService.getAllRequests(),
        builder: (context, snapshot) {
          ///loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
              child: Text('Unable to load requests. Check permissions.',
                textAlign: TextAlign.center,
              ),
                ),
            );
          }

          final requests = snapshot.data ?? [];

          // Calculates the number of requests in each status.
          final pendingCount = requests
              .where((request) => request.status == 'Pending')
              .length;

          final approvedCount = requests
              .where((request) => request.status == 'Approved')
              .length;

          final rejectedCount = requests
              .where((request) => request.status == 'Rejected')
              .length;

          // Sort a separate list so the original list is unchanged.
          final recentRequests = List<RequestModel>.from(requests)
            ..sort((a, b) {
              if (a.createdAt == null && b.createdAt == null) {
                return 0;
              }
              if (a.createdAt == null) return 1;
              if (b.createdAt == null) return -1;

              return b.createdAt!.compareTo(a.createdAt!);
            });

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // welcome banner
                Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xFF426B55),
                  borderRadius: BorderRadius.circular(18),
                ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.dashboard_outlined,
                        color: Colors.white,
                        size: 32,
                      ),
                      SizedBox(height: 14),
                      Text(
                        'Welcome, Administrator',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 7),
                      Text(
                        'Monitor support requests and '
                            'manage submissions from one place.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                ///statistic heading
                const Text(
                  'Request Overview',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                /// Displays the total number of submitted requests.
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.15,
                  children: [
                    _buildStatCard(
                      'Total Requests',
                      requests.length,
                      const Color(0xFF426B55),
                      Icons.assignment_outlined,
                    ),
                    _buildStatCard(
                      'Pending',
                      pendingCount,
                      Colors.orange,
                      Icons.hourglass_empty,
                    ),
                    _buildStatCard(
                      'Approved',
                      approvedCount,
                      Colors.green,
                      Icons.check_circle_outline,
                    ),
                    _buildStatCard(
                      'Rejected',
                      rejectedCount,
                      Colors.red,
                      Icons.cancel_outlined,
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // Recent requests heading.
                Row(
                  children: [
                const Expanded(
                child: Text(
                  'Recent Requests',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ),
                    Text(
                      '${requests.length} total',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                // Shows a message when there are no requests.
                if (requests.isEmpty)
                  Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(30),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 55,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 12),
                            /// text for no requests being made yet
                            const Text(
                              'No Requests Yet',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Student submissions will appear here.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      )
                      else
                      ...recentRequests
                      .take(10)
                      .map(_buildRecentRequestCard),

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}

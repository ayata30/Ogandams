
import 'package:flutter/material.dart';

import '../../models/request_model.dart';
import '../../services/auth_service.dart';
import '../../services/request_service.dart';


/// Main dashboard displayed to authenticated administrators.
class AdminDashboard extends StatelessWidget {
  /// Creates the admin dashboard.
  const AdminDashboard({super.key});

  /// Builds a dashboard card showing a request statistic.
  Widget _buildStatCard(
      String label,
      int count,
      Color color,
      IconData icon,
      ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(
              count.toString(),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ],

        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final requestService = RequestService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              await AuthService().signOut();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      // Listens for live changes to Firestore requests.
      body: StreamBuilder<List<RequestModel>>(
        stream: requestService.getAllRequests(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load requests. Check permissions.'),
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

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Overview',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                // Displays the total number of submitted requests.
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.2,
                  children: [
                    _buildStatCard(
                      'Total Requests',
                      requests.length,
                      Colors.blue,
                      Icons.assignment,
                    ),
                    _buildStatCard(
                      'Pending',
                      pendingCount,
                      Colors.orange,
                      Icons.pending_actions,
                    ),
                    _buildStatCard(
                      'Approved',
                      approvedCount,
                      Colors.green,
                      Icons.check_circle,
                    ),
                    _buildStatCard(
                      'Rejected',
                      rejectedCount,
                      Colors.red,
                      Icons.cancel,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                const Text(
                  'Recent Requests',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                // Shows a message when there are no requests.
                if (requests.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No requests have been submitted yet.'),
                    ),
                  )

                // Displays the submitted requests.
                else
                  ...requests.reversed.take(10).map((request) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        title: Text(request.title),
                        subtitle: Text(
                          '${request.category} • ${request.description}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Chip(
                          label: Text(request.status),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }
}

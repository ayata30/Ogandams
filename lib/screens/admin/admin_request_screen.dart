
import 'package:flutter/material.dart';

import '../../models/request_model.dart';
import '../../services/request_service.dart';

/// Displays and manages student support requests for administrators.
class AdminRequestsScreen extends StatelessWidget {
  /// Creates the administrator requests screen.
  const AdminRequestsScreen({super.key});

  /// Returns a color based on the request status.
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

  /// Updates the status of a request in Firestore.
  Future<void> _updateStatus(
      BuildContext context,
      RequestService service,
      String requestId,
      String status,
      ) async {
    try {
      await service.updateRequestStatus(
        requestId: requestId,
        status: status,
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Request $status successfully!'),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to update request: $error'),
        ),
      );
    }
  }

  /// Builds an individual student request card.
  Widget _buildRequestCard(
      BuildContext context,
      RequestModel request,
      RequestService service,
      ) {
    final statusColor = _getStatusColor(request.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    request.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(
                  label: Text(
                    request.status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor:
                  statusColor.withValues(alpha: 0.12),
                  side: BorderSide.none,
                ),
              ],
            ),
            const SizedBox(height: 8),

            Text(
              request.category,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),

            Text(request.description),

            if (request.amount != null) ...[
              const SizedBox(height: 10),
              Text(
                'Requested amount: \$${request.amount!.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],

            if (request.createdAt != null) ...[
              const SizedBox(height: 8),
              Text(
                'Submitted: ${request.createdAt!.toLocal().toString().substring(0, 16)}',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
            ],

            if (request.status == 'Pending') ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _updateStatus(
                        context,
                        service,
                        request.requestId,
                        'Rejected',
                      ),
                      icon: const Icon(Icons.close),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _updateStatus(
                        context,
                        service,
                        request.requestId,
                        'Approved',
                      ),
                      icon: const Icon(Icons.check),
                      label: const Text('Approve'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF426B55),
                      ),
                    ),
                  ),
                ],
              ),
            ],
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
        title: const Text('Manage Requests'),
      ),
      body: StreamBuilder<List<RequestModel>>(
        stream: requestService.getAllRequests(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load requests.'),
            );
          }

          final requests = snapshot.data ?? [];

          // Sort pending requests before completed requests.
          final sortedRequests = [...requests]
            ..sort((a, b) {
              if (a.status == 'Pending' &&
                  b.status != 'Pending') {
                return -1;
              }
              if (a.status != 'Pending' &&
                  b.status == 'Pending') {
                return 1;
              }
              return 0;
            });

          final pendingCount = requests
              .where((request) => request.status == 'Pending')
              .length;

          if (requests.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No requests have been submitted yet.',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  '$pendingCount pending request(s)',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  itemCount: sortedRequests.length,
                  itemBuilder: (context, index) {
                    return _buildRequestCard(
                      context,
                      sortedRequests[index],
                      requestService,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}


import 'package:flutter/material.dart';

import '../../models/request_model.dart';
import '../../services/request_service.dart';

/// Displays and manages student support requests for administrators.
class AdminRequestsScreen extends StatelessWidget {
  /// Creates the administrator requests screen.
   AdminRequestsScreen({super.key});




  final RequestService _requestService = RequestService();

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

  /// Updates the status of a request in Firestore.
   Future<void> _updateStatus(
       BuildContext context,
       String requestId,
       String status,
       ) async {
     String? nextSteps;

     if (status == 'Approved') {
       nextSteps = await showDialog<String>(
         context: context,
         builder: (dialogContext) {
           return const _ApprovalInstructionsDialog();
         },
       );

       // Stop if the administrator cancels.
       if (nextSteps == null) return;
     }

     try {
       await _requestService.updateRequestStatus(
         requestId: requestId,
         status: status,
         nextSteps: nextSteps,
       );

       if (!context.mounted) return;

       ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(
           content: Text('Request $status successfully!'),
           backgroundColor: Colors.green.shade700,
         ),
       );
     } catch (error) {
       if (!context.mounted) return;

       ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(
           content: Text('Unable to update request: $error'),
           backgroundColor: Colors.red.shade700,
         ),
       );
     }
   }

  /// Builds a badge showing the current request status.
  Widget _buildStatusBadge(String status) {
    final color = _getStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 6),
          Text(
            status,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  /// Formats a request submission date.
  String _formatDate(DateTime? date) {
    if (date == null) return 'Date unavailable';

    final localDate = date.toLocal();

    return '${localDate.month}/${localDate.day}/${localDate.year}';
  }

  /// Builds an individual student request card.
  Widget _buildRequestCard(
      BuildContext context,
      RequestModel request,
      ) {
    final isPending = request.status == 'Pending';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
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
          // Category icon, request title, and status.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFF426B55)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getCategoryIcon(request.category),
                  color: const Color(0xFF426B55),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.title,
                      style: const TextStyle(
                        fontSize: 17,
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
                  ],
                ),
              ),
              const SizedBox(width: 6),
              _buildStatusBadge(request.status),
            ],
          ),

          const SizedBox(height: 18),

          // Request description.
          Text(
            request.description,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 14,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 16),
          Divider(color: Colors.grey.shade200),
          const SizedBox(height: 10),

          // Request amount and submission date.
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: Colors.grey.shade600,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  _formatDate(request.createdAt),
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
                    color: Color(0xFF426B55),
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
            ],
          ),

          // Approval and rejection actions.
          if (isPending) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _updateStatus(
                      context,
                      request.requestId,
                      'Rejected',
                    ),
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('Reject'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _updateStatus(
                      context,
                      request.requestId,
                      'Approved',
                    ),
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Approve'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF426B55),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Manage Requests',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<List<RequestModel>>(
        stream: _requestService.getAllRequests(),
        builder: (context, snapshot) {
          // Loading state.
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Error state.
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Unable to load requests. Check permissions.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final requests = snapshot.data ?? [];

          // Sort pending requests first, then newest submissions.
          final sortedRequests = List<RequestModel>.from(requests)
            ..sort((a, b) {
              if (a.status == 'Pending' && b.status != 'Pending') {
                return -1;
              }

              if (a.status != 'Pending' && b.status == 'Pending') {
                return 1;
              }

              if (a.createdAt == null && b.createdAt == null) {
                return 0;
              }

              if (a.createdAt == null) return 1;
              if (b.createdAt == null) return -1;

              return b.createdAt!.compareTo(a.createdAt!);
            });

          final pendingCount = requests
              .where((request) => request.status == 'Pending')
              .length;

          final approvedCount = requests
              .where((request) => request.status == 'Approved')
              .length;

          final rejectedCount = requests
              .where((request) => request.status == 'Rejected')
              .length;

          // Empty state.
          if (requests.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 75,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'No Requests Yet',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Student submissions will appear here '
                          'when they are received.',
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

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Request summary.
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF426B55),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Request Management',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$pendingCount requests need your attention.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        _buildSummaryItem('Total', requests.length),
                        _buildSummaryItem('Pending', pendingCount),
                        _buildSummaryItem('Approved', approvedCount),
                        _buildSummaryItem('Rejected', rejectedCount),
                      ],
                    ),
                  ],
                ),
              ),

              // Request list heading.
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'All Submissions',
                        style: TextStyle(
                          fontSize: 20,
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
              ),

              // Request cards.
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: sortedRequests.length,
                  itemBuilder: (context, index) {
                    return _buildRequestCard(
                      context,
                      sortedRequests[index],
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

  /// Builds an individual statistic in the summary banner.
  Widget _buildSummaryItem(String label, int count) {
    return Expanded(
      child: Column(
        children: [
          Text(
            count.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class _ApprovalInstructionsDialog extends StatefulWidget {
  const _ApprovalInstructionsDialog();

  @override
  State<_ApprovalInstructionsDialog> createState() =>
      _ApprovalInstructionsDialogState();
}

class _ApprovalInstructionsDialogState
    extends State<_ApprovalInstructionsDialog> {
  final TextEditingController _controller =
  TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Approve Request'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Provide instructions explaining what '
                'the student should do next.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Next Steps',
              hintText: 'Explain what the student should do next.',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop(
              _controller.text.trim(),
            );
          },
          child: const Text('Approve'),
        ),
      ],
    );
  }
}
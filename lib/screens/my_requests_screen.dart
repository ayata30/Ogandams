
import 'package:flutter/material.dart';

import '../models/request_model.dart';
import '../services/request_service.dart';

class MyRequestsScreen extends StatelessWidget {
  MyRequestsScreen({super.key});

  final RequestService _requestService = RequestService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Requests'),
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
            return const Center(
              child: Text(
                'You have not submitted any requests yet.',
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          // Display each request.
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // Request title
                      Text(
                        request.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Category
                      Text('Category: ${request.category}'),

                      const SizedBox(height: 8),

                      // Description
                      Text(request.description),

                      const SizedBox(height: 12),

                      // Status
                      Chip(
                        label: Text(request.status),
                        backgroundColor:
                        request.status == 'Approved'
                            ? Colors.green.shade100
                            : request.status == 'Rejected'
                            ? Colors.red.shade100
                            : Colors.orange.shade100,
                      ),

                      // Optional amount
                      if (request.amount != null)
                        Text(
                          'Amount requested: \$${request.amount!.toStringAsFixed(2)}',
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

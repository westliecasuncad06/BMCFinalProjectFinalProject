import 'package:ecommerce_app/models/feedback.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_app/providers/feedback_provider.dart';
import '../main.dart';

class AdminFeedbackListScreen extends StatelessWidget {
  const AdminFeedbackListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Feedback')),
      body: StreamBuilder<List<FeedbackEntry>>(
        stream: context.read<FeedbackProvider>().watchAllFeedback(limit: 200),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final feedback = snapshot.data ?? [];
          if (feedback.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.rate_review_outlined, size: 72, color: kLatte),
                  const SizedBox(height: 16),
                  const Text('No feedback yet.'),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: feedback.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final f = feedback[i];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.person, color: kCoffeeBean),
                          const SizedBox(width: 8),
                          Expanded(child: Text(f.userId, style: const TextStyle(fontWeight: FontWeight.w600))),
                          Text('${f.createdAt.toLocal()}'.split('.').first, style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 12,
                        children: [
                          Chip(label: Text('Service: ${f.serviceRating.toStringAsFixed(1)}')),
                          Chip(label: Text('App: ${f.appRating.toStringAsFixed(1)}')),
                          if (f.orderId != null) Chip(label: Text('Order: ${f.orderId}')),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(f.comment.isEmpty ? '(No comment provided)' : f.comment),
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

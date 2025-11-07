import 'package:ecommerce_app/providers/feedback_provider.dart';
import 'package:ecommerce_app/widgets/rating_stars.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  double _serviceRating = 0;
  double _appRating = 0;
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final provider = Provider.of<FeedbackProvider>(context, listen: false);
    try {
      await provider.submitFeedback(
        serviceRating: _serviceRating,
        appRating: _appRating,
        comment: _commentController.text,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Feedback submitted, thank you!')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<FeedbackProvider>().isSubmitting;
    return Scaffold(
      appBar: AppBar(title: const Text('Leave Feedback')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Service Rating', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    RatingStars(
                      rating: _serviceRating,
                      onChanged: (v) => setState(() => _serviceRating = v),
                      activeColor: kCaramel,
                      inactiveColor: kLatte,
                    ),
                    const SizedBox(height: 16),
                    Text('App Rating', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    RatingStars(
                      rating: _appRating,
                      onChanged: (v) => setState(() => _appRating = v),
                      activeColor: kCoffeeBean,
                      inactiveColor: kLatte,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _commentController,
                      minLines: 3,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        labelText: 'Comment (optional)',
                        hintText: 'Share anything about service or the app…',
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.send),
                        label: Text(isSubmitting ? 'Submitting...' : 'Submit Feedback'),
                        onPressed: isSubmitting ? null : _submit,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

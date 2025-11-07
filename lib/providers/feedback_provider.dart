import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:ecommerce_app/models/feedback.dart';

class FeedbackProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _submitting = false;
  bool get isSubmitting => _submitting;

  Future<void> submitFeedback({
    required double serviceRating,
    required double appRating,
    required String comment,
    String? orderId,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User must be logged in to submit feedback.');
    }

    if (serviceRating <= 0 && appRating <= 0 && comment.trim().isEmpty) {
      throw Exception('Please provide at least a rating or a comment.');
    }

    _submitting = true;
    notifyListeners();

    try {
      // Load user's nickname for denormalized storage (fast display later)
      String nickname = user.email?.split('@').first ?? 'User';
      try {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        final data = doc.data();
        if (data != null && (data['nickname']?.toString().isNotEmpty ?? false)) {
          nickname = data['nickname'].toString();
        }
      } catch (_) {}

      await _firestore.collection('feedback').add({
        'userId': user.uid,
        'serviceRating': serviceRating,
        'appRating': appRating,
        'comment': comment.trim(),
        'userNickname': nickname,
        'orderId': orderId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  // Admin: fetch feedback stream ordered by createdAt desc
  Stream<List<FeedbackEntry>> watchAllFeedback({int limit = 50}) {
    return _firestore
        .collection('feedback')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map((d) => FeedbackEntry.fromDoc(d)).toList());
  }
}

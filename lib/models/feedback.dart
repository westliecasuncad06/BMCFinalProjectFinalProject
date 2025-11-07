import 'package:cloud_firestore/cloud_firestore.dart';

class FeedbackEntry {
  final String id; // Firestore document ID
  final String userId;
  final double serviceRating; // 1.0 - 5.0
  final double appRating; // 1.0 - 5.0
  final String comment;
  final String? orderId; // optional link to an order
  final DateTime createdAt;

  FeedbackEntry({
    required this.id,
    required this.userId,
    required this.serviceRating,
    required this.appRating,
    required this.comment,
    required this.createdAt,
    this.orderId,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'serviceRating': serviceRating,
      'appRating': appRating,
      'comment': comment,
      'orderId': orderId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory FeedbackEntry.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FeedbackEntry.fromMap(id: doc.id, data: data);
  }

  factory FeedbackEntry.fromMap({required String id, required Map<String, dynamic> data}) {
    return FeedbackEntry(
      id: id,
      userId: data['userId'] ?? '',
      serviceRating: (data['serviceRating'] as num?)?.toDouble() ?? 0,
      appRating: (data['appRating'] as num?)?.toDouble() ?? 0,
      comment: data['comment'] ?? '',
      orderId: data['orderId'],
      createdAt: (data['createdAt'] is Timestamp)
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}

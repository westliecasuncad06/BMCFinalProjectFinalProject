import 'package:flutter_test/flutter_test.dart';
import 'package:ecommerce_app/models/feedback.dart';
// No Firestore import needed for this unit test.

void main() {
  test('FeedbackEntry toMap/fromMap round trip', () {
    final now = DateTime.now();
    final entry = FeedbackEntry(
      id: 'abc',
      userId: 'user123',
      serviceRating: 4.0,
      appRating: 5.0,
      comment: 'Great service and smooth app!',
      createdAt: now,
      orderId: 'order789',
    );

    final map = entry.toMap();
    expect(map['userId'], 'user123');
    expect(map['serviceRating'], 4.0);
    expect(map['appRating'], 5.0);
    expect(map['comment'], 'Great service and smooth app!');
    expect(map['orderId'], 'order789');

  // Build from a map as Firestore would provide
  final restored = FeedbackEntry.fromMap(id: 'doc1', data: map);

    expect(restored.userId, entry.userId);
    expect(restored.serviceRating, entry.serviceRating);
    expect(restored.appRating, entry.appRating);
    expect(restored.comment, entry.comment);
    expect(restored.orderId, entry.orderId);
  });
}

# ecommerce_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.



---

## Feedback Feature

Users can now leave feedback about the service and the app, and admins can review all feedback in a dedicated view.

- User: Go to Profile > "Leave Feedback" to rate service and app (1–5 stars) and optionally add a comment. Submissions are stored in Firestore under the `feedback` collection.
- Admin: Open Admin Panel > "View Feedback" to see the latest submissions with ratings, comments, and timestamps.

Firestore collection: `feedback`
- Fields: `userId` (string), `serviceRating` (number), `appRating` (number), `comment` (string), `orderId` (string, optional), `createdAt` (timestamp)

Security rules (example guidance):
- Allow authenticated users to create their own feedback documents.
- Allow admins to read all feedback documents.
- Consider denying edits/deletes by users after creation.

Indexes: Not required for the current queries (single `orderBy(createdAt)`), but if you add filters or composites later, generate indexes via the Firestore error prompt.

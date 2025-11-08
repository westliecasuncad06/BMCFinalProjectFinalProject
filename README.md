# Coffee eCommerce App

Modern Flutter e-commerce application with Firebase backend (Auth, Firestore) and rich coffee-themed UI.

## Core Features
* User authentication (Firebase Auth)
* Product listing & detail screens
* Shopping cart and order placement
* Real-time chat with admin
* Admin order management panel
* Feedback collection & review (users submit, admin views)
* Admin product creation (name, description, price, image URL)
* NEW: Admin product editing (update all fields) & availability toggling
* NEW: Unavailable product UX overlay (users see product but can’t add to cart)

## Firestore Collections Overview
| Collection | Purpose | Key Fields |
|-----------|---------|------------|
| `users` | Profiles & roles | `role` ('user' or 'admin'), auth uid reference |
| `products` | Product catalog | `name`, `description`, `price`, `imageUrl`, `available` (bool, default true), `createdAt`, `updatedAt` |
| `orders` | Order tracking | items array, totals, status |
| `chats` | User ↔ Admin messaging | message list, unread counters |
| `feedback` | Ratings & comments | `serviceRating`, `appRating`, `comment`, `userId`, `createdAt` |

## Product Availability Behavior
* When `available == true`: normal UI, price and Add to Cart enabled.
* When `available == false`:
	* Grid card: dark overlay + "Unavailable" label; add icon replaced with block icon.
	* Detail screen: dimmed image overlay + price replaced with em dash; button text changes to "Unavailable" and submits nothing.
* Missing `available` field defaults to `true` for backward compatibility.

### Migrating Older Products
If existing product documents lack `available`, you can optionally add it in bulk:
```dart
final firestore = FirebaseFirestore.instance;
final batch = firestore.batch();
final products = await firestore.collection('products').get();
for (final doc in products.docs) {
	if (!(doc.data().containsKey('available'))) {
		batch.update(doc.reference, {'available': true});
	}
}
await batch.commit();
```

## Admin Manage Products Screen
Accessible via Admin Panel → "Manage Products".
* Lists all products with image, price, availability state.
* Switch instantly updates availability.
* Edit icon opens form to modify: name, description, price, image URL, and availability.

## Feedback Feature (Recap)
Users can leave service & app ratings plus comments; admins view all submissions.
* Collection: `feedback`
* Fields: `userId`, `serviceRating`, `appRating`, `comment`, `orderId?`, `createdAt`
* Suggested rules: users can create their own docs; admins can read all; consider write-once semantics.

## Future Enhancements (Ideas)
* Image upload (Firebase Storage) instead of raw URL
* Search & category filtering for products
* Order status notifications (push) 
* Analytics dashboard for admin
* Dark mode theme variant

## Development Notes
Run locally:
```bash
flutter pub get
flutter run
```
Build release APK:
```bash
flutter build apk --release
```
The generated file appears under `build/app/outputs/flutter-apk/app-release.apk`.

---
Generated with iterative development; keep dependencies updated with `flutter pub outdated`.

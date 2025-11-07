import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // For formatting the date

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final User? _user = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 1. This function will mark all unread notifications as "read"
  Future<void> _markNotificationsAsRead(List<QueryDocumentSnapshot> docs) async {
    // 2. Use a "WriteBatch" to update multiple documents at once
    final batch = _firestore.batch();

    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      if (data['isRead'] == false) {
        // 3. If it's unread, add an "update" operation to the batch
        batch.update(doc.reference, {'isRead': true});
      }
    }

    // 4. "Commit" the batch, sending all updates to Firestore
    try {
      await batch.commit();
    } catch (e) {
      // Non-fatal: log if commit fails
      if (mounted) {
        // Use debugPrint to avoid analyzer avoid_print lint
        debugPrint('Failed to mark notifications as read: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          // Mark all as read action
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: 'Mark all as read',
            onPressed: _user == null
                ? null
                : () async {
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      // Query unread notifications for this user
            final unreadQuery = await _firestore
                          .collection('notifications')
              .where('userId', isEqualTo: _user.uid)
                          .where('isRead', isEqualTo: false)
                          .get();

                      if (unreadQuery.docs.isEmpty) {
                        messenger.showSnackBar(
                          const SnackBar(content: Text('All caught up!')),
                        );
                        return;
                      }

                      await _markNotificationsAsRead(unreadQuery.docs);

                      messenger.showSnackBar(
                        SnackBar(
                          content: Text('Marked ${unreadQuery.docs.length} as read'),
                        ),
                      );
                    } catch (e) {
                      messenger.showSnackBar(
                        SnackBar(content: Text('Failed to mark all as read: $e')),
                      );
                    }
                  },
          ),
        ],
      ),
      body: _user == null
          ? const Center(child: Text('Please log in.'))
          : StreamBuilder<QuerySnapshot>(
              // Get notifications for this user. We'll sort client-side to avoid
              // composite index requirements (userId + createdAt).
              stream: _firestore
                  .collection('notifications')
                  .where('userId', isEqualTo: _user.uid)
                  .snapshots(),
              
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        'Failed to load notifications:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('You have no notifications.'));
                }

                // Copy and sort by createdAt DESC (nulls last)
                final docs = snapshot.data!.docs.toList()
                  ..sort((a, b) {
                    final ad = a.data() as Map<String, dynamic>;
                    final bd = b.data() as Map<String, dynamic>;
                    final at = ad['createdAt'] as Timestamp?;
                    final bt = bd['createdAt'] as Timestamp?;
                    if (at == null && bt == null) return 0;
                    if (at == null) return 1; // nulls last
                    if (bt == null) return -1;
                    return bt.compareTo(at); // desc
                  });

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final timestamp = (data['createdAt'] as Timestamp?);
                    final formattedDate = timestamp != null
                        ? DateFormat('MM/dd/yy hh:mm a').format(timestamp.toDate())
                        : '';
                    
                    // 7. Check if this notification was *just* read
                    final bool wasUnread = data['isRead'] == false;

                    return ListTile(
                      // 8. Show a "new" icon if it was unread
                      leading: wasUnread
                          ? const Icon(Icons.circle, color: Colors.deepPurple, size: 12)
                          : const Icon(Icons.circle_outlined, color: Colors.grey, size: 12),
                      title: Text(
                        data['title'] ?? 'No Title',
                        style: TextStyle(
                          fontWeight: wasUnread ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      subtitle: Text(
                        '${data['body'] ?? ''}\n$formattedDate',
                      ),
                      isThreeLine: true,
                      onTap: () async {
                        // Mark a single notification as read when tapped
                        if (wasUnread) {
                          final messenger = ScaffoldMessenger.of(context);
                          try {
                            await doc.reference.update({'isRead': true});
                          } catch (e) {
                            messenger.showSnackBar(
                              SnackBar(content: Text('Failed to mark as read: $e')),
                            );
                          }
                        }
                      },
                    );
                  },
                );
              },
            ),
    );
  }
}

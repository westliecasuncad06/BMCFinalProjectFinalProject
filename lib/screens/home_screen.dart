import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ecommerce_app/screens/admin_panel_screen.dart';
import 'package:ecommerce_app/screens/order_history_screen.dart';
import 'package:ecommerce_app/widgets/product_card.dart';
import 'package:ecommerce_app/screens/product_detail_screen.dart';
import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/cart_screen.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_app/screens/profile_screen.dart';
import 'package:ecommerce_app/screens/chat_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/widgets/notification_icon.dart';
import 'package:google_fonts/google_fonts.dart';
import '../main.dart';

// 3. Change StatelessWidget to StatefulWidget
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// 5. Rename the main class to _HomeScreenState and extend State
class _HomeScreenState extends State<HomeScreen> {
  // 1. A state variable to hold the user's role. Default to 'user'.
  String _userRole = 'user';

  // 2. Get the current user from Firebase Auth
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 3. This function runs ONCE when the screen is first created
  @override
  void initState() {
    super.initState();
    // 4. Call our function to get the role as soon as the screen loads
    _fetchUserRole();
  }

  // 5. This is our new function to get data from Firestore
  Future<void> _fetchUserRole() async {
    // 6. If no one is logged in, do nothing
    if (_currentUser == null) return;
    try {
      // 7. Go to the 'users' collection, find the document
      //    matching the current user's ID
    final doc = await FirebaseFirestore.instance
      .collection('users')
      .doc(_currentUser.uid)
      .get();

      // 8. If the document exists...
      if (doc.exists && doc.data() != null) {
        // 9. ...call setState() to save the role to our variable
        setState(() {
          final data = doc.data()!;
          if (data.containsKey('role') && data['role'] is String) {
            _userRole = data['role'] as String;
          }
        });
      }
    } catch (e) {
      print("Error fetching user role: $e");
      // If there's an error, they'll just keep the 'user' role
    }
  }

  // NOTE: Sign-out moved to the Profile screen. HomeScreen no longer exposes _signOut.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCream,
      appBar: AppBar(
        backgroundColor: kFoam,
        elevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.coffee, color: kCoffeeBean, size: 28),
            const SizedBox(width: 8),
            Text(
              'Coffee Shop',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: kEspresso,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          // Cart icon with badge
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Container(
                margin: const EdgeInsets.only(right: 8),
                child: Badge(
                  label: Text(
                    cart.itemCount.toString(),
                    style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                  isLabelVisible: cart.itemCount > 0,
                  backgroundColor: kCaramel,
                  child: IconButton(
                    icon: Icon(Icons.shopping_bag_outlined, color: kCoffeeBean),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const CartScreen()),
                      );
                    },
                  ),
                ),
              );
            },
          ),
          // My Orders
          IconButton(
            icon: Icon(Icons.receipt_long_outlined, color: kCoffeeBean),
            tooltip: 'My Orders',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const OrderHistoryScreen(),
                ),
              );
            },
          ),
          // Notifications
          const NotificationIcon(),
          // Admin panel (if admin)
          if (_userRole == 'admin')
            IconButton(
              icon: Icon(Icons.admin_panel_settings_outlined, color: kCoffeeBean),
              tooltip: 'Admin Panel',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const AdminPanelScreen(),
                  ),
                );
              },
            ),
          // Profile
          IconButton(
            icon: Icon(Icons.person_outline, color: kCoffeeBean),
            tooltip: 'Profile',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      // Contact Admin FAB with modern design
      floatingActionButton: _userRole == 'user' && _currentUser != null
          ? StreamBuilder<DocumentSnapshot>(
              stream: _firestore.collection('chats').doc(_currentUser.uid).snapshots(),
              builder: (context, snapshot) {
                int unreadCount = 0;
                if (snapshot.hasData && snapshot.data!.exists) {
                  final data = snapshot.data!.data();
                  if (data != null) {
                    unreadCount = (data as Map<String, dynamic>)['unreadByUserCount'] ?? 0;
                  }
                }

                return Badge(
                  label: Text('$unreadCount'),
                  isLabelVisible: unreadCount > 0,
                  backgroundColor: kCaramel,
                  child: FloatingActionButton.extended(
                    backgroundColor: kCoffeeBean,
                    foregroundColor: kFoam,
                    elevation: 4,
                    icon: const Icon(Icons.support_agent),
                    label: Text(
                      'Contact Admin',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => ChatScreen(
                            chatRoomId: _currentUser.uid,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            )
          : null,

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header section with greeting
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: kFoam,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
              boxShadow: [
                BoxShadow(
                  color: kEspresso.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome! ☕',
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: kEspresso,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Discover your perfect brew',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    color: kMocha,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Products section title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Our Menu',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: kEspresso,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Products grid
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('products')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: kCoffeeBean,
                      strokeWidth: 3,
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 64, color: kMocha),
                        const SizedBox(height: 16),
                        Text(
                          'Error: ${snapshot.error}',
                          style: GoogleFonts.poppins(color: kMocha),
                        ),
                      ],
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.coffee_outlined, size: 80, color: kLatte),
                        const SizedBox(height: 16),
                        Text(
                          'No products found',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: kMocha,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Check back soon!',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: kLatte,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Filter out archived products (treat missing 'archived' as false = active)
                final products = snapshot.data!.docs.where((d) {
                  final data = d.data() as Map<String, dynamic>;
                  return data['archived'] != true; // hide archived
                }).toList();

                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final productDoc = products[index];
                    final productData = productDoc.data() as Map<String, dynamic>;

                    final name = productData['name']?.toString() ?? 'Unnamed';
                    final price = (productData['price'] is num)
                        ? (productData['price'] as num).toDouble()
                        : double.tryParse('${productData['price']}') ?? 0.0;
                    final imageUrl = productData['imageUrl']?.toString() ?? '';
                    // (Optional) You could visually mark archived items if ever passed in, but they are filtered out.
          final available = (productData['available'] is bool)
            ? productData['available'] as bool
            : true; // default true if missing

                    return ProductCard(
                      productName: name,
                      price: price,
                      imageUrl: imageUrl,
                      available: available,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => ProductDetailScreen(
                              productData: productData,
                              productId: productDoc.id,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

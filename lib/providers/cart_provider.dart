import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// 1. A simple class to hold the data for an item in the cart
class CartItem {
  final String id; // The unique product ID
  final String name;
  final double price;
  int quantity; // Quantity can change

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
  });

  // 1. A method to convert our CartItem object into a Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'quantity': quantity,
    };
  }

  // 2. A factory constructor to create a CartItem from a Map
  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      quantity: (json['quantity'] as num).toInt(),
    );
  }
}

// 2. The CartProvider class "mixes in" ChangeNotifier
class CartProvider with ChangeNotifier {
  // private list (no longer final because we'll replace it when loading)
  List<CartItem> _items = [];

  // Will hold the current user's ID
  String? _userId;
  // To listen to auth changes and cancel later
  StreamSubscription<User?>? _authSubscription;

  // Firebase instances
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // public getter to read items
  List<CartItem> get items => _items;

  // total quantity (cleaner with fold)
  int get itemCount {
    return _items.fold<int>(0, (total, item) => total + item.quantity);
  }

  // subtotal: total price before tax
  double get subtotal {
    double total = 0.0;
    for (var item in _items) {
      total += (item.price * item.quantity);
    }
    return total;
  }

  // VAT (12%)
  double get vat {
    return subtotal * 0.12;
  }

  // Final total including VAT
  double get totalPriceWithVat {
    return subtotal + vat;
  }

  // 7. Constructor: now empty; auth listener is initialized explicitly from main.dart
  CartProvider() {
    print('CartProvider created.');
  }

  // Public method to initialize auth state listener (moved out of constructor)
  void initializeAuthListener() {
    print('CartProvider auth listener initialized');
    _authSubscription = _auth.authStateChanges().listen((User? user) {
      if (user == null) {
        // User logged out
        print('User logged out, clearing cart.');
        _userId = null;
        _items = [];
      } else {
        // User logged in
        print('User logged in: ${user.uid}. Fetching cart...');
        _userId = user.uid;
        _fetchCart();
      }
      notifyListeners();
    });
  }

  // add item (now accepts a quantity)
  void addItem(String id, String name, double price, int quantity) {
    var index = _items.indexWhere((item) => item.id == id);

    if (index != -1) {
      // If the item already exists, add the incoming quantity to the existing one
      _items[index].quantity += quantity;
    } else {
      // If this is a new item, create it with the specified quantity
      _items.add(CartItem(id: id, name: name, price: price, quantity: quantity));
    }

    _saveCart();
    notifyListeners();
  }

  // remove item
  void removeItem(String id) {
    _items.removeWhere((item) => item.id == id);
    _saveCart();
    notifyListeners();
  }

  // 1. Creates an order in the 'orders' collection
  Future<void> placeOrder() async {
    if (_userId == null || _items.isEmpty) {
      throw Exception('Cart is empty or user is not logged in.');
    }

    try {
      final List<Map<String, dynamic>> cartData =
          _items.map((item) => item.toJson()).toList();

      // New breakdown values
      final double sub = subtotal;
      final double v = vat;
      final double total = totalPriceWithVat;
      final int count = itemCount;

      // Fetch user's nickname for denormalized storage
      String userNickname = _auth.currentUser?.email?.split('@').first ?? 'User';
      try {
        final doc = await _firestore.collection('users').doc(_userId).get();
        final data = doc.data();
        if (data != null && (data['nickname']?.toString().isNotEmpty ?? false)) {
          userNickname = data['nickname'].toString();
        }
      } catch (_) {}

      await _firestore.collection('orders').add({
        'userId': _userId,
        'userNickname': userNickname,
        'items': cartData,
        'subtotal': sub,
        'vat': v,
        // Keep the field name 'totalPrice' for compatibility with other parts
        'totalPrice': total,
        'itemCount': count,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error placing order: $e');
      rethrow;
    }
  }

  // 2. Clears the cart locally AND in Firestore
  Future<void> clearCart() async {
    _items = [];

    if (_userId != null) {
      try {
        await _firestore.collection('userCarts').doc(_userId).set({
          'cartItems': [],
        });
        print('Firestore cart cleared.');
      } catch (e) {
        print('Error clearing Firestore cart: $e');
      }
    }

    notifyListeners();
  }

  // 8. Fetches the cart from Firestore
  Future<void> _fetchCart() async {
    if (_userId == null) return;

    try {
      final doc = await _firestore.collection('userCarts').doc(_userId).get();

      if (doc.exists) {
        final data = doc.data();
        if (data != null && data['cartItems'] != null) {
          final List<dynamic> cartData = data['cartItems'] as List<dynamic>;
          _items = cartData
              .map((item) => CartItem.fromJson(Map<String, dynamic>.from(item)))
              .toList();
          print('Cart fetched successfully: ${_items.length} items');
        } else {
          _items = [];
        }
      } else {
        _items = [];
      }
    } catch (e) {
      print('Error fetching cart: $e');
      _items = [];
    }
    notifyListeners();
  }

  // 9. Saves the current local cart to Firestore
  Future<void> _saveCart() async {
    if (_userId == null) return;

    try {
      final List<Map<String, dynamic>> cartData =
          _items.map((item) => item.toJson()).toList();

      await _firestore.collection('userCarts').doc(_userId).set({
        'cartItems': cartData,
      });
      print('Cart saved to Firestore');
    } catch (e) {
      print('Error saving cart: $e');
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}

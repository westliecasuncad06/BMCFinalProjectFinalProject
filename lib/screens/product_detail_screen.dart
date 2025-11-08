import 'package:flutter/material.dart';
import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../main.dart';
import '../widgets/coffee_button.dart';
import '../widgets/peso_text.dart';
import '../utils/image_url.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> productData;
  final String productId;

  const ProductDetailScreen({
    super.key,
    required this.productData,
    required this.productId,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;

  void _incrementQuantity() {
    setState(() => _quantity++);
  }

  void _decrementQuantity() {
    if (_quantity > 1) {
      setState(() => _quantity--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String name = widget.productData['name'] ?? 'Unnamed';
    final String description = widget.productData['description'] ?? '';
    final String imageUrl = widget.productData['imageUrl'] ?? '';
    final double price = (widget.productData['price'] is num)
        ? (widget.productData['price'] as num).toDouble()
        : double.tryParse('${widget.productData['price']}') ?? 0.0;
    final bool available = (widget.productData['available'] is bool)
        ? widget.productData['available'] as bool
        : true;

    final cart = Provider.of<CartProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: kCream,
      body: CustomScrollView(
        slivers: [
          // Modern app bar with image
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: kCoffeeBean,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: kFoam.withOpacity(0.9),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(Icons.arrow_back, color: kEspresso),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    prepareNetworkImageUrl(imageUrl),
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: kCream,
                        child: Center(
                          child: CircularProgressIndicator(color: kCoffeeBean),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      print(
                        'Product detail image load error for URL: $imageUrl',
                      );
                      print('Error: $error');
                      return Container(
                        color: kCream,
                        child: Icon(
                          Icons.coffee_outlined,
                          size: 100,
                          color: kLatte,
                        ),
                      );
                    },
                  ),
                  if (!available)
                    Container(
                      color: Colors.black.withOpacity(0.5),
                      child: Center(
                        child: Text(
                          'Currently Unavailable',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  // Gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          kEspresso.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                color: kFoam,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product name
                    Text(
                      name,
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: kEspresso,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Price with coffee bean icon
                    Row(
                      children: [
                        Icon(Icons.coffee, color: kCaramel, size: 24),
                        const SizedBox(width: 8),
                        available
                            ? PesoText(
                                amount: price,
                                style: GoogleFonts.poppins(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  color: kCoffeeBean,
                                ),
                              )
                            : Text(
                                '—',
                                style: GoogleFonts.poppins(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  color: kLatte,
                                ),
                              ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    Divider(color: kLatte.withOpacity(0.5), thickness: 1),

                    const SizedBox(height: 24),

                    // About section
                    Text(
                      'About this brew',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: kEspresso,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      description,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        height: 1.6,
                        color: kMocha,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Quantity selector
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: kCream,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: kLatte, width: 1.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Quantity',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: kEspresso,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Minus button
                              GestureDetector(
                                onTap: _decrementQuantity,
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: _quantity > 1 ? kCoffeeBean : kLatte,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.remove,
                                    color: kFoam,
                                    size: 24,
                                  ),
                                ),
                              ),

                              // Quantity display
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                ),
                                child: Text(
                                  '$_quantity',
                                  style: GoogleFonts.poppins(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w700,
                                    color: kEspresso,
                                  ),
                                ),
                              ),

                              // Plus button
                              GestureDetector(
                                onTap: _incrementQuantity,
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: kCoffeeBean,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.add,
                                    color: kFoam,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Add to cart button
                    CoffeeButton(
                      text: available ? 'Add to Cart' : 'Unavailable',
                      onPressed: () {
                        if (!available)
                          return; // Guard: do nothing if unavailable
                        cart.addItem(widget.productId, name, price, _quantity);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                Icon(Icons.check_circle, color: kFoam),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Added $_quantity x $name to cart!',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            backgroundColor: kCoffeeBean,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      style: CoffeeButtonStyle.gradient,
                      icon: available
                          ? Icons.shopping_cart_outlined
                          : Icons.block,
                      width: double.infinity,
                      height: 56,
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

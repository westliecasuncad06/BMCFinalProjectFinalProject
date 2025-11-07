import 'package:flutter/material.dart';
import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/auth_wrapper.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_app/providers/feedback_provider.dart';
import 'package:google_fonts/google_fonts.dart';

// ☕ MODERN COFFEE THEME COLOR PALETTE ☕
const Color kEspresso = Color(0xFF3E2723);        // Deep espresso brown - primary dark
const Color kCoffeeBean = Color(0xFF5D4037);      // Rich coffee bean brown - primary
const Color kMocha = Color(0xFF795548);           // Warm mocha - secondary
const Color kLatte = Color(0xFFBCAAA4);           // Creamy latte - accent light
const Color kCream = Color(0xFFEFEBE9);           // Cream - background
const Color kFoam = Color(0xFFFAF8F7);            // Foam white - card background
const Color kCaramel = Color(0xFFD4A574);         // Caramel accent - highlights
const Color kCinnamon = Color(0xFFB7856F);        // Cinnamon - warm accent

void main() async {
  // 1. Preserve splash screen
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // 2. Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 3. Ensure web/local persistence (safe across platforms)
  try {
    await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
  } catch (_) {
    // Ignored if not supported on this platform
  }

  // 4. Create CartProvider instance BEFORE runApp
  final cartProvider = CartProvider();

  // 5. Initialize auth listener explicitly to avoid splash deadlock
  cartProvider.initializeAuthListener();

  // 6. Provide existing instance using .value
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: cartProvider),
        ChangeNotifierProvider(create: (_) => FeedbackProvider()),
      ],
      child: const MyApp(),
    ),
  );

  // 7. Remove splash screen after setup completes
  FlutterNativeSplash.remove();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Coffee eCommerce',
      theme: ThemeData(
        // Modern coffee color scheme
        colorScheme: ColorScheme.fromSeed(
          seedColor: kCoffeeBean,
          brightness: Brightness.light,
          primary: kCoffeeBean,
          onPrimary: kFoam,
          secondary: kCaramel,
          onSecondary: kEspresso,
          tertiary: kMocha,
          surface: kFoam,
          background: kCream,
          onBackground: kEspresso,
        ),
        useMaterial3: true,
        
        scaffoldBackgroundColor: kCream,

        // Modern typography with Google Fonts
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme.apply(
            bodyColor: kEspresso,
            displayColor: kEspresso,
          ),
        ),

        // Elevated button with modern coffee design
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kCoffeeBean,
            foregroundColor: kFoam,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
            elevation: 2,
            shadowColor: kEspresso.withOpacity(0.3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),

        // Outlined button style
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: kCoffeeBean,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
            side: BorderSide(color: kCoffeeBean, width: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),

        // Text button style
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: kCoffeeBean,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            textStyle: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        // Input decoration theme
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: kFoam,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: kLatte),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: kLatte, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: kCoffeeBean, width: 2.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.red.shade400, width: 1.5),
          ),
          labelStyle: GoogleFonts.poppins(
            color: kMocha,
            fontSize: 15,
          ),
          hintStyle: GoogleFonts.poppins(
            color: kLatte,
            fontSize: 14,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        ),

        // Card theme with modern coffee aesthetics
        cardTheme: CardThemeData(
          elevation: 3,
          shadowColor: kEspresso.withOpacity(0.1),
          color: kFoam,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          clipBehavior: Clip.antiAlias,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        
        // Modern AppBar theme
        appBarTheme: AppBarTheme(
          backgroundColor: kFoam,
          foregroundColor: kEspresso,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.poppins(
            color: kEspresso,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
          iconTheme: IconThemeData(color: kEspresso, size: 24),
        ),

        // Floating Action Button theme
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: kCaramel,
          foregroundColor: kFoam,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),

        // Chip theme
        chipTheme: ChipThemeData(
          backgroundColor: kCream,
          selectedColor: kCoffeeBean,
          labelStyle: GoogleFonts.poppins(fontSize: 13),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),

        // Divider theme
        dividerTheme: DividerThemeData(
          color: kLatte.withOpacity(0.5),
          thickness: 1,
          space: 1,
        ),

        // Icon theme
        iconTheme: IconThemeData(
          color: kCoffeeBean,
          size: 24,
        ),

        // Bottom navigation bar theme
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: kFoam,
          selectedItemColor: kCoffeeBean,
          unselectedItemColor: kLatte,
          selectedLabelStyle: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
          type: BottomNavigationBarType.fixed,
          elevation: 8,
        ),
      ),

      home: const AuthWrapper(),
    );
  }
}

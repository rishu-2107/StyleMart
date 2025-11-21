import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:style_mart_app/splash_screen.dart';
import 'package:style_mart_app/screens/auth/login_page.dart';
import 'package:style_mart_app/screens/home/home_screen.dart';
import 'package:style_mart_app/screens/checkout/checkout_screen.dart';
import 'package:style_mart_app/screens/categories/categories_screen.dart';
import 'package:style_mart_app/screens/product/product_listing_screen.dart';
import 'package:style_mart_app/providers/cart_provider.dart';


Future<void> main() async {

  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CartProvider(),
      child: MaterialApp(
        title: 'StyleMart',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: const Color(0xFFB00020),
          primarySwatch: Colors.red,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFB00020),
            foregroundColor: Colors.white,
            iconTheme: IconThemeData(color: Colors.white),
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: const BorderSide(color: Color(0xFFB00020), width: 2.0),
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
            hintStyle: const TextStyle(color: Colors.grey),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFFB00020),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontFamily: 'sans-serif',
              ),
            ),
          ),
          textTheme: const TextTheme(
            bodyLarge: TextStyle(fontFamily: 'sans-serif'),
            bodyMedium: TextStyle(fontFamily: 'sans-serif'),
            bodySmall: TextStyle(fontFamily: 'sans-serif'),
          ),
        ),
        // CHANGE THIS LINE: Set SplashScreen as the initial screen
        home: const SplashScreen(), // <-- CHANGE THIS LINE
        routes: {
          '/login': (context) => const LoginPage(),
          '/home': (context) => const HomeScreen(),
          '/checkout': (context) => const CheckoutScreen(),
          '/categories': (context) => const CategoriesScreen(),
        },
      ),
    );
  }
}
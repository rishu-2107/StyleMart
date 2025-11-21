// lib/screens/checkout/order_confirmation_screen.dart
import 'package:flutter/material.dart';
import 'package:style_mart_app/screens/home/home_screen.dart';
import 'package:style_mart_app/screens/profile/order_history_screen.dart';

class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Confirmed', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.green, // Green for success
        automaticallyImplyLeading: false, // No back button
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Colors.green,
                size: 100,
              ),
              const SizedBox(height: 24),
              const Text(
                'Your Order Has Been Placed!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
              ),
              const SizedBox(height: 16),
              const Text(
                'Thank you for your purchase. You will receive an email confirmation shortly.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                        (Route<dynamic> route) => false, // Go to home and clear stack
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  textStyle: const TextStyle(fontSize: 18),
                ),
                child: const Text('Continue Shopping'),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const OrderHistoryScreen()),
                        (Route<dynamic> route) => false, // Go to order history and clear stack
                  );
                },
                child: const Text(
                  'View Order History',
                  style: TextStyle(color: Colors.deepPurple, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
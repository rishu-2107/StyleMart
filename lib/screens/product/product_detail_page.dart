import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class ProductDetailPage extends StatelessWidget {
  final String productId;
  final String productName;
  final String imageUrl;
  final String price;

  const ProductDetailPage({
    super.key,
    required this.productId,
    required this.productName,
    required this.imageUrl,
    required this.price,
  });

  void _addToCart(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login to add to cart.")),
      );
      return;
    }

    final userId = user.uid;
    final numericPrice = price.replaceAll(RegExp(r'[^\d.]'), '');

    final cartRef = FirebaseDatabase.instance
        .ref()
        .child('Users')
        .child(userId)
        .child('Cart')
        .child(productId);

    await cartRef.update({
      'name': productName,
      'image': imageUrl,
      'price': numericPrice,
      'quantity': 1,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$productName added to cart!')),
    );
  }



  @override
  Widget build(BuildContext context) {
    final Color primaryAppColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: Text(productName),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'product-$productId',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 300,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(child: CircularProgressIndicator());
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(child: Icon(Icons.broken_image, size: 100, color: Colors.grey));
                  },
                ),
              ),
            ),

            const SizedBox(height: 20),
            Text(
              productName,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Price: $price',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: primaryAppColor,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              'Product ID: $productId',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'This is a stylish product made with premium materials. Perfect for your daily wear and special occasions. Buy now and elevate your fashion game!',
              style: TextStyle(
                fontSize: 16,
                color: Colors.black54,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _addToCart(context),
                icon: const Icon(Icons.shopping_cart),
                label: const Text('Add to Cart'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
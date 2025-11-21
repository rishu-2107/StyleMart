import 'package:flutter/material.dart';
import 'package:style_mart_app/screens/product/product_listing_screen.dart';
import 'package:style_mart_app/widgets/background_wrapper.dart'; // Import the wrapper

class CategoriesScreen extends StatelessWidget {
  final ScrollController? scrollController; // Accept ScrollController from HomeScreen

  const CategoriesScreen({super.key, this.scrollController});

  // --- MODIFIED: Changed 'image' URLs to local asset paths ---
  final List<Map<String, String>> categories = const [
    {'name': 'Women\'s Fashion', 'image': 'assets/products/dress9.png'},
    {'name': 'Men\'s Fashion', 'image': 'assets/images/men_fashion.png'},
    {'name': 'Kids & Baby', 'image': 'assets/images/kids_baby.png'},
    {'name': 'Electronics', 'image': 'assets/images/electronics.png'},
    {'name': 'Home & Living', 'image': 'assets/images/home_living.png'},
    {'name': 'Beauty & Health', 'image': 'assets/images/beauty_health.png'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // Make Scaffold transparent
      extendBodyBehindAppBar: true,
      extendBody: true,

      // This AppBar is part of the tab content, HomeScreen handles the main AppBar.
      // If this was a standalone screen, you'd put a standard AppBar here.
      // appBar: AppBar(...),

      // Wrap the body with BackgroundWrapper
      body: BackgroundWrapper(
        child: GridView.builder(
          controller: scrollController, // Attach scroll controller here
          padding: const EdgeInsets.all(16.0),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16.0,
            mainAxisSpacing: 16.0,
            childAspectRatio: 0.85,
          ),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProductListingScreen(
                      categoryName: category['name']!,
                    ),
                  ),
                );
              },
              child: Card(
                elevation: 4,
                color: Colors.white.withOpacity(0.9), // Slightly transparent card background
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                        // --- MODIFIED: Changed to Image.asset ---
                        child: Image.asset(
                          category['image']!, // Use the local asset path
                          fit: BoxFit.cover,
                          width: double.infinity,
                          // Optional: Add an errorBuilder for local assets too,
                          // though it's less common for local asset issues
                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Icon(Icons.broken_image, size: 50, color: Colors.grey),
                            );
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        category['name']!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
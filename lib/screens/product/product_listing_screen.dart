// lib/screens/product/product_listing_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:style_mart_app/widgets/background_wrapper.dart';
import 'package:style_mart_app/widgets/product_card.dart';
import 'package:style_mart_app/screens/product/product_detail_page.dart';

class ProductListingScreen extends StatelessWidget {
  final String? categoryName;
  final String? searchQuery;

  const ProductListingScreen({
    super.key,
    this.categoryName,
    this.searchQuery,
  });

  final List<Map<String, String>> allProducts = const [];

  @override
  Widget build(BuildContext context) {
    List<Map<String, String>> filteredProducts = allProducts;

    if (categoryName != null && categoryName!.isNotEmpty) {
      filteredProducts = filteredProducts.where((p) => p['category'] == categoryName).toList();
    }

    if (searchQuery != null && searchQuery!.isNotEmpty) {
      filteredProducts = filteredProducts.where((p) =>
      p['name']!.toLowerCase().contains(searchQuery!.toLowerCase()) ||
          p['category']!.toLowerCase().contains(searchQuery!.toLowerCase())
      ).toList();
    }

    String appBarTitle = 'Products';
    if (categoryName != null && categoryName!.isNotEmpty) {
      appBarTitle = categoryName!;
    } else if (searchQuery != null && searchQuery!.isNotEmpty) {
      appBarTitle = 'Search Results for "$searchQuery"';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(appBarTitle, style: const TextStyle(color: Colors.white)),
      ),
      body: BackgroundWrapper(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: filteredProducts.isEmpty
                ? Center(
              child: Text(
                'No products found ${searchQuery != null ? 'for "$searchQuery"' : ''}${categoryName != null ? ' in "$categoryName"' : ''}.',
                style: const TextStyle(color: Colors.white70, fontSize: 18),
                textAlign: TextAlign.center,
              ),
            )
                : GridView.builder(
              itemCount: filteredProducts.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.7,
              ),
              itemBuilder: (context, index) {
                final product = filteredProducts[index];
                return ProductCard(
                  productId: product['id']!,
                  productName: product['name']!,
                  imageUrl: product['image']!,
                  price: product['price']!,  // Price already with ₹ symbol
                  onTap: () {
                    if (kDebugMode) {
                      debugPrint('DEBUG: Product card for ${product['name']} tapped in listing!');
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProductDetailPage(
                          productId: product['id']!,
                          productName: product['name']!,
                          imageUrl: product['image']!,
                          price: product['price']!,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

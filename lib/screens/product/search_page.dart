// lib/screens/products/search_page.dart
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:style_mart_app/screens/product/product_detail_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isLoading = false;

  void _performSearch(String query) async {
    setState(() {
      _isLoading = true;
      _searchResults.clear();
    });

    final dbRef = FirebaseDatabase.instance.ref().child('products');
    final snapshot = await dbRef.once();

    if (snapshot.snapshot.value != null) {
      final Map<dynamic, dynamic> data = snapshot.snapshot.value as Map;

      List<Map<String, dynamic>> matchedProducts = [];

      data.forEach((key, value) {
        final productName = (value['name'] ?? '').toString().toLowerCase();
        if (productName.contains(query.toLowerCase())) {
          matchedProducts.add({
            'id': value['id'] ?? key,
            'name': value['name'] ?? '',
            'price': value['price'] ?? '',
            'image': value['image'] ?? '',
          });
        }
      });

      setState(() {
        _searchResults = matchedProducts;
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search products...',
            hintStyle: const TextStyle(color: Colors.white70),
            filled: true,
            fillColor: Colors.white.withOpacity(0.2),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
              borderSide: BorderSide.none,
            ),
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear, color: Colors.white),
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchResults = [];
                });
              },
            ),
          ),
          style: const TextStyle(color: Colors.white),
          onSubmitted: _performSearch,
        ),
        backgroundColor: Colors.deepPurple,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _searchResults.isEmpty
          ? const Center(
        child: Text(
          'Start typing to search for products.',
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      )
          : ListView.builder(
        itemCount: _searchResults.length,
        itemBuilder: (context, index) {
          final product = _searchResults[index];
          return ListTile(
            leading: Image.network(product['image'], width: 50, height: 50, fit: BoxFit.cover),
            title: Text(product['name'], style: const TextStyle(color: Colors.black)),
            subtitle: Text("₹${product['price']}"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductDetailPage(
                    productId: product['id'],
                    productName: product['name'],
                    imageUrl: product['image'],
                    price: '₹${product['price']}',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

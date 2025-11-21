import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:style_mart_app/screens/profile/seller_order_detail_screen.dart';

class SellerOrdersScreen extends StatefulWidget {
  const SellerOrdersScreen({super.key});

  @override
  State<SellerOrdersScreen> createState() => _SellerOrdersScreenState();
}

class _SellerOrdersScreenState extends State<SellerOrdersScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _ordersRef = FirebaseDatabase.instance.ref().child('Orders');

  List<Map<String, dynamic>> sellerOrders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchSellerOrders();
  }

  Future<void> _fetchSellerOrders() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    try {
      final snapshot = await _ordersRef.get();

      if (snapshot.exists) {
        final Map<String, dynamic> data = Map<String, dynamic>.from(snapshot.value as Map);
        final List<Map<String, dynamic>> loadedOrders = [];

        data.forEach((key, value) {
          final order = Map<String, dynamic>.from(value);
          final itemsList = List<dynamic>.from(order['items'] ?? []);

          final sellerItems = itemsList.where((item) {
            final itemData = Map<String, dynamic>.from(item);
            return itemData['ownerId'] == currentUser.uid;
          }).toList();

          for (var item in sellerItems) {
            final itemData = Map<String, dynamic>.from(item);
            loadedOrders.add({
              'orderId': key,
              'userId': order['userId'], // Needed for status update
              'productName': itemData['name'],
              'productImage': itemData['image'],
              'quantity': itemData['quantity'],
              'price': itemData['price'],
              'total': (double.tryParse(itemData['price'].toString()) ?? 0) *
                  (int.tryParse(itemData['quantity'].toString()) ?? 1),
              'createdAt': order['date'],
              'address': order['address'],
              'payment_method': order['payment_method'],
              'upi_id': order['upi_id'],
              'status': order['status'],
            });
          }
        });

        setState(() {
          sellerOrders = loadedOrders;
          isLoading = false;
        });
      } else {
        setState(() {
          sellerOrders = [];
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching orders: $e')),
      );
    }
  }

  Icon _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return const Icon(Icons.check_circle, color: Colors.green);
      case 'cancelled':
        return const Icon(Icons.cancel, color: Colors.red);
      case 'processing':
      default:
        return const Icon(Icons.hourglass_top, color: Colors.orange);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Product Orders'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : sellerOrders.isEmpty
          ? const Center(child: Text('No orders placed yet.'))
          : ListView.builder(
        itemCount: sellerOrders.length,
        itemBuilder: (context, index) {
          final order = sellerOrders[index];
          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              leading: order['productImage'] != null
                  ? Image.network(
                order['productImage'],
                width: 50,
                height: 50,
                fit: BoxFit.cover,
              )
                  : const Icon(Icons.image_not_supported),

              title: Text(order['productName'] ?? 'Product'),
              subtitle: Text('Qty: ${order['quantity']} | ₹${order['total']}'),

              // ✅ Status Icon
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _getStatusIcon(order['status']),
                  const SizedBox(height: 4),
                  Text(
                    order['createdAt']?.substring(0, 10) ?? '',
                    style: const TextStyle(fontSize: 10),
                  ),
                ],
              ),

              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SellerOrderDetailScreen(order: order),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

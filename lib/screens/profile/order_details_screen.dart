import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class OrderDetailsScreen extends StatefulWidget {
  final String orderId;

  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  Map<String, dynamic>? orderDetails;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchOrderDetails();
  }

  void _fetchOrderDetails() async {
    final orderSnapshot = await _database.child('Orders/${widget.orderId}').get();

    if (orderSnapshot.exists) {
      final data = Map<String, dynamic>.from(orderSnapshot.value as Map);

      setState(() {
        orderDetails = data;
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget buildItemsList(Map<dynamic, dynamic> items) {
    List<Widget> itemWidgets = [];

    items.forEach((key, item) {
      final name = item['name'] ?? 'Item';
      final price = double.tryParse(item['price'].toString()) ?? 0.0;
      final qty = int.tryParse(item['qty'].toString()) ?? 1;

      itemWidgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text('$name x $qty', style: const TextStyle(fontSize: 16))),
              Text('₹${(price * qty).toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );
    });

    return Column(children: itemWidgets);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${widget.orderId}', style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : orderDetails == null
          ? const Center(child: Text('Order details not found.', style: TextStyle(color: Colors.grey)))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order ID: ${widget.orderId}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('Order Date: ${orderDetails!['date'] ?? 'N/A'}', style: const TextStyle(fontSize: 16)),
            Text('Status: ${orderDetails!['status'] ?? 'Unknown'}',
                style: const TextStyle(fontSize: 16, color: Colors.green)),
            const Divider(height: 32),

            const Text('Shipping Address:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(orderDetails!['address'] ?? 'N/A', style: const TextStyle(fontSize: 16)),

            const Divider(height: 32),

            const Text('Payment Method:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(orderDetails!['payment_method'] ?? 'N/A', style: const TextStyle(fontSize: 16)),

            const Divider(height: 32),

            const Text('Order Items:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            if (orderDetails!['items'] is Map)
              buildItemsList(Map<dynamic, dynamic>.from(orderDetails!['items']))
            else
              const Text("No items found in this order.", style: TextStyle(color: Colors.red)),

            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total:',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text('₹${(orderDetails!['total'] ?? 0).toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red)),
              ],
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Reorder clicked (functionality pending)')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Reorder'),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:style_mart_app/screens/profile/order_details_screen.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  List<Map<String, dynamic>> orders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserOrders();
  }

  void _loadUserOrders() async {
    final user = _auth.currentUser;
    if (user != null) {
      final uid = user.uid;
      final orderSnapshot = await _database.child('Users/$uid/orders').get();

      if (orderSnapshot.exists) {
        final orderData = Map<String, dynamic>.from(orderSnapshot.value as Map);

        final List<Map<String, dynamic>> loadedOrders = [];

        orderData.forEach((orderId, value) {
          final order = Map<String, dynamic>.from(value);
          loadedOrders.add({
            'id': orderId,
            'date': order['date'] ?? '',
            'total': double.tryParse(order['total'].toString()) ?? 0.0,
            'status': order['status'] ?? 'Unknown',
          });
        });

        // Optional: latest first
        loadedOrders.sort((a, b) => b['date'].compareTo(a['date']));

        setState(() {
          orders = loadedOrders;
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : orders.isEmpty
          ? const Center(
        child: Text(
          'You have no past orders.',
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            child: ListTile(
              leading: Icon(
                order['status'] == 'Delivered'
                    ? Icons.check_circle
                    : order['status'] == 'Processing'
                    ? Icons.access_time
                    : Icons.cancel,
                color: order['status'] == 'Delivered'
                    ? Colors.green
                    : order['status'] == 'Processing'
                    ? Colors.orange
                    : Colors.red,
              ),
              title: Text('Order #${order['id']}'),
              subtitle: Text(
                '${order['date']} - Total: ₹${order['total'].toStringAsFixed(2)}',
              ),
              trailing: Icon(Icons.arrow_forward_ios, color: Colors.grey[400]),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OrderDetailsScreen(orderId: order['id']),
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

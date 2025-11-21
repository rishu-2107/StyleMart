import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class SellerOrderDetailScreen extends StatefulWidget {
  final Map<String, dynamic> order;

  const SellerOrderDetailScreen({super.key, required this.order});

  @override
  State<SellerOrderDetailScreen> createState() => _SellerOrderDetailScreenState();
}

class _SellerOrderDetailScreenState extends State<SellerOrderDetailScreen> {
  late String currentStatus;
  bool isUpdating = false;

  final List<String> statuses = ['Processing', 'Cancelled', 'Delivered'];

  @override
  void initState() {
    super.initState();
    currentStatus = widget.order['status'] ?? 'Processing';
  }

  Future<void> _updateStatus(String newStatus) async {
    setState(() => isUpdating = true);

    final String? orderId = widget.order['orderId'];
    final String? userId = widget.order['userId'];

    if (orderId == null || userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Missing orderId or userId')),
      );
      setState(() => isUpdating = false);
      return;
    }

    try {
      final DatabaseReference orderRef = FirebaseDatabase.instance.ref('Orders/$orderId');
      final DatabaseReference userOrderRef =
      FirebaseDatabase.instance.ref('Users/$userId/orders/$orderId');

      await orderRef.update({'status': newStatus});
      await userOrderRef.update({'status': newStatus});

      setState(() => currentStatus = newStatus);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status updated to "$newStatus"')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating status: $e')),
      );
    } finally {
      setState(() => isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final String productName = order['productName'] ?? 'Unknown';
    final String imageUrl = order['productImage'] ?? '';
    final int quantity = order['quantity'] ?? 0;
    final double total = (order['total'] as num).toDouble();
    final String createdAt = order['createdAt'] ?? '';
    final String address = order['address'] ?? '';
    final String paymentMethod = order['payment_method'] ?? '';
    final String upiId = order['upi_id'] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Details'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            if (imageUrl.isNotEmpty)
              Center(child: Image.network(imageUrl, height: 200))
            else
              const Icon(Icons.image_not_supported, size: 100),

            const SizedBox(height: 16),
            Text(productName,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Quantity: $quantity'),
            Text('Total: ₹$total'),

            const Divider(height: 32),
            Text('Order Date: ${createdAt.substring(0, 10)}'),

            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Status: ', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 10),
                if (isUpdating)
                  const CircularProgressIndicator()
                else
                  DropdownButton<String>(
                    value: currentStatus,
                    items: statuses.map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null && value != currentStatus) {
                        _updateStatus(value);
                      }
                    },
                  ),
              ],
            ),

            const SizedBox(height: 16),
            const Text('Shipping Address:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(address),

            const SizedBox(height: 16),
            const Text('Payment Info:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Method: ${paymentMethod.toUpperCase()}'),
            if (paymentMethod == 'upi') Text('UPI ID: $upiId'),

            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
              child: const Text('Back to Orders'),
            ),
          ],
        ),
      ),
    );
  }
}

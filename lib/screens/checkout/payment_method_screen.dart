import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:style_mart_app/screens/checkout/order_confirmation_screen.dart';

class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({super.key});

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  String? _selectedPaymentMethod;
  final TextEditingController _upiController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  List<String> savedAddresses = [];
  String? _selectedAddress;

  bool isLoading = false;
  bool isLoadingAddresses = true;

  @override
  void initState() {
    super.initState();
    _fetchSavedAddresses();
  }

  Future<void> _fetchSavedAddresses() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final snapshot = await FirebaseDatabase.instance
          .ref()
          .child('Users/${user.uid}/addresses')
          .get();

      if (snapshot.exists) {
        final Map<dynamic, dynamic> data = Map<dynamic, dynamic>.from(snapshot.value as Map);
        final List<String> addresses = [];

        data.forEach((key, value) {
          final addressStr = value['address']?.toString() ?? '';
          if (addressStr.isNotEmpty) {
            addresses.add(addressStr);
          }
        });

        setState(() {
          savedAddresses = addresses;
          isLoadingAddresses = false;
        });
      } else {
        setState(() {
          savedAddresses = [];
          isLoadingAddresses = false;
        });
      }
    } catch (e) {
      setState(() => isLoadingAddresses = false);
      _showSnack('Failed to load saved addresses: $e');
    }
  }

  Future<void> _placeOrder() async {
    if (_selectedPaymentMethod == null) {
      _showSnack('Please select a payment method.');
      return;
    }

    // Use selected address if available, else use manual input
    final addressToUse = _selectedAddress ?? _addressController.text.trim();

    if (addressToUse.isEmpty) {
      _showSnack('Please select or enter a delivery address.');
      return;
    }

    if (_selectedPaymentMethod == 'upi' && _upiController.text.trim().isEmpty) {
      _showSnack('Please enter a valid UPI ID.');
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showSnack('User not signed in.');
      return;
    }

    setState(() => isLoading = true);

    try {
      final uid = user.uid;
      final cartRef = FirebaseDatabase.instance.ref().child('Users/$uid/Cart');
      final ordersRef = FirebaseDatabase.instance.ref().child('Orders').push();
      final userOrdersRef = FirebaseDatabase.instance.ref().child('Users/$uid/orders/${ordersRef.key}');

      final cartSnapshot = await cartRef.get();

      if (!cartSnapshot.exists) {
        _showSnack('Your cart is empty.');
        setState(() => isLoading = false);
        return;
      }

      final rawCartItems = Map<dynamic, dynamic>.from(cartSnapshot.value as Map);
      final List<Map<String, dynamic>> formattedItems = [];
      double total = 0.0;

      for (var entry in rawCartItems.entries) {
        final key = entry.key;
        final item = Map<String, dynamic>.from(entry.value);

        final price = double.tryParse(item['price'].toString()) ?? 0.0;
        final qty = int.tryParse(item['quantity'].toString()) ?? 1;
        final itemTotal = price * qty;

        final ownerSnapshot = await FirebaseDatabase.instance
            .ref()
            .child('products/$key/ownerId')
            .get();

        final ownerId = ownerSnapshot.exists ? ownerSnapshot.value.toString() : '';

        formattedItems.add({
          'productId': key,
          'name': item['name'],
          'image': item['image'],
          'price': price,
          'quantity': qty,
          'ownerId': ownerId,
        });

        total += itemTotal;
      }

      final orderData = {
        'userId': uid,
        'items': formattedItems,
        'payment_method': _selectedPaymentMethod,
        'upi_id': _selectedPaymentMethod == 'upi' ? _upiController.text.trim() : '',
        'address': addressToUse,
        'date': DateTime.now().toIso8601String(),
        'total': total,
        'status': 'Processing',
      };

      await ordersRef.set(orderData);

      await userOrdersRef.set({
        'id': ordersRef.key,
        'total': total,
        'status': 'Processing',
      });

      await cartRef.remove();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const OrderConfirmationScreen()),
            (route) => false,
      );
    } catch (e) {
      _showSnack('Error placing order: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _upiController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Method'),
        backgroundColor: Colors.deepPurple,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: isLoading || isLoadingAddresses
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select a Payment Method:',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  RadioListTile<String>(
                    title: const Text('UPI (Google Pay, PhonePe, etc.)'),
                    value: 'upi',
                    groupValue: _selectedPaymentMethod,
                    onChanged: (value) => setState(() => _selectedPaymentMethod = value),
                  ),
                  RadioListTile<String>(
                    title: const Text('Cash on Delivery (COD)'),
                    value: 'cod',
                    groupValue: _selectedPaymentMethod,
                    onChanged: (value) => setState(() => _selectedPaymentMethod = value),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            if (_selectedPaymentMethod == 'upi')
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Enter UPI ID',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _upiController,
                        decoration: const InputDecoration(
                          hintText: 'example@upi',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 20),

            const Text(
              'Select Delivery Address:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            savedAddresses.isEmpty
                ? const Text('No saved addresses found. Please enter your address below.')
                : DropdownButtonFormField<String>(
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              hint: const Text('Choose Address'),
              value: _selectedAddress,
              items: savedAddresses
                  .map((address) => DropdownMenuItem(
                value: address,
                child: Text(address),
              ))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  _selectedAddress = val;
                  _addressController.text = val ?? '';
                });
              },
            ),

            const SizedBox(height: 20),

            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Or enter delivery address',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _addressController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'House no, Street, City, Pincode',
                        border: OutlineInputBorder(),
                      ),
                      textInputAction: TextInputAction.done,
                      onChanged: (val) {
                        setState(() {
                          _selectedAddress = null; // clear dropdown if user types manually
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _placeOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                child: const Text('Place Order'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

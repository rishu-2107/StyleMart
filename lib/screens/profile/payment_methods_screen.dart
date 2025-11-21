import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  List<Map<String, dynamic>> paymentMethods = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPaymentMethods();
  }

  Future<void> _loadPaymentMethods() async {
    final user = _auth.currentUser;
    if (user != null) {
      final snapshot = await _database.child('Users/${user.uid}/payment_methods').get();
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        final loaded = data.entries.map((entry) {
          final methodData = Map<String, dynamic>.from(entry.value);
          return {
            'key': entry.key,
            'type': methodData['type'] ?? '',
            'last4': methodData['last4'],
            'email': methodData['email'],
          };
        }).toList();

        setState(() {
          paymentMethods = loaded;
          isLoading = false;
        });
      } else {
        setState(() {
          paymentMethods = [];
          isLoading = false;
        });
      }
    }
  }
  String selectedType = 'UPI';
  TextEditingController valueController = TextEditingController();
  void _showAddDialog() {
    valueController.clear(); // Clear previous input
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: const Text('Add Payment Method'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<String>(
                value: selectedType,
                onChanged: (value) {
                  setStateDialog(() {
                    selectedType = value!;
                  });
                },
                items: ['Visa', 'MasterCard', 'UPI', 'PayPal']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
              ),
              TextField(
                controller: valueController,
                decoration: InputDecoration(
                  hintText: 'Enter $selectedType details',
                ),
                keyboardType: selectedType == 'PayPal'
                    ? TextInputType.emailAddress
                    : TextInputType.text,
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final user = _auth.currentUser;
                if (user != null && valueController.text.isNotEmpty) {
                  final ref = _database.child('Users/${user.uid}/payment_methods');
                  if (selectedType == 'PayPal') {
                    await ref.push().set({
                      'type': selectedType,
                      'email': valueController.text.trim()
                    });
                  } else {
                    await ref.push().set({
                      'type': selectedType,
                      'last4': valueController.text.trim()
                    });
                  }
                  Navigator.pop(context);
                  _loadPaymentMethods();
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _deletePaymentMethod(String key) async {
    final user = _auth.currentUser;
    if (user != null) {
      await _database.child('Users/${user.uid}/payment_methods/$key').remove();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment method removed')),
      );
      _loadPaymentMethods();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Methods', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_card),
            onPressed: _showAddDialog,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : paymentMethods.isEmpty
          ? const Center(
        child: Text('No payment methods saved.',
            style: TextStyle(color: Colors.grey, fontSize: 16)),
      )
          : ListView.builder(
        itemCount: paymentMethods.length,
        itemBuilder: (context, index) {
          final method = paymentMethods[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            elevation: 2,
            child: ListTile(
              leading: Icon(
                method['type'] == 'Visa' || method['type'] == 'MasterCard'
                    ? Icons.credit_card
                    : Icons.account_balance_wallet,
                color: Colors.blueAccent,
              ),
              title: Text(
                method['type'] == 'PayPal'
                    ? 'PayPal (${method['email']})'
                    : '${method['type']} details ${method['last4']}',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.deepPurple),
                onPressed: () => _deletePaymentMethod(method['key']),
              ),
            ),
          );
        },
      ),
    );
  }
}

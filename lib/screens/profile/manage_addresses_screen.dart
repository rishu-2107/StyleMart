import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class ManageAddressesScreen extends StatefulWidget {
  const ManageAddressesScreen({super.key});

  @override
  State<ManageAddressesScreen> createState() => _ManageAddressesScreenState();
}

class _ManageAddressesScreenState extends State<ManageAddressesScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  List<Map<String, dynamic>> addressList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    final user = _auth.currentUser;
    if (user != null) {
      final snapshot = await _database.child('Users/${user.uid}/addresses').get();
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        final loaded = data.entries.map((entry) {
          final addressData = Map<String, dynamic>.from(entry.value);
          return {
            'key': entry.key,
            'address': addressData['address'] ?? '',
          };
        }).toList();

        setState(() {
          addressList = loaded;
          isLoading = false;
        });
      } else {
        setState(() {
          addressList = [];
          isLoading = false;
        });
      }
    }
  }

  void _showAddressDialog({String? existingAddress, String? keyToUpdate}) {
    final controller = TextEditingController(text: existingAddress ?? '');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(keyToUpdate == null ? 'Add Address' : 'Edit Address'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter your address'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final addressText = controller.text.trim();
              if (addressText.isEmpty) return;

              final user = _auth.currentUser;
              if (user != null) {
                final ref = _database.child('Users/${user.uid}/addresses');

                if (keyToUpdate == null) {
                  // Add
                  await ref.push().set({'address': addressText});
                } else {
                  // Edit
                  await ref.child(keyToUpdate).update({'address': addressText});
                }
              }

              Navigator.pop(context);
              _loadAddresses(); // Refresh
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _deleteAddress(String key) async {
    final user = _auth.currentUser;
    if (user != null) {
      await _database.child('Users/${user.uid}/addresses/$key').remove();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Address deleted')),
      );
      _loadAddresses();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Addresses', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_location_alt),
            onPressed: () => _showAddressDialog(),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : addressList.isEmpty
          ? const Center(
        child: Text('No addresses added yet.',
            style: TextStyle(color: Colors.grey, fontSize: 16)),
      )
          : ListView.builder(
        itemCount: addressList.length,
        itemBuilder: (context, index) {
          final item = addressList[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            elevation: 2,
            child: ListTile(
              title: Text(item['address']),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () =>
                        _showAddressDialog(existingAddress: item['address'], keyToUpdate: item['key']),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.deepPurple),
                    onPressed: () => _deleteAddress(item['key']),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

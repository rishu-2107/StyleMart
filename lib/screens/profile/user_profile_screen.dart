import 'package:flutter/material.dart';
import 'package:style_mart_app/screens/profile/edit_profile_screen.dart';
import 'package:style_mart_app/screens/profile/manage_addresses_screen.dart';
import 'package:style_mart_app/screens/profile/order_history_screen.dart';
import 'package:style_mart_app/screens/profile/payment_methods_screen.dart';
import 'package:style_mart_app/screens/profile/seller_orders_screen.dart';
import 'package:style_mart_app/screens/auth/login_page.dart';
import 'package:style_mart_app/widgets/background_wrapper.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:firebase_database/firebase_database.dart';


class UserProfileScreen extends StatefulWidget {
  final ScrollController? scrollController;

  const UserProfileScreen({super.key, this.scrollController});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  String name = '';
  String email = '';
  String? profileImage;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    debugPrint("UserProfileScreen mounted");
    _loadUserProfile();
  }

  void _loadUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) {
      debugPrint("No user found. Redirecting to LoginPage.");
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
      );
      return;
    }

    try {
      final snapshot = await _database.child('Users/${user.uid}').get();
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        setState(() {
          name = data['name'] ?? '';
          email = data['email'] ?? '';
          profileImage = data['profileImage'];
          _isLoading = false;
        });
      } else {
        debugPrint("User data not found in database.");
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint("Error loading user data: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.deepPurple)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      extendBody: true,
      body: BackgroundWrapper(
        child: SingleChildScrollView(
          controller: widget.scrollController,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20.0),
                color: Colors.deepPurple.shade700.withOpacity(0.8),
                width: double.infinity,
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white,
                      backgroundImage: profileImage != null && profileImage!.isNotEmpty
                          ? NetworkImage(profileImage!)
                          : null,
                      child: profileImage == null || profileImage!.isEmpty
                          ? const Icon(Icons.person, size: 60, color: Colors.deepPurple)
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      name.isNotEmpty ? name : 'Loading...',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    Text(
                      email.isNotEmpty ? email : '',
                      style: const TextStyle(fontSize: 16, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              _buildTile(context, Icons.edit, "Edit Profile", const EditProfileScreen()),
              _buildTile(context, Icons.history, "Order History", const OrderHistoryScreen()),
              _buildTile(context, Icons.location_on, "Manage Addresses", const ManageAddressesScreen()),
              _buildTile(context, Icons.credit_card, "Payment Methods", const PaymentMethodsScreen()),
              _buildTile(context, Icons.remove_red_eye, "Watch Orders", const SellerOrdersScreen()),
              _simpleTile(Icons.help_outline, "Help & Support", () {
                if (kDebugMode) debugPrint('Help & Support tapped');
              }),
              _simpleTile(Icons.logout, "Logout", () async {
                await FirebaseAuth.instance.signOut();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                      (route) => false,
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTile(BuildContext context, IconData icon, String title, Widget screen) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: Colors.deepPurple),
          title: Text(title, style: const TextStyle(color: Colors.white)),
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
          },
        ),
        const Divider(color: Colors.white54),
      ],
    );
  }

  Widget _simpleTile(IconData icon, String title, VoidCallback onTap) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: Colors.deepPurple),
          title: Text(title, style: const TextStyle(color: Colors.white)),
          onTap: onTap,
        ),
        const Divider(color: Colors.white54),
      ],
    );
  }
}

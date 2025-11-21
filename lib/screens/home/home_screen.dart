import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:style_mart_app/screens/cart/shopping_cart_screen.dart';
import 'package:style_mart_app/screens/profile/user_profile_screen.dart';
import 'package:style_mart_app/screens/product/search_page.dart';
import 'package:style_mart_app/screens/product/product_detail_page.dart';
import 'package:style_mart_app/widgets/app_drawer.dart';
import 'package:style_mart_app/widgets/background_wrapper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:style_mart_app/screens/product/add_product_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  late ScrollController _scrollController;
  bool _isVisible = true;
  double _previousScrollOffset = 0.0;

  String userName = 'Loading...';
  String userEmail = 'Loading...';

  final List<Widget Function(ScrollController)> _widgetBuilders = [
        (controller) => _HomeContent(scrollController: controller),
        (controller) => ShoppingCartScreen(scrollController: controller),
        (controller) => UserProfileScreen(scrollController: controller),
        (controller) => AddProductScreen(scrollController: controller)
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);
    fetchUserData();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (!_scrollController.hasClients || !_scrollController.position.hasContentDimensions) return;

    final currentScrollOffset = _scrollController.position.pixels;
    final scrollDelta = currentScrollOffset - _previousScrollOffset;
    const scrollThreshold = 10.0;

    if (scrollDelta > scrollThreshold && _isVisible) {
      setState(() => _isVisible = false);
    } else if (scrollDelta < -scrollThreshold && !_isVisible) {
      setState(() => _isVisible = true);
    }

    _previousScrollOffset = currentScrollOffset;
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
      _isVisible = true;
    });
  }
  void fetchUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final userId = user.uid;
      final userRef = FirebaseDatabase.instance.ref().child('Users').child(userId);

      final snapshot = await userRef.once();

      if (snapshot.snapshot.exists) {
        final data = snapshot.snapshot.value as Map;
        setState(() {
          userName = data['name'] ?? 'User';
          userEmail = data['email'] ?? 'No email';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryAppColor = Theme.of(context).primaryColor;
    final currentTabContent = _widgetBuilders[_selectedIndex](_scrollController);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: AppBar(
        title: const Text('StyleMart', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SearchPage()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart, color: Colors.white),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ShoppingCartScreen()));
            },
          ),
        ],
      ),
      drawer: AppDrawer(username: userName, email: userEmail),

      body: BackgroundWrapper(
        child: SafeArea(
          top: true,
          bottom: true,
          child: currentTabContent,
        ),
      ),

      bottomNavigationBar: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: _isVisible ? kBottomNavigationBarHeight : 0,
        curve: Curves.easeInOut,
        child: Wrap(
          children: [
            BottomNavigationBar(
              items: const <BottomNavigationBarItem>[
                BottomNavigationBarItem(
                  icon: Icon(Icons.home),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.shopping_cart),
                  label: 'Cart',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person),
                  label: 'Profile',
                ),

                BottomNavigationBarItem(
                    icon: Icon(Icons.add_box),
                    label: 'Add'
                ),
              ],
              currentIndex: _selectedIndex,
              selectedItemColor: primaryAppColor,
              unselectedItemColor: Colors.grey,
              onTap: _onItemTapped,
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.deepPurple.withAlpha((255 * 0.7).round()),
              unselectedLabelStyle: const TextStyle(color: Colors.white70),
              selectedLabelStyle: TextStyle(color: primaryAppColor),
            ),
          ],
        ),
      ),
    );
  }
}


class _HomeContent extends StatefulWidget {
  final ScrollController scrollController;

  const _HomeContent({required this.scrollController});

  @override
  State<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<_HomeContent> {
  List<Map<String, dynamic>> products = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchProductsFromDatabase();
  }

  void fetchProductsFromDatabase() async {
    final dbRef = FirebaseDatabase.instance.ref().child('products');
    final snapshot = await dbRef.once();

    if (snapshot.snapshot.value != null) {
      final Map<dynamic, dynamic> data = snapshot.snapshot.value as Map;

      List<Map<String, dynamic>> loadedProducts = [];

      data.forEach((key, value) {
        loadedProducts.add({
          'id': value['id'] ?? key,
          'name': value['name'] ?? '',
          'price': value['price'] ?? '',
          'image': value['image'] ?? '',
        });
      });

      setState(() {
        products = loadedProducts;
        isLoading = false;
      });
    }
  }

  Future<void> addToCart(Map<String, dynamic> product) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final cartRef = FirebaseDatabase.instance
          .ref()
          .child('Users')
          .child(user.uid)
          .child('Cart')
          .child(product['id']);

      await cartRef.set({
        'name': product['name'],
        'image': product['image'],
        'price': product['price'].toString(),
        'quantity': 1,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${product['name']} added to cart!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to add items to cart')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      controller: widget.scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'New Arrivals',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.7,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return GestureDetector(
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
                child: Card(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                        child: Image.network(
                          product['image'],
                          height: 150,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.broken_image, size: 80),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: Text(
                          product['name'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          '₹${product['price']}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: IconButton(
                          icon: const Icon(Icons.add_shopping_cart, color: Colors.deepPurple),
                          onPressed: () => addToCart(product),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

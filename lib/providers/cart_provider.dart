import 'package:flutter/material.dart';
class CartItem {
  final String productId;
  final String name;
  final String imageUrl;
  final String price;
  int quantity;

  CartItem({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.price,
    this.quantity = 1,
  });

  double get priceDouble => double.tryParse(price.replaceAll('₹', '')) ?? 0.0;
}

class CartProvider with ChangeNotifier {
  final Map<String, CartItem> _items = {};
  Map<String, CartItem> get items {
    return {..._items};
  }

  int get itemCount {
    return _items.length;
  }

  double get totalAmount {
    double total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.priceDouble * cartItem.quantity;
    });
    return total;
  }

  void addItem(String productId, String name, String imageUrl, String price) {
    if (_items.containsKey(productId)) {
      _items.update(productId, (existingItem) {
        existingItem.quantity += 1;
        return existingItem;
      });
    } else {
      // If new item, add to cart
      _items.putIfAbsent(
        productId,
            () => CartItem(
          productId: productId,
          name: name,
          imageUrl: imageUrl,
          price: price,
        ),
      );
    }
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void removeSingleItem(String productId) {
    if (!_items.containsKey(productId)) {
      return;
    }
    if (_items[productId]!.quantity > 1) {
      _items.update(productId, (existingItem) {
        existingItem.quantity -= 1;
        return existingItem;
      });
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
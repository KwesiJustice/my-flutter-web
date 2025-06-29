import 'package:flutter/material.dart';
import 'package:pos/models/cart_model.dart';
// Import the CartModel class

class CartProvider with ChangeNotifier {
  final List<CartModel> _cartItems = [];

  List<CartModel> get cartItems => _cartItems;

  // Add product to cart
  void addProductToCart(CartModel product) {
    _cartItems.add(product);
    notifyListeners();
  }

  // Remove product from cart
  void removeProductFromCart(String productId) {
    _cartItems.removeWhere((item) => item.id == productId);
    notifyListeners();
  }

  // Clear the cart
  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  // Calculate total price of the cart
  double get totalPrice {
    double total = 0.0;
    for (var item in _cartItems) {
      total += item.price * item.quantity;
    }
    return total;
  }

  Null get cart => null;
}

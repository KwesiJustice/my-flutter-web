// 
import 'package:flutter/material.dart';
import 'package:pos/screens/item_screen.dart';

class CartModel with ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  int get totalItems => _items.length;

  double get totalAmount {
    return _items.fold(0, (sum, cartItem) => sum + cartItem.item.price * cartItem.quantity);
  }

  void addItem(Item item) {
    int index = _items.indexWhere((cartItem) => cartItem.item.id == item.id);
    if (index != -1) {
      // If item already exists in cart, increase the quantity
      _items[index].quantity++;
    } else {
      // Otherwise, add a new CartItem with quantity 1
      _items.add(CartItem(item: item, quantity: 1));
    }
    notifyListeners();
  }

  void removeItem(Item item) {
    _items.removeWhere((cartItem) => cartItem.item.id == item.id);
    notifyListeners();
  }

  void updateQuantity(Item item, int quantity) {
    int index = _items.indexWhere((cartItem) => cartItem.item.id == item.id);
    if (index != -1) {
      _items[index].quantity = quantity;
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}

class CartItem {
  final Item item;
  int quantity;

  CartItem({required this.item, required this.quantity});
  
}


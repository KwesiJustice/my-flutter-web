
import 'package:flutter/material.dart';

class CartController extends ChangeNotifier {
  List<Map<String, dynamic>> items = [];

  void addItem(Map<String, dynamic> item) {
    items.add(item);
    notifyListeners();
    // NOTE: Always show user feedback in the UI after calling this method.
  }

  void clearCart() {
    items.clear();
    notifyListeners();
    // NOTE: Always show user feedback in the UI after calling this method.
  }
}

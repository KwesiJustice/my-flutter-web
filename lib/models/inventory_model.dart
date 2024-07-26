import 'package:flutter/material.dart';

class InventoryItem {
  final int id;
  final String name;
  final double price;
  int quantity;

  InventoryItem({required this.id, required this.name, required this.price, required this.quantity});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InventoryItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          price == other.price &&
          quantity == other.quantity;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      price.hashCode ^
      quantity.hashCode;

  InventoryItem copyWith({int? quantity}) {
    return InventoryItem(
      id: id,
      name: name,
      price: price,
      quantity: quantity ?? this.quantity,
    );
  }

  void incrementQuantity(int amount) {
    quantity += amount;
  }

  void decrementQuantity(int amount) {
    if (quantity >= amount) {
      quantity -= amount;
    }
  }
}

class Inventory with ChangeNotifier {
  final List<InventoryItem> _items = [];

  List<InventoryItem> get items => _items;

  void addItem(InventoryItem item) {
    if (!_items.contains(item)) {
      _items.add(item);
      notifyListeners();
    }
  }

  void removeItem(InventoryItem item) {
    if (_items.contains(item)) {
      _items.remove(item);
      notifyListeners();
    }
  }

  void updateItem(InventoryItem item) {
    int index = _items.indexOf(item);
    if (index != -1) {
      _items[index] = item.copyWith();
      notifyListeners();
    }
  }
}
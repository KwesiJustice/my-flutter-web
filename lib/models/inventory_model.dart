import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class InventoryItem {

  /// Generates a new InventoryItem with a unique code if not provided.
  InventoryItem({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    this.description,
    String? uniqueCode,
  }) : uniqueCode = uniqueCode ?? const Uuid().v4();
  /// Unique string code for the item (for QR, Firestore, etc.)
  final String uniqueCode;
  final String id;
  String name;
  double price;
  int quantity;
  String? description;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InventoryItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          price == other.price &&
          quantity == other.quantity &&
          uniqueCode == other.uniqueCode;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      price.hashCode ^
      quantity.hashCode ^
      uniqueCode.hashCode;

  InventoryItem copyWith({
    int? quantity,
    String? uniqueCode,
    String? name,
    double? price,
    String? description,
  }) {
    return InventoryItem(
      id: id,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      description: description ?? this.description,
      uniqueCode: uniqueCode ?? this.uniqueCode,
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
    final int index = _items.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      _items[index] = item;
      notifyListeners();
    }
  }
}
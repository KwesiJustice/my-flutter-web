import 'package:flutter/material.dart';

class ReceiptModel with ChangeNotifier {

  ReceiptModel({
    String orderId = '',
    String date = '',
    String paymentMethod = '',
    double totalAmount = 0.0,
    List<ReceiptItem> items = const [],
  }) {
    _orderId = orderId;
    _date = date;
    _paymentMethod = paymentMethod;
    _totalAmount = totalAmount;
    _items = items;
  }
  String _orderId = '';
  String _date = '';
  String _paymentMethod = '';
  double _totalAmount = 0.0;
  List<ReceiptItem> _items = [];

  String get orderId => _orderId;
  String get date => _date;
  String get paymentMethod => _paymentMethod;
  double get totalAmount => _totalAmount;
  List<ReceiptItem> get items => _items;

  void setOrderId(String orderId) {
    _orderId = orderId;
    notifyListeners();
  }

  void setDate(String date) {
    _date = date;
    notifyListeners();
  }

  void setPaymentMethod(String paymentMethod) {
    _paymentMethod = paymentMethod;
    notifyListeners();
  }

  void setTotalAmount(double totalAmount) {
    _totalAmount = totalAmount;
    notifyListeners();
  }

  void setItems(List<ReceiptItem> items) {
    _items = items;
    calculateTotalAmount();
    notifyListeners();
  }

  void addItem(ReceiptItem item) {
    _items.add(item);
    calculateTotalAmount();
    notifyListeners();
  }

  void removeItem(ReceiptItem item) {
    _items.remove(item);
    calculateTotalAmount();
    notifyListeners();
  }

  void calculateTotalAmount() {
    _totalAmount =
        _items.fold(0.0, (sum, item) => sum + item.price * item.quantity);
  }

  @override
  String toString() {
    return 'ReceiptModel(_orderId: $_orderId, _date: $_date, _paymentMethod: $_paymentMethod, _totalAmount: $_totalAmount, _items: $_items)';
  }
}

class ReceiptItem {

  ReceiptItem(
      {required String itemName,
      required int quantity,
      required double price}) {
    itemName = itemName;
    quantity = quantity;
    price = price;
  }
  String itemName = '';
  int quantity = 0;
  double price = 0.0;

  @override
  String toString() {
    return 'ReceiptItem(_itemName: $itemName, _quantity: $quantity, _price: $price)';
  }
}

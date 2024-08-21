import 'package:flutter/foundation.dart';
import 'package:pos/database/db_helper.dart';
import 'package:pos/models/cart_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartProvider with ChangeNotifier {

  DBHelper db = DBHelper();
  int _counter = 0;
  double _totalPrice = 0;
  late Future<List<Cart>> _cart;

  CartProvider() {
    _initializeCartProvider();
  }

  Future<void> _initializeCartProvider() async {
    await _getPrefItems();
    _cart = db.getCartList();
  }

  int get counter => _counter;
  double get totalPrice => _totalPrice;
  Future<List<Cart>> get cart => _cart;

  Future<List<Cart>> getData() async {
    _cart = db.getCartList();
    return _cart;
  }

  Future<void> _setPrefItems() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setInt('cart_Item', _counter);
    prefs.setDouble('total_price', _totalPrice);
    notifyListeners();
  }

  Future<void> _getPrefItems() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _counter = prefs.getInt('cart_Item') ?? 0;
    _totalPrice = prefs.getDouble('total_price') ?? 0;
    notifyListeners();
  }

  void addTotalPrice(double productPrice) {
    _totalPrice += productPrice;
    _setPrefItems();
  }

  void removeTotalPrice(double productPrice) {
    _totalPrice -= productPrice;
    _setPrefItems();
  }

  void addCounter() {
    _counter++;
    _setPrefItems();
  }

  void removeCounter() {
    _counter--;
    _setPrefItems();
  }
}
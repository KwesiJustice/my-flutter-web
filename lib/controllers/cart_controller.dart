import 'package:get/get.dart';

class CartController extends GetxController {
  var items = [].obs;

  void addItem(Map<String, dynamic> item) {
    items.add(item);
  }

  void clearCart() {
    items.clear();
  }
}

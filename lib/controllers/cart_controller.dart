import 'package:get/get.dart';

class CartController extends GetxController {
  var items = [].obs;

  void addItem(Map<String, dynamic> item) {
    items.add(item);
    // NOTE: Always show user feedback in the UI after calling this method.
  }

  void clearCart() {
    items.clear();
    // NOTE: Always show user feedback in the UI after calling this method.
  }
}

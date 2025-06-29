import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pos/models/inventory_model.dart';

class InventoryController extends GetxController {
  var items = <InventoryItem>[].obs;
  var loading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchItems();
  }

  /// Fetches inventory items from Firestore and updates the local list.
  void fetchItems() async {
    loading(true);
    try {
      var result = await FirebaseFirestore.instance.collection('inventory').get();
      items(result.docs.map((doc) {
        final data = doc.data();
        return InventoryItem(
          id: data['id'],
          name: data['name'],
          price: (data['price'] as num).toDouble(),
          quantity: data['quantity'],
          uniqueCode: data['uniqueCode'],
        );
      }).toList());
    } finally {
      loading(false);
    }
  }

  /// Adds a new inventory item to Firestore, including its unique code.
  /// NOTE: Always show user feedback in the UI after calling this method.
  Future<void> addItem(InventoryItem item) async {
    await FirebaseFirestore.instance.collection('inventory').add({
      'id': item.id,
      'name': item.name,
      'price': item.price,
      'quantity': item.quantity,
      'uniqueCode': item.uniqueCode,
    });
    fetchItems();
  }

  /// Updates an existing inventory item in Firestore.
  /// NOTE: Always show user feedback in the UI after calling this method.
  Future<void> updateItem(String docId, InventoryItem item) async {
    await FirebaseFirestore.instance.collection('inventory').doc(docId).update({
      'id': item.id,
      'name': item.name,
      'price': item.price,
      'quantity': item.quantity,
      'uniqueCode': item.uniqueCode,
    });
    fetchItems();
  }

  /// Deletes an inventory item from Firestore.
  /// NOTE: Always show user feedback in the UI after calling this method.
  Future<void> deleteItem(String docId) async {
    await FirebaseFirestore.instance.collection('inventory').doc(docId).delete();
    fetchItems();
  }
}



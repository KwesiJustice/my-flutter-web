/*
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class InventoryController extends GetxController {
  var items = [].obs;
  var loading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchItems();
  }

  void fetchItems() async {
    loading(true);
    try {
      var result = await FirebaseFirestore.instance.collection('inventory').get();
      items(result.docs.map((doc) => doc.data()).toList());
    } finally {
      loading(false);
    }
  }

  Future<void> addItem(Map<String, dynamic> item) async {
    await FirebaseFirestore.instance.collection('inventory').add(item);
    fetchItems(); // Refresh the items list
  }

  Future<void> updateItem(String id, Map<String, dynamic> item) async {
    await FirebaseFirestore.instance.collection('inventory').doc(id).update(item);
    fetchItems(); // Refresh the items list
  }

  Future<void> deleteItem(String id) async {
    await FirebaseFirestore.instance.collection('inventory').doc(id).delete();
    fetchItems(); // Refresh the items list
  }
}
  */
  

  
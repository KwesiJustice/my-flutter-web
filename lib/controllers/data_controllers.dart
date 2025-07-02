
import 'package:flutter/material.dart';
import 'package:pos/services/data_services.dart';

class InventoryController extends ChangeNotifier {
  List<dynamic> list = [];
  final service = DataServices();
  bool loading = false;

  InventoryController() {
    loadData();
  }

  List get newlist => list.where((e) => e["status"] == true).toList();

  // Async method for loading data, with improved error handling and state updates
  Future<void> loadData() async {
    loading = true;
    notifyListeners();
    try {
      var info = await service.getUsers();
      list = info;
      notifyListeners();
    } catch (e) {
      // Optionally, you can handle more specific errors here (e.g., network issues)
      debugPrint("Error encountered while loading data: $e");
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
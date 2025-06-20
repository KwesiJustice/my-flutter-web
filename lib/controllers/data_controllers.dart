import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:pos/services/data_services.dart';

class InventoryController extends GetxController {
  var list = [].obs;
  final service = DataServices();
  final _loading = false.obs;

  bool get loading => _loading.value;

  @override
  void onInit() {
    super.onInit();
    _loadData();
  }

  List get newlist => list.where((e) => e["status"] == true).toList();

  // Async method for loading data, with improved error handling and state updates
  Future<void> _loadData() async {
    _loading.value = true;  // Set loading to true when starting the fetch process
    try {
      var info = await service.getUsers();
      list.assignAll(info); // Use assignAll to avoid adding duplicates
    } catch (e) {
      if (kDebugMode) {
        print("Error encountered while loading data: $e");
      }
      // Optionally, you can handle more specific errors here (e.g., network issues)
    } finally {
      _loading.value = false;  // Always set loading to false after the fetch is done
    }
  }
}
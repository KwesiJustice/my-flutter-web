// import 'dart:developer';

// import 'dart:math';

import 'package:get/get.dart';
import 'package:pos/services/data_services.dart';

class InventoryController extends GetxController{
  var list = [].obs;
final Service = new DataServices();
var _loading = false.obs;

get loading => _loading.value;


  @override
  void onInit(){
    _loadData();
    super.onInit();
  }
   get newlist=> list.where((e) => e["status"]).map((e) => e ).toList();
   

  _loadData() async {
    _loading.value = false;
   try{
     var info = Service.getUsers();
     list.addAll(await info);
   }catch(e){
    print("encountered error !");
    print(e);
   }finally{
    _loading.value = true;
   }
 
  }
}
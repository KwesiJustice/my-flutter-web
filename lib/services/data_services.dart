import 'dart:convert';
// import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;
class DataServices{

Future<List<dynamic >> getUsers() async {
var info =  rootBundle.loadString("assets/json/data.json");
List<dynamic> list = json.decode(await info);
 return Future.delayed(const Duration(seconds: 1),
  ()=> list.map((e) => e).toList()

);

}
}
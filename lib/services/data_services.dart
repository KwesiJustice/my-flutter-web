import 'dart:convert';
// import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;
class DataServices{

Future<List<dynamic >> getUsers() async {
final info =  rootBundle.loadString('assets/json/data.json');
final List<dynamic> list = json.decode(await info);
 return Future.delayed(const Duration(seconds: 1),
  ()=> list.map((e) => e).toList()

);

}
}
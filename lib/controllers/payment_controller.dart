import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum PaymentMethod { mobileMoney, payPal, cash }

class PaymentController extends GetxController {
  var selectedMethod = PaymentMethod.mobileMoney.obs;
  var amountReceivedController = TextEditingController();
}

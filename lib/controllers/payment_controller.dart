import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum PaymentMethod { MobileMoney, PayPal, Cash }

class PaymentController extends GetxController {
  var selectedMethod = PaymentMethod.MobileMoney.obs;
  var amountReceivedController = TextEditingController();
}


import 'package:flutter/material.dart';

enum PaymentMethod { mobileMoney, payPal, cash }

class PaymentController extends ChangeNotifier {
  PaymentMethod selectedMethod = PaymentMethod.mobileMoney;
  final amountReceivedController = TextEditingController();

  void setPaymentMethod(PaymentMethod method) {
    selectedMethod = method;
    notifyListeners();
  }
}

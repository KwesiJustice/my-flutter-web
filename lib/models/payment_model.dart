import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PaymentModel with ChangeNotifier {
  String _paymentMethod = '';
  String _cardNumber = '';
  String _expirationDate = '';
  String _cvv = '';
  double _amount = 0.0;

  String get paymentMethod => _paymentMethod;
  String get cardNumber => _cardNumber;
  String get expirationDate => _expirationDate;
  String get cvv => _cvv;
  double get amount => _amount;

  PaymentModel({
    required String paymentMethod,
    required String cardNumber,
    required String expirationDate,
    required String cvv,
    required double amount,
  }) {
    _paymentMethod = paymentMethod;
    _cardNumber = cardNumber;
    _expirationDate = expirationDate;
    _cvv = cvv;
    _amount = amount;
  }

  void setPaymentMethod(String paymentMethod) {
    _paymentMethod = paymentMethod;
    notifyListeners();
  }

  void setCardNumber(String cardNumber) {
    _cardNumber = cardNumber;
    notifyListeners();
  }

  void setExpirationDate(String expirationDate) {
    _expirationDate = expirationDate;
    notifyListeners();
  }

  void setCvv(String cvv) {
    _cvv = cvv;
    notifyListeners();
  }

  void setAmount(double amount) {
    _amount = amount;
    notifyListeners();
  }

  Future<void> processPayment() async {
    // Implement payment processing logic here
    // For example, you can use a payment gateway API to process the payment
    // ...
    notifyListeners();
  }
}

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  _PaymentScreenState createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _cardNumberController = TextEditingController();
  final _expirationDateController = TextEditingController();
  final _cvvController = TextEditingController();
  final _amountController = TextEditingController();
  late final PaymentModel _paymentModel;

  @override
  void initState() {
    super.initState();
    _paymentModel = PaymentModel(
      paymentMethod: 'Credit Card', // Replace with the selected payment method
      cardNumber: '',
      expirationDate: '',
      cvv: '',
      amount: 0.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PaymentModel>(
      create: (_) => _paymentModel,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Payment Screen'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              TextField(
                controller: _cardNumberController,
                decoration: const InputDecoration(
                  labelText: 'Card Number',
                ),
                onChanged: (value) {
                  _paymentModel.setCardNumber(value);
                },
              ),
              TextField(
                controller: _expirationDateController,
                decoration: const InputDecoration(
                  labelText: 'Expiration Date',
                ),
                onChanged: (value) {
                  _paymentModel.setExpirationDate(value);
                },
              ),
              TextField(
                controller: _cvvController,
                decoration: const InputDecoration(
                  labelText: 'CVV',
                ),
                onChanged: (value) {
                  _paymentModel.setCvv(value);
                },
              ),
              TextField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                ),
                onChanged: (value) {
                  _paymentModel.setAmount(double.parse(value));
                },
              ),
              ElevatedButton(
                onPressed: () async {
                  await _paymentModel.processPayment();
                },
                child: const Text('Pay'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
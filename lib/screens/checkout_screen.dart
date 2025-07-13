import 'package:cloud_firestore/cloud_firestore.dart'; // Import Firestore
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pos/provider/user_provider.dart';
import 'package:pos/screens/paypal_payment_screen.dart';
import 'package:pos/services/paypal_service_screen.dart';
import 'package:provider/provider.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  CheckoutScreenState createState() => CheckoutScreenState();
}

class CheckoutScreenState extends State<CheckoutScreen> {
  final PayPalService payPalService = PayPalService();
  final TextEditingController cashController = TextEditingController();
  double totalAmount = 100.0; // Example total amount
  double change = 0.0;
  bool _isProcessing = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    if (!userProvider.isAdmin && !userProvider.isCashier) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: const Center(child: Text('You do not have permission to access this page.')),
      );
    }

    final currencyFormat = NumberFormat.simpleCurrency();
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Total Amount: ${currencyFormat.format(totalAmount)}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: cashController,
                  decoration: const InputDecoration(
                    labelText: 'Cash Received',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    // Only allow numbers and decimal point
                    FilteringTextInputFormatter.allow(RegExp(r'^[0-9]*[.]?[0-9]*')),
                  ],
                ),
                const SizedBox(height: 20),
                if (_isProcessing) const CircularProgressIndicator(),
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
                  ),
                if (_successMessage != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      _successMessage!,
                      style: const TextStyle(
                        color: Colors.green,
                      ),
                    ),
                  ),
                ElevatedButton(
                  onPressed: _isProcessing
                      ? null
                      : () async {
                          final cashReceived = double.tryParse(cashController.text) ?? 0.0;
                          if (cashReceived <= 0.0) {
                            setState(() {
                              _errorMessage = 'Please enter a valid amount';
                              _successMessage = null;
                            });
                            return;
                          }
                          if (cashReceived < totalAmount) {
                            setState(() {
                              _errorMessage = 'Insufficient cash received';
                              _successMessage = null;
                            });
                            return;
                          }
                          setState(() {
                            _isProcessing = true;
                            _errorMessage = null;
                            _successMessage = null;
                          });
                          change = cashReceived - totalAmount;
                          await saveTransaction('Cash', 
                          totalAmount, change);
                          if (!mounted) return;
                          setState(() {
                            _isProcessing = false;
                            _successMessage = 'Change: ${currencyFormat.format(change)}';
                          });
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Transaction Complete'),
                              content: Text('Change: ${currencyFormat.format(change)}'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('OK'),
                                ),
                              ],
                            ),
                          );
                        },
                  child: const Text('Proceed with Cash'),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _isProcessing
                      ? null
                      : () async {
                          setState(() {
                            _isProcessing = true;
                            _errorMessage = null;
                            _successMessage = null;
                          });
                          try {
                            final String paypalUrl = await payPalService.createOrder(totalAmount);
                            if (!mounted) return;
                            setState(() => _isProcessing = false);
                            if (!mounted) return;
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PaypalPaymentScreen(paymentUrl: paypalUrl),
                              ),
                            );
                          } catch (e) {
                            if (!mounted) return;
                            setState(() {
                              _isProcessing = false;
                              _errorMessage = 'Error: $e';
                            });
                          }
                        },
                  child: const Text('Proceed with PayPal'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void showMessage(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  Future<void> saveTransaction(String paymentMethod, 
  double amount, double change) async {
    await FirebaseFirestore.instance.collection('transactions').add({
      'paymentMethod': paymentMethod,
      'amount': amount,
      'change': change,
      'date': DateTime.now(),
    });
  }
}
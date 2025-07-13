import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaypalPaymentScreen extends StatefulWidget {

  const PaypalPaymentScreen({super.key, required this.paymentUrl});
  final String paymentUrl;

  @override
  PaypalPaymentScreenState createState() => PaypalPaymentScreenState();
}

class PaypalPaymentScreenState extends State<PaypalPaymentScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.paymentUrl))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (_) {
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (error) {
            setState(() {
              _isLoading = false;
              _errorMessage = 'Failed to load payment page. Please try again.';
            });
          },
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PayPal Payment')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isEmpty
              ? WebViewWidget(controller: _controller)
              : Center(child: Text(_errorMessage, style: const TextStyle(color: Colors.red))),
    );
  }
}

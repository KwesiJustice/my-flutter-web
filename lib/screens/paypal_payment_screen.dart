import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaypalPaymentScreen extends StatefulWidget {
  final String paymentUrl;

  const PaypalPaymentScreen({super.key, required this.paymentUrl});

  @override
  _PaypalPaymentScreenState createState() => _PaypalPaymentScreenState();
}

class _PaypalPaymentScreenState extends State<PaypalPaymentScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("PayPal Payment")),
      body: WebViewWidget(controller: _controller),
    );
  }
}

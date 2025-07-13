import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class PayPalService {
  final String clientId = dotenv.env[
          'AWId-WSa6NcY77R4jQ0YmLIlH0me2gYecT9ZcdWBkozcp381sunQNSigbwY5flrEFxUsMexK7GCQ_JfT'] ??
      'Client ID not found';
  final String secretKey = dotenv.env[
          'EMGppwD88XzJhq3Oa7E10kEAqntK3Mj4je_iP0u2WyUO5KkQhTRAM2FFb467jgCx-M3rIjJ1wKIPOpKR'] ??
      'Secret Key not found';

  Future<String> createOrder(double amount) async {
    final response = await http.post(
      Uri.parse('https://api.sandbox.paypal.com/v2/checkout/orders'),
      headers: {
        'Authorization':
            'Basic ${base64.encode(utf8.encode('$clientId:$secretKey'))}',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'intent': 'CAPTURE',
        'purchase_units': [
          {
            'amount': {
              'currency_code': 'USD',
              'value': amount.toString(),
            },
          },
        ],
        'application_context': {
          'return_url': 'https://www.yourapp.com/success',
          'cancel_url': 'https://www.yourapp.com/cancel',
        }
      }),
    );

    if (response.statusCode == 201) {
      final responseData = json.decode(response.body);
      // Extract the approval URL
      final String approvalUrl = responseData['links']
          .firstWhere((link) => link['rel'] == 'approve')['href'];
      return approvalUrl;
    } else {
      // NOTE: Always show user feedback in the UI after calling this method.
      throw Exception('Failed to create PayPal order: ${response.body}');
    }
  }
}

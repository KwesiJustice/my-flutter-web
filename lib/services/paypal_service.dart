import 'dart:convert';
import 'package:http/http.dart' as http;

class PayPalService {
  final String clientId = "AWRa0Z37vr8WMCRa-s0bZJGaopw0lfFZ_lRPn_Jj81zyFvxmcFX78TaK_5CTXC23GFp8nEWpl05kaAPb";
  final String secret = "EDqcbTU8cbnyw45U8x-IQE3hHP9LbcTpq7T_uuColyZt-wTc4K5QRpdD0d4uhWhwURL0iKxMxSBAivXf";
  final String baseUrl = "https://api-m.sandbox.paypal.com"; // Use "api-m.paypal.com" for production

  Future<String?> getAccessToken() async {
    final response = await http.post(
      Uri.parse("$baseUrl/v1/oauth2/token"),
      headers: {
        "Authorization":
            "Basic ${base64Encode(utf8.encode("$clientId:$secret"))}",
        "Content-Type": "application/x-www-form-urlencoded"
      },
      body: "grant_type=client_credentials",
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body)["access_token"];
    } else {
      return null;
    }
  }

  Future<Map<String, dynamic>?> createPayment(double amount) async {
    String? accessToken = await getAccessToken();
    if (accessToken == null) return null;

    final response = await http.post(
      Uri.parse("$baseUrl/v1/payments/payment"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      },
      body: jsonEncode({
        "intent": "sale",
        "payer": {"payment_method": "paypal"},
        "transactions": [
          {
            "amount": {
              "total": amount.toStringAsFixed(2),
              "currency": "USD"
            },
            "description": "POS Payment"
          }
        ],
        "redirect_urls": {
          "return_url": "https://example.com/success",
          "cancel_url": "https://example.com/cancel"
        }
      }),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      return null;
    }
  }
}
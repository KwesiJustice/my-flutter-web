// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_paypal_checkout/flutter_paypal_checkout.dart';

// class PaymentModel with ChangeNotifier {
//   String _paymentMethod = 'PayPal';
//   double _amount = 0.0;

//   String get paymentMethod => _paymentMethod;
//   double get amount => _amount;

//   void setPaymentMethod(String paymentMethod) {
//     _paymentMethod = paymentMethod;
//     notifyListeners();
//   }

//   void setAmount(double amount) {
//     _amount = amount;
//     notifyListeners();
//   }

//   Future<void> processPayPalPayment(BuildContext context) async {
//     final returnURL = "https://example.com/return";
//     final cancelURL = "https://example.com/cancel";

//     final result = await Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => PaypalCheckout(
//           sandboxMode: true, // Change to false for production
//           clientId:
//               "AWRa0Z37vr8WMCRa-s0bZJGaopw0lfFZ_lRPn_Jj81zyFvxmcFX78TaK_5CTXC23GFp8nEWpl05kaAPb",
//           secretKey:
//               "EDqcbTU8cbnyw45U8x-IQE3hHP9LbcTpq7T_uuColyZt-wTc4K5QRpdD0d4uhWhwURL0iKxMxSBAivXf",
//           returnURL: returnURL,
//           cancelURL: cancelURL,
//           transactions: [
//             {
//               "amount": {
//                 "total": _amount.toString(),
//                 "currency": "USD",
//               },
//               "description": "Payment for Order",
//             }
//           ],
//           onSuccess: (Map params) {
//             if (kDebugMode) {
//               print("Payment Success: $params");
//             }
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text("Payment Successful!")),
//             );
//             Navigator.pop(context);
//           },
//           onCancel: () {
//             if (kDebugMode) {
//               print("Payment Canceled");
//             }
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text("Payment Canceled")),
//             );
//           },
//           onError: (error) {
//             if (kDebugMode) {
//               print("Payment Error: $error");
//             }
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(content: Text("Payment Error: $error")),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }

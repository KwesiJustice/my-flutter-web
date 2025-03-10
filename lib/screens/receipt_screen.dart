import 'package:flutter/material.dart';
import 'package:pos/models/receipt_model.dart';
import 'package:provider/provider.dart';

class ReceiptScreen extends StatelessWidget {
  // Receiving the receipt model directly via constructor
  const ReceiptScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Receipt'),
        ),
        body: Consumer<ReceiptModel>(
          builder: (context, receipt, child) {
            return ListView(
              children: [
                ListTile(
                  title: Text('Order ID: ${receipt.orderId}'),
                ),
                ListTile(
                  title: Text('Date: ${receipt.date}'),
                ),
                ListTile(
                  title: Text('Payment Method: ${receipt.paymentMethod}'),
                ),
                ListTile(
                  title: Text(
                      'Total Amount: \$${receipt.totalAmount.toStringAsFixed(2)}'),
                ),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: receipt.items.length,
                  itemBuilder: (context, index) {
                    ReceiptItem item = receipt.items[index];
                    return ListTile(
                      title: Text(item.itemName),
                      subtitle: Text('Quantity: ${item.quantity}'),
                      trailing: Text(
                          '\$${(item.price * item.quantity).toStringAsFixed(2)}'),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

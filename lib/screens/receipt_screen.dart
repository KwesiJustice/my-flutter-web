import 'package:flutter/material.dart';
import 'package:pos/models/receipt_model.dart';
import 'package:provider/provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen({super.key});

  @override
  ReceiptScreenState createState() => ReceiptScreenState();
}

class ReceiptScreenState extends State<ReceiptScreen> {
  bool _isProcessing = false;
  String? _message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt'),
      ),
      body: Consumer<ReceiptModel>(
        builder: (context, receipt, child) {
          if (receipt.items.isEmpty) {
            return const Center(child: Text('No items in the receipt.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Order ID: ${receipt.orderId}', style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 8),
                Text('Date: ${receipt.date}', style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 8),
                Text('Payment Method: ${receipt.paymentMethod}', style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 8),
                Text('Total Amount: \$${receipt.totalAmount.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const Divider(height: 32),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: receipt.items.length,
                  itemBuilder: (context, index) {
                    ReceiptItem item = receipt.items[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(item.itemName),
                      subtitle: Text('Quantity: ${item.quantity}'),
                      trailing: Text(
                          '\$${(item.price * item.quantity).toStringAsFixed(2)}'),
                    );
                  },
                ),
                const SizedBox(height: 32),
                if (_isProcessing)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  if (_message != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Text(
                        _message!,
                        style: TextStyle(
                          color: _message!.contains("Error") ? Colors.red : Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  Center(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.print),
                      label: const Text('Print Receipt'),
                      onPressed: _isProcessing ? null : () async {
                        setState(() {
                          _isProcessing = true;
                          _message = null;
                        });

                        try {
                          final pdf = pw.Document();
                          pdf.addPage(
                            pw.Page(
                              build: (pw.Context context) {
                                return pw.Column(
                                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                                  children: [
                                    pw.Text('Receipt', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                                    pw.SizedBox(height: 16),
                                    pw.Text('Order ID: ${receipt.orderId}'),
                                    pw.Text('Date: ${receipt.date}'),
                                    pw.Text('Payment Method: ${receipt.paymentMethod}'),
                                    pw.SizedBox(height: 16),
                                    pw.Text('Items:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                                    ...receipt.items.map((item) => pw.Text(
                                      '${item.itemName} x${item.quantity} - \$${(item.price * item.quantity).toStringAsFixed(2)}',
                                    )),
                                    pw.SizedBox(height: 16),
                                    pw.Text('Total: \$${receipt.totalAmount.toStringAsFixed(2)}',
                                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                                  ],
                                );
                              },
                            ),
                          );

                          final pdfBytes = await pdf.save();

                          await Printing.layoutPdf(
                            onLayout: (PdfPageFormat format) async => pdfBytes,
                          );

                          // Share the PDF
                          await Printing.sharePdf(
                            bytes: pdfBytes,
                            filename: 'receipt_${receipt.orderId}.pdf',
                          );

                          setState(() {
                            _isProcessing = false;
                            _message = 'Receipt printed successfully!';
                          });
                        } catch (e) {
                          setState(() {
                            _isProcessing = false;
                            _message = 'Error: Unable to print receipt.';
                          });
                        }
                      },
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
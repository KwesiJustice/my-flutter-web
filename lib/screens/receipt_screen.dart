import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pos/models/receipt_model.dart';
import 'package:pos/provider/user_provider.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen({super.key});

  @override
  ReceiptScreenState createState() => ReceiptScreenState();
}

class ReceiptScreenState extends State<ReceiptScreen> {
  bool _isProcessing = false;
  String? _message;
  bool _showPreview = false;
  Uint8List? _pdfBytes;

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    if (!userProvider.isAdmin && !userProvider.isCashier && !userProvider.isCustomer) {
      return Scaffold(
        appBar: AppBar(title: const Text('Receipt')),
        body: const Center(child: Text('You do not have permission to access this page.')),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt'),
        actions: [
          IconButton(
            icon: const Icon(Icons.email),
            tooltip: 'Email Receipt',
            onPressed: () {
              // TODO: Implement email sending logic
              setState(() {
                _message = 'Email feature coming soon!';
              });
            },
          ),
        ],
      ),
      body: Consumer<ReceiptModel>(
        builder: (context, receipt, child) {
          if (receipt.items.isEmpty) {
            return const Center(child: Text('No items in the receipt.'));
          }

          final currencyFormat = NumberFormat.simpleCurrency();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Business Info
                Center(
                  child: Column(
                    children: [
                      // Placeholder for logo
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: isDark ? Colors.white10 : Colors.grey[200],
                        child: const Icon(Icons.store, size: 40),
                      ),
                      const SizedBox(height: 8),
                      Text('My Business Name', style: Theme.of(context).textTheme.titleLarge),
                      Text('123 Main St, City, Country', style: Theme.of(context).textTheme.bodySmall),
                      Text('Phone: (123) 456-7890', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                const Divider(height: 32),
                Text('Order ID: ${receipt.orderId}', style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 8),
                Text('Date: ${receipt.date}', style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 8),
                Text('Payment Method: ${receipt.paymentMethod}', style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 8),
                Text('Total Amount: ${currencyFormat.format(receipt.totalAmount)}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const Divider(height: 32),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: receipt.items.length,
                  itemBuilder: (context, index) {
                    final ReceiptItem item = receipt.items[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(item.itemName),
                      subtitle: Text('Quantity: ${item.quantity}'),
                      trailing: Text(currencyFormat.format(item.price * item.quantity)),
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
                          color: _message!.contains('Error') ? Colors.red : Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.remove_red_eye),
                        label: const Text('Preview PDF'),
                        onPressed: () async {
                          setState(() {
                            _isProcessing = true;
                            _message = null;
                          });
                          try {
                            final pdf = await _generatePdf(receipt, currencyFormat);
                            setState(() {
                              _pdfBytes = pdf;
                              _showPreview = true;
                              _isProcessing = false;
                            });
                          } catch (e) {
                            setState(() {
                              _isProcessing = false;
                              _message = 'Error: Unable to generate preview.';
                            });
                          }
                        },
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.download),
                        label: const Text('Save PDF'),
                        onPressed: () async {
                          setState(() {
                            _isProcessing = true;
                            _message = null;
                          });
                          try {
                            final pdf = await _generatePdf(receipt, currencyFormat);
                            await Printing.sharePdf(
                              bytes: pdf,
                              filename: 'receipt_${receipt.orderId}.pdf',
                            );
                            setState(() {
                              _isProcessing = false;
                              _message = 'Receipt saved/shared successfully!';
                            });
                          } catch (e) {
                            setState(() {
                              _isProcessing = false;
                              _message = 'Error: Unable to save receipt.';
                            });
                          }
                        },
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.print),
                        label: const Text('Print'),
                        onPressed: _isProcessing ? null : () async {
                          setState(() {
                            _isProcessing = true;
                            _message = null;
                          });
                          try {
                            final pdf = await _generatePdf(receipt, currencyFormat);
                            await Printing.layoutPdf(
                              onLayout: (PdfPageFormat format) async => pdf,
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
                    ],
                  ),
                ],
                if (_showPreview && _pdfBytes != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 24.0),
                    child: SizedBox(
                      height: 400,
                      child: Card(
                        elevation: 4,
                        child: PdfPreview(
                          build: (format) async => _pdfBytes!,
                          canChangePageFormat: false,
                          canChangeOrientation: false,
                          canDebug: false,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<Uint8List> _generatePdf(ReceiptModel receipt, NumberFormat currencyFormat) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                children: [
                  pw.Container(
                    width: 64,
                    height: 64,
                    decoration: const pw.BoxDecoration(
                      color: PdfColors.grey300,
                      shape: pw.BoxShape.circle,
                    ),
                    child: pw.Center(child: pw.Icon(const pw.IconData(0xe3af), size: 40)),
                  ),
                ],
              ),
              pw.SizedBox(height: 8),
              pw.Center(child: pw.Text('My Business Name', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold))),
              pw.Center(child: pw.Text('123 Main St, City, Country', style: const pw.TextStyle(fontSize: 10))),
              pw.Center(child: pw.Text('Phone: (123) 456-7890', style: const pw.TextStyle(fontSize: 10))),
              pw.Divider(),
              pw.Text('Order ID: ${receipt.orderId}'),
              pw.Text('Date: ${receipt.date}'),
              pw.Text('Payment Method: ${receipt.paymentMethod}'),
              pw.SizedBox(height: 8),
              pw.Text('Items:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              ...receipt.items.map((item) => pw.Text(
                '${item.itemName} x${item.quantity} - ${currencyFormat.format(item.price * item.quantity)}',
              )),
              pw.SizedBox(height: 8),
              pw.Text('Total: ${currencyFormat.format(receipt.totalAmount)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ],
          );
        },
      ),
    );
    return pdf.save();
  }
}
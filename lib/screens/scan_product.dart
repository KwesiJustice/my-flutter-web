import 'package:flutter/material.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  QRScannerScreenState createState() => QRScannerScreenState();
}

class QRScannerScreenState extends State<QRScannerScreen> {
  final GlobalKey qrKey1 = GlobalKey(debugLabel: 'QR');
  Barcode? result;
  QRViewController? controller;

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    controller.scannedDataStream.listen((scanData) {
      setState(() {
        result = scanData;
      });
      // Add product to cart using result?.code
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Scaffold(
            appBar: AppBar(title: Text("Scan Product QR Code")),
            body: Column(
              children: [
                Expanded(
                  flex: 5,
                  child: QRView(
                    key: qrKey1,
                    onQRViewCreated: _onQRViewCreated,
                  ),
                ),
                if (result != null) Text('Scanned Product ID: ${result!.code}'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

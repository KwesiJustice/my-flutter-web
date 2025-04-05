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
    controller.scannedDataStream.listen((scanData) async {
      if (result == null) {
        setState(() {
          result = scanData;
        });

        // Pause the camera after a successful scan
        await controller.pauseCamera();

        // Add a small delay before navigating back
        await Future.delayed(const Duration(milliseconds: 500));

        // Navigate or process the scanned result
        if (mounted && result?.code != null) {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop(result!.code); // Return the scanned code to the previous screen
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
    );
  }
}

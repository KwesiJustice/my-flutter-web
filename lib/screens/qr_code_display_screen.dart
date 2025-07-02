import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:ui' as ui;

class QRCodeDisplayScreen extends StatefulWidget {
  final List<String> scannedQRCodes;

  const QRCodeDisplayScreen({super.key, required this.scannedQRCodes});

  @override
  State<QRCodeDisplayScreen> createState() => _QRCodeDisplayScreenState();
}

class _QRCodeDisplayScreenState extends State<QRCodeDisplayScreen> {
  bool _isGrid = false;
  String _search = '';
  List<String> get _filteredCodes => widget.scannedQRCodes
      .where((code) => code.toLowerCase().contains(_search.toLowerCase()))
      .toList();

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied to clipboard')),
    );
  }

  Future<void> _shareCode(String code) async {
    await Share.share(code, subject: 'QR Code Data');
  }

  Future<void> _saveQrImage(String code) async {
    try {
      final qrValidationResult = QrValidator.validate(
        data: code,
        version: QrVersions.auto,
        errorCorrectionLevel: QrErrorCorrectLevel.L,
      );
      if (qrValidationResult.status == QrValidationStatus.valid) {
        final painter = QrPainter.withQr(
          qr: qrValidationResult.qrCode!,
          eyeStyle: const QrEyeStyle(
            eyeShape: QrEyeShape.square,
            color: Color(0xFF000000),
          ),
          dataModuleStyle: const QrDataModuleStyle(
            dataModuleShape: QrDataModuleShape.square,
            color: Color(0xFF000000),
          ),
          gapless: true,
        );
        final picData = await painter.toImageData(600, format: ui.ImageByteFormat.png);
        if (!mounted) return;
        if (picData != null) {
          await Share.shareXFiles([
            XFile.fromData(picData.buffer.asUint8List(), name: 'qr_code.png', mimeType: 'image/png'),
          ], text: code);
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save/share QR image: $e')),
      );
    }
  }

  void _showPreviewDialog(String code) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              QrImageView(
                data: code,
                version: QrVersions.auto,
                size: 300.0,
              ),
              const SizedBox(height: 16),
              SelectableText(code, style: const TextStyle(fontSize: 14)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.copy),
                    tooltip: 'Copy',
                    onPressed: () => _copyCode(code),
                  ),
                  IconButton(
                    icon: const Icon(Icons.share),
                    tooltip: 'Share',
                    onPressed: () => _shareCode(code),
                  ),
                  IconButton(
                    icon: const Icon(Icons.save),
                    tooltip: 'Save QR Image',
                    onPressed: () => _saveQrImage(code),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _removeCode(int index) {
    setState(() {
      widget.scannedQRCodes.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final codes = _filteredCodes;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Scanned QR Codes"),
        actions: [
          IconButton(
            icon: Icon(_isGrid ? Icons.view_list : Icons.grid_view),
            tooltip: _isGrid ? 'List View' : 'Grid View',
            onPressed: () => setState(() => _isGrid = !_isGrid),
          ),
        ],
      ),
      body: codes.isEmpty
          ? Center(
              child: Text(
                'No QR Codes Scanned',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Search QR Codes',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) => setState(() => _search = v),
                  ),
                ),
                Expanded(
                  child: _isGrid
                      ? GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.8,
                          ),
                          itemCount: codes.length,
                          itemBuilder: (context, index) {
                            final code = codes[index];
                            return Card(
                              margin: const EdgeInsets.all(8),
                              child: InkWell(
                                onTap: () => _showPreviewDialog(code),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text("QR Code ${index + 1}"),
                                      const SizedBox(height: 10),
                                      QrImageView(
                                        data: code,
                                        version: QrVersions.auto,
                                        size: 120.0,
                                      ),
                                      const SizedBox(height: 10),
                                      SelectableText(code, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.copy),
                                            tooltip: 'Copy',
                                            onPressed: () => _copyCode(code),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.share),
                                            tooltip: 'Share',
                                            onPressed: () => _shareCode(code),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.save),
                                            tooltip: 'Save QR Image',
                                            onPressed: () => _saveQrImage(code),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete),
                                            tooltip: 'Remove',
                                            onPressed: () => _removeCode(index),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        )
                      : ListView.builder(
                          itemCount: codes.length,
                          itemBuilder: (context, index) {
                            final code = codes[index];
                            return Card(
                              margin: const EdgeInsets.all(8),
                              child: InkWell(
                                onTap: () => _showPreviewDialog(code),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    children: [
                                      Text("QR Code ${index + 1}"),
                                      const SizedBox(height: 10),
                                      QrImageView(
                                        data: code,
                                        version: QrVersions.auto,
                                        size: 200.0,
                                      ),
                                      const SizedBox(height: 10),
                                      SelectableText(code, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.copy),
                                            tooltip: 'Copy',
                                            onPressed: () => _copyCode(code),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.share),
                                            tooltip: 'Share',
                                            onPressed: () => _shareCode(code),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.save),
                                            tooltip: 'Save QR Image',
                                            onPressed: () => _saveQrImage(code),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete),
                                            tooltip: 'Remove',
                                            onPressed: () => _removeCode(index),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

class QRCodeDisplayScreen extends StatefulWidget {

  const QRCodeDisplayScreen({super.key, required this.scannedQRCodes});
  final List<String> scannedQRCodes;

  @override
  State<QRCodeDisplayScreen> createState() => _QRCodeDisplayScreenState();
}

class _QRCodeDisplayScreenState extends State<QRCodeDisplayScreen> {
  bool _isGrid = false;
  String _search = '';
  Timer? _debounce;
  late List<String> _codes;
  List<String> get _filteredCodes => _codes
      .where((code) => code.toLowerCase().contains(_search.toLowerCase()))
      .toList();

  @override
  void initState() {
    super.initState();
    _codes = List<String>.from(widget.scannedQRCodes);
  }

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
      );
      if (qrValidationResult.status == QrValidationStatus.valid) {
        final painter = QrPainter.withQr(
          qr: qrValidationResult.qrCode!,
          gapless: true,
        );
        final picData = await painter.toImageData(600);
        if (!mounted) return;
        if (picData != null) {
          // Share as file (since saving to gallery is not implemented here)
          await Share.shareXFiles([
            XFile.fromData(picData.buffer.asUint8List(), name: 'qr_code.png', mimeType: 'image/png')
          ], text: code);
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to share QR image: $e')),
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
              Semantics(
                label: 'Large QR code image',
                child: QrImageView(
                  data: code,
                  size: 300.0,
                ),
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
                    tooltip: 'Share QR Image',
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

  void _removeCode(int index) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove QR Code'),
        content: const Text('Are you sure you want to remove this QR code?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      setState(() {
        _codes.removeAt(index);
      });
      if (_filteredCodes.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All QR codes removed.')),
        );
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final codes = _filteredCodes;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanned QR Codes'),
        actions: [
          IconButton(
            icon: Icon(_isGrid ? Icons.view_list : Icons.grid_view),
            tooltip: _isGrid ? 'List View' : 'Grid View',
            onPressed: () => setState(() => _isGrid = !_isGrid),
          ),
        ],
      ),
      body: codes.isEmpty
          ? const Center(
              child: Text(
                'No QR Codes Scanned',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                    onChanged: (v) {
                      if (_debounce?.isActive ?? false) _debounce!.cancel();
                      _debounce = Timer(const Duration(milliseconds: 300), () {
                        setState(() => _search = v);
                      });
                    },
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
                                      Text('QR Code ${index + 1}'),
                                      const SizedBox(height: 10),
                                      Semantics(
                                        label: 'QR code image',
                                        child: QrImageView(
                                          data: code,
                                          size: 120.0,
                                        ),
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
                                            tooltip: 'Share QR Image',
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
                                      Text('QR Code ${index + 1}'),
                                      const SizedBox(height: 10),
                                      Semantics(
                                        label: 'QR code image',
                                        child: QrImageView(
                                          data: code,
                                          size: 200.0,
                                        ),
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
                                            tooltip: 'Share QR Image',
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
import 'package:flutter/material.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:flutter/services.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  bool isScanning = false;
  bool isFlashOn = false;
  bool isFrontCamera = false;
  bool isLoading = true;
  String? errorMessage;
  final List<String> scanHistory = [];

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    setState(() => isLoading = false);
    controller.scannedDataStream.listen((scanData) async {
      if (!isScanning && scanData.code != null) {
        setState(() {
          isScanning = true;
          scanHistory.insert(0, scanData.code!);
        });
        HapticFeedback.mediumImpact();
        await controller.pauseCamera();
        await Future.delayed(const Duration(milliseconds: 400));
        if (mounted && Navigator.of(context).canPop()) {
          Navigator.of(context).pop(scanData.code);
        }
      }
    });
  }

  Future<void> _toggleFlash() async {
    if (controller != null) {
      await controller!.toggleFlash();
      final flashStatus = await controller!.getFlashStatus();
      setState(() => isFlashOn = flashStatus ?? false);
    }
  }

  Future<void> _flipCamera() async {
    if (controller != null) {
      await controller!.flipCamera();
      final cameraInfo = await controller!.getCameraInfo();
      setState(() => isFrontCamera = cameraInfo == CameraFacing.front);
    }
  }

  Future<void> _pauseCamera() async {
    await controller?.pauseCamera();
  }

  Future<void> _resumeCamera() async {
    await controller?.resumeCamera();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan Product QR Code")),
      body: Column(
        children: [
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                Semantics(
                  label: 'QR code scanner view',
                  child: QRView(
                    key: qrKey,
                    onQRViewCreated: _onQRViewCreated,
                    overlay: QrScannerOverlayShape(
                      borderColor: Theme.of(context).colorScheme.primary,
                      borderRadius: 10,
                      borderLength: 30,
                      borderWidth: 10,
                      cutOutSize: MediaQuery.of(context).size.width * 0.8,
                    ),
                    onPermissionSet: (ctrl, p) {
                      if (!p) {
                        setState(() {
                          errorMessage = 'Camera permission denied.';
                          isLoading = false;
                        });
                      }
                    },
                  ),
                ),
                if (isLoading)
                  const Center(child: CircularProgressIndicator()),
                if (errorMessage != null)
                  Center(
                    child: Container(
                      color: Colors.black87,
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        errorMessage!,
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: Column(
                    children: [
                      Semantics(
                        label: isFlashOn ? 'Turn off flashlight' : 'Turn on flashlight',
                        button: true,
                        child: IconButton(
                          icon: Icon(isFlashOn ? Icons.flash_on : Icons.flash_off, color: Colors.white),
                          tooltip: isFlashOn ? 'Turn off flashlight' : 'Turn on flashlight',
                          onPressed: _toggleFlash,
                        ),
                      ),
                      Semantics(
                        label: 'Switch camera',
                        button: true,
                        child: IconButton(
                          icon: Icon(Icons.cameraswitch, color: Colors.white),
                          tooltip: 'Switch camera',
                          onPressed: _flipCamera,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 16,
                  left: 16,
                  child: Row(
                    children: [
                      Semantics(
                        label: 'Pause camera',
                        button: true,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.pause),
                          label: const Text('Pause'),
                          onPressed: _pauseCamera,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Semantics(
                        label: 'Resume camera',
                        button: true,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Resume'),
                          onPressed: _resumeCamera,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(
                  child: isScanning
                      ? const Text("QR Code scanned. Redirecting...", semanticsLabel: 'QR Code scanned. Redirecting...')
                      : const Text("Scan a product QR code", semanticsLabel: 'Scan a product QR code'),
                ),
                if (scanHistory.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Semantics(
                      label: 'Scan history',
                      child: SizedBox(
                        height: 60,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: scanHistory.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final code = scanHistory[index];
                            return Semantics(
                              label: 'Scanned code: $code',
                              child: Chip(
                                label: Text(code, style: const TextStyle(fontSize: 12)),
                                deleteIcon: const Icon(Icons.close, size: 16),
                                onDeleted: () => setState(() => scanHistory.removeAt(index)),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

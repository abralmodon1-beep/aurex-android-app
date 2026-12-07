import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/app_colors.dart';

class CameraQrScannerScreen extends StatefulWidget {
  const CameraQrScannerScreen({super.key});

  @override
  State<CameraQrScannerScreen> createState() => _CameraQrScannerScreenState();
}

class _CameraQrScannerScreenState extends State<CameraQrScannerScreen> {
  bool _handled = false;

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue?.trim();
      if (raw != null && raw.isNotEmpty) {
        _handled = true;
        final cleaned = raw.contains(':') ? raw.split(':').last.split('?').first : raw;
        final net = cleaned.startsWith('T') ? 'TRC20' : (cleaned.startsWith('0x') ? 'BEP20' : '');
        Navigator.pop(context, {'address': cleaned, 'network': net});
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.cardDark,
        title: const Text('Scan USDT Wallet QR'),
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          MobileScanner(onDetect: _onDetect),
          Container(
            width: 230,
            height: 230,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.emeraldMint, width: 2.5),
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../core/app_colors.dart';

class QrWalletScannerScreen extends StatefulWidget {
  const QrWalletScannerScreen({super.key});

  @override
  State<QrWalletScannerScreen> createState() => _QrWalletScannerScreenState();
}

class _QrWalletScannerScreenState extends State<QrWalletScannerScreen> {
  bool _handled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.cardDark,
        title: const Text('Scan Receiving Wallet QR'),
      ),
      body: MobileScanner(
        onDetect: (capture) {
          if (_handled) return;
          for (final barcode in capture.barcodes) {
            final raw = barcode.rawValue;
            if (raw != null && raw.trim().isNotEmpty) {
              _handled = true;
              final clean = raw.contains(':') ? raw.split(':').last.split('?').first : raw.trim();
              Navigator.pop(context, clean);
              break;
            }
          }
        },
      ),
    );
  }
}

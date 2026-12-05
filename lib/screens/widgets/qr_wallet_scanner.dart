import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/app_config.dart';

class QrWalletScannerScreen extends StatefulWidget {
  const QrWalletScannerScreen({super.key});

  @override
  State<QrWalletScannerScreen> createState() => _QrWalletScannerScreenState();
}

class _QrWalletScannerScreenState extends State<QrWalletScannerScreen> {
  bool _handled = false;

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final raw = (barcode.rawValue ?? '').trim();
      if (raw.isEmpty) continue;
      _handled = true;

      var addr = raw;
      if (addr.contains(':')) addr = addr.split(':').last;
      if (addr.contains('?')) addr = addr.split('?').first;
      if (addr.contains('@')) addr = addr.split('@').first;
      addr = addr.trim();

      String detectedNet = 'TRC20';
      if (addr.startsWith('0x') || addr.startsWith('0X')) {
        detectedNet = 'BEP20';
      } else if (addr.startsWith('T')) {
        detectedNet = 'TRC20';
      }

      Navigator.pop(context, {'address': addr, 'network': detectedNet});
      break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConfig.cardDark,
        title: const Text('Scan USDT Wallet QR'),
      ),
      body: Stack(
        children: [
          MobileScanner(onDetect: _onDetect),
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: AppConfig.emeraldMint, width: 3),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Positioned(
            bottom: 36,
            left: 24,
            right: 24,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppConfig.cardDark.withOpacity(0.92),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppConfig.royalGold),
              ),
              child: const Text(
                'Align TRC20 or BEP20 QR code inside frame.\nAddress & Network will auto-detect.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

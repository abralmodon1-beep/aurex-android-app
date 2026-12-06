import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/app_config.dart';
import '../../services/api_client.dart';

class DepositDialog extends StatefulWidget {
  final VoidCallback onSuccess;
  const DepositDialog({super.key, required this.onSuccess});

  @override
  State<DepositDialog> createState() => _DepositDialogState();
}

class _DepositDialogState extends State<DepositDialog> {
  final _amtCtrl = TextEditingController(text: '50');
  String _network = 'TRC20';
  bool _loading = false;
  bool _generated = false;
  String _walletAddress = '';
  double _exactPayable = 50.0;

  Future<void> _generateAddress() async {
    final amt = double.tryParse(_amtCtrl.text.trim()) ?? 0;
    if (amt < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Minimum deposit is \$10 USDT'), backgroundColor: AppConfig.coralRed),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      String addr = '';
      double payable = amt;

      try {
        final res = await ApiClient.postSigned('/deposit/intent', {
          'network': _network,
          'amount': amt,
        });
        addr = (res['address'] ?? '').toString().trim();
        payable = double.tryParse('${res['expected_amount'] ?? amt}') ?? amt;
      } catch (_) {}

      if (addr.isEmpty) {
        final wallets = await ApiClient.fetchMasterWallets();
        addr = (_network == 'BEP20' ? wallets['bep20'] : wallets['trc20']).toString().trim();
      }

      if (addr.isEmpty) {
        throw Exception('Admin has not configured $_network deposit wallet yet.');
      }

      if (mounted) {
        setState(() {
          _walletAddress = addr;
          _exactPayable = payable;
          _generated = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'.replaceAll('Exception: ', '')), backgroundColor: AppConfig.coralRed),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _confirmPaid() async {
    setState(() => _loading = true);
    try {
      await ApiClient.postSigned('/deposit/sync', {
        'network': _network,
        'amount': _exactPayable,
      });
    } catch (_) {}
    if (!mounted) return;
    Navigator.pop(context);
    widget.onSuccess();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Payment Marked as Paid! Processing within 3 to 5 minutes.'),
        backgroundColor: AppConfig.emeraldMint,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppConfig.cardDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(_generated ? 'Scan QR & Pay USDT' : 'Deposit USDT (Auto QR & Scan)'),
      content: SingleChildScrollView(
        child: !_generated
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppConfig.royalGold.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppConfig.royalGold.withOpacity(0.4)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.schedule, color: AppConfig.royalGold, size: 18),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text('Processing within 3 to 5 minutes.',
                              style: TextStyle(color: AppConfig.royalGold, fontSize: 12, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text('1. Select Network:', style: TextStyle(fontSize: 12, color: AppConfig.textSecondary)),
                  const SizedBox(height: 8),
                  Row(
                    children: ['TRC20', 'BEP20'].map((net) {
                      final active = _network == net;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: net == 'TRC20' ? 8 : 0),
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: active ? AppConfig.emeraldMint.withOpacity(0.18) : Colors.transparent,
                              side: BorderSide(color: active ? AppConfig.emeraldMint : AppConfig.cardBorder, width: 1.5),
                              foregroundColor: active ? AppConfig.emeraldMint : Colors.white,
                            ),
                            onPressed: () => setState(() => _network = net),
                            child: Text(net, style: const TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  const Text('2. Enter Deposit Amount (USDT):', style: TextStyle(fontSize: 12, color: AppConfig.textSecondary)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _amtCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.attach_money, color: AppConfig.emeraldMint),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                    child: QrImageView(data: _walletAddress, size: 165),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Send Exact: \$${_exactPayable.toStringAsFixed(2)} USDT ($_network)',
                    style: const TextStyle(color: AppConfig.emeraldMint, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppConfig.bgNavy,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppConfig.cardBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(_walletAddress, style: const TextStyle(fontSize: 11, fontFamily: 'monospace')),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy, color: AppConfig.royalGold, size: 18),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: _walletAddress));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Wallet Address Copied!'), backgroundColor: AppConfig.emeraldMint),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'After sending USDT, tap "I Have Paid" below to notify verification desk.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppConfig.textSecondary, fontSize: 11),
                  ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
          onPressed: _loading ? null : (_generated ? _confirmPaid : _generateAddress),
          child: Text(
            _loading
                ? 'Please wait...'
                : (_generated ? 'I Have Paid ✓' : 'Generate Deposit Address'),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

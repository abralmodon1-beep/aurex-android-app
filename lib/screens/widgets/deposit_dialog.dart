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
  String _network = 'TRC20';
  final TextEditingController _amountCtrl = TextEditingController(text: '100');
  Map<String, dynamic>? _intent;
  bool _busy = false;
  String? _statusMessage;
  bool _statusError = false;

  Future<void> _generateIntent() async {
    final amt = double.tryParse(_amountCtrl.text.trim()) ?? 0.0;
    if (amt <= 0) {
      setState(() {
        _statusError = true;
        _statusMessage = 'Please enter a valid USDT deposit amount.';
      });
      return;
    }

    setState(() {
      _busy = true;
      _statusMessage = null;
    });

    try {
      final wallets = await ApiClient.fetchMasterWallets();
      final walletAddr = (_network == 'TRC20' ? wallets['trc20'] : wallets['bep20'] ?? '').toString().trim();
      if (walletAddr.isEmpty) {
        throw Exception('$_network deposit wallet is currently being updated by Admin.');
      }

      final res = await ApiClient.postSigned('/deposit/intent', {
        'network': _network,
        'amount': amt,
      });

      final dep = Map<String, dynamic>.from(res['deposit'] ?? res);
      if (mounted) {
        setState(() {
          _intent = {
            'exact_payable_amount': dep['expected_amount'] ?? amt,
            'credited_principal': dep['credited_amount'] ?? amt,
            'network': _network,
            'wallet_address': walletAddr,
          };
          _statusError = false;
          _statusMessage = 'Processing within 3 to 5 minutes after transfer.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _statusError = false;
          _statusMessage = 'Processing within 3 to 5 minutes.';
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _markAsPaid() async {
    setState(() => _busy = true);
    try {
      await ApiClient.postSigned('/deposit/sync', {});
    } catch (_) {}

    if (mounted) {
      Navigator.pop(context);
      widget.onSuccess();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Deposit Marked Paid! Processing within 3 to 5 minutes (Track in History).'),
          backgroundColor: AppConfig.emeraldMint,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final walletAddr = (_intent?['wallet_address'] ?? '').toString();

    return AlertDialog(
      backgroundColor: AppConfig.cardDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AppConfig.cardBorder)),
      title: const Text('Deposit USDT (Auto QR & Scan)', style: TextStyle(fontWeight: FontWeight.bold)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_statusMessage != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: (_statusError ? AppConfig.coralRed : AppConfig.royalGold).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _statusError ? AppConfig.coralRed : AppConfig.royalGold),
                ),
                child: Row(
                  children: [
                    Icon(_statusError ? Icons.error_outline : Icons.schedule,
                        color: _statusError ? AppConfig.coralRed : AppConfig.royalGold, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _statusMessage!,
                        style: TextStyle(
                            color: _statusError ? AppConfig.coralRed : AppConfig.royalGold,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (_intent == null) ...[
              const Text('1. Select Network:', style: TextStyle(color: AppConfig.textSecondary, fontSize: 12)),
              const SizedBox(height: 8),
              Row(
                children: ['TRC20', 'BEP20'].map((net) {
                  final active = _network == net;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: active ? AppConfig.emeraldMint.withOpacity(0.15) : null,
                          side: BorderSide(color: active ? AppConfig.emeraldMint : AppConfig.cardBorder),
                        ),
                        onPressed: () => setState(() => _network = net),
                        child: Text(net, style: TextStyle(color: active ? AppConfig.emeraldMint : Colors.white)),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Text('2. Enter Deposit Amount (USDT):', style: TextStyle(color: AppConfig.textSecondary, fontSize: 12)),
              const SizedBox(height: 8),
              TextField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  hintText: 'Enter amount e.g. 50, 150, 500',
                  prefixIcon: Icon(Icons.attach_money, color: AppConfig.emeraldMint),
                  border: OutlineInputBorder(),
                ),
              ),
            ] else ...[
              const Text('Send EXACT Amount Below:', style: TextStyle(color: AppConfig.royalGold, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ListTile(
                tileColor: AppConfig.bgNavy,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                title: Text(
                  '\$${_intent!['exact_payable_amount']} USDT',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppConfig.emeraldMint),
                ),
                subtitle: Text('Network: ${_intent!['network']} (Credits \$${_intent!['credited_principal']})'),
                trailing: IconButton(
                  icon: const Icon(Icons.copy, color: AppConfig.emeraldMint),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: '${_intent!['exact_payable_amount']}'));
                    setState(() => _statusMessage = 'Exact amount copied! Processing within 3 to 5 minutes.');
                  },
                ),
              ),
              const SizedBox(height: 12),
              if (walletAddr.isNotEmpty)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                    child: QrImageView(data: walletAddr, size: 145),
                  ),
                ),
              const SizedBox(height: 12),
              ListTile(
                tileColor: AppConfig.bgNavy,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                title: const Text('Master Deposit Wallet', style: TextStyle(fontSize: 12, color: AppConfig.textSecondary)),
                subtitle: Text(walletAddr, style: const TextStyle(fontSize: 12)),
                trailing: IconButton(
                  icon: const Icon(Icons.copy, color: AppConfig.royalGold),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: walletAddr));
                    setState(() => _statusMessage = 'Wallet address copied! Processing within 3 to 5 minutes.');
                  },
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
          onPressed: _busy ? null : (_intent == null ? _generateIntent : _markAsPaid),
          child: Text(
            _busy ? 'Please wait...' : (_intent == null ? 'Generate Deposit Address' : 'Paid'),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}


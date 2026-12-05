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
  double _tier = 100.0;
  Map<String, dynamic>? _intent;
  bool _busy = false;
  String? _statusMessage;
  bool _statusError = false;

  Future<void> _generateIntent() async {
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
        'amount': _tier,
      });

      final dep = Map<String, dynamic>.from(res['deposit'] ?? res);
      if (mounted) {
        setState(() {
          _intent = {
            'exact_payable_amount': dep['expected_amount'] ?? _tier,
            'credited_principal': dep['credited_amount'] ?? _tier,
            'network': _network,
            'wallet_address': walletAddr,
          };
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _statusError = true;
          _statusMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _checkPaymentNow() async {
    setState(() {
      _busy = true;
      _statusError = false;
      _statusMessage = 'Scanning blockchain for 19 confirmations...';
    });
    try {
      final res = await ApiClient.postSigned('/deposit/sync', {});
      final credited = (res['credited'] ?? 0) as int;
      if (credited > 0) {
        if (mounted) {
          Navigator.pop(context);
          widget.onSuccess();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Deposit Confirmed & Credited to Wallet!'),
              backgroundColor: AppConfig.emeraldMint,
            ),
          );
        }
      } else {
        if (mounted) {
          setState(() {
            _statusError = false;
            _statusMessage = 'Payment logged! Waiting for 19 on-chain confirmations (1–2 mins). Close & track status in Deposit Ledger below.';
          });
          widget.onSuccess();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _statusError = true;
          _statusMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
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
                  color: (_statusError ? AppConfig.coralRed : AppConfig.emeraldMint).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _statusError ? AppConfig.coralRed : AppConfig.emeraldMint),
                ),
                child: Row(
                  children: [
                    if (_busy)
                      const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppConfig.emeraldMint))
                    else
                      Icon(_statusError ? Icons.error_outline : Icons.sync, color: _statusError ? AppConfig.coralRed : AppConfig.emeraldMint, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _statusMessage!,
                        style: TextStyle(color: _statusError ? AppConfig.coralRed : AppConfig.emeraldMint, fontSize: 12, fontWeight: FontWeight.w600),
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
              const Text('2. Select Fixed Tier Amount:', style: TextStyle(color: AppConfig.textSecondary, fontSize: 12)),
              const SizedBox(height: 8),
              DropdownButtonFormField<double>(
                value: _tier,
                dropdownColor: AppConfig.cardDark,
                items: AppConfig.planTiers
                    .map((t) => DropdownMenuItem<double>(
                          value: t['principal'],
                          child: Text('\$${(t['principal'] as double).toStringAsFixed(0)} (${t['tier']})'),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _tier = v ?? 100.0),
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
                    setState(() {
                      _statusError = false;
                      _statusMessage = 'Exact micro-cent amount copied to clipboard!';
                    });
                  },
                ),
              ),
              const SizedBox(height: 12),
              if (walletAddr.isNotEmpty)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                    child: QrImageView(data: walletAddr, size: 150),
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
                    setState(() {
                      _statusError = false;
                      _statusMessage = 'Master wallet address copied!';
                    });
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
          onPressed: _busy ? null : (_intent == null ? _generateIntent : _checkPaymentNow),
          child: Text(
            _busy
                ? 'Scanning...'
                : (_intent == null ? 'Generate Deposit Address' : 'I Have Sent Payment'),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

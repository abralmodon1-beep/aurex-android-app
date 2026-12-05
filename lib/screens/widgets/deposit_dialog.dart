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

  void _toast(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppConfig.coralRed : AppConfig.emeraldMint,
      ),
    );
  }

  Future<void> _generateIntent() async {
    setState(() => _busy = true);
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
      _toast(e.toString().replaceAll('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _checkPaymentNow() async {
    setState(() => _busy = true);
    try {
      final res = await ApiClient.postSigned('/deposit/sync', {});
      final credited = (res['credited'] ?? 0) as int;
      if (credited > 0) {
        _toast('Deposit Confirmed & Credited!');
        if (mounted) {
          Navigator.pop(context);
          widget.onSuccess();
        }
      } else {
        _toast('Scanning blockchain... Wait 1–2 mins for 19 confirmations & tap again.');
      }
    } catch (e) {
      _toast(e.toString().replaceAll('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final walletAddr = (_intent?['wallet_address'] ?? '').toString();

    return AlertDialog(
      backgroundColor: AppConfig.cardDark,
      title: const Text('Deposit USDT (Auto QR & Scan)'),
      content: SingleChildScrollView(
        child: _intent == null
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Send EXACT Amount Below:', style: TextStyle(color: AppConfig.royalGold, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ListTile(
                    tileColor: AppConfig.bgNavy,
                    title: Text(
                      '\$${_intent!['exact_payable_amount']} USDT',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppConfig.emeraldMint),
                    ),
                    subtitle: Text('Network: ${_intent!['network']} (Credits \$${_intent!['credited_principal']})'),
                    trailing: IconButton(
                      icon: const Icon(Icons.copy, color: AppConfig.emeraldMint),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: '${_intent!['exact_payable_amount']}'));
                        _toast('Exact micro-cent amount copied!');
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
                    title: const Text('Master Deposit Wallet', style: TextStyle(fontSize: 12, color: AppConfig.textSecondary)),
                    subtitle: Text(walletAddr, style: const TextStyle(fontSize: 12)),
                    trailing: IconButton(
                      icon: const Icon(Icons.copy, color: AppConfig.royalGold),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: walletAddr));
                        _toast('Wallet address copied!');
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Scan QR or copy wallet. After sending, tap "I Have Sent Payment" below.',
                    style: TextStyle(fontSize: 12, color: AppConfig.textSecondary),
                  ),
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
                ? 'Please Wait...'
                : (_intent == null ? 'Generate Deposit Address' : 'I Have Sent Payment'),
          ),
        ),
      ],
    );
  }
}

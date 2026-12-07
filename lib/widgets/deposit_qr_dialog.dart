import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';

class DepositQrDialog extends StatefulWidget {
  final VoidCallback onSuccess;
  const DepositQrDialog({super.key, required this.onSuccess});

  @override
  State<DepositQrDialog> createState() => _DepositQrDialogState();
}

class _DepositQrDialogState extends State<DepositQrDialog> {
  final _amtCtrl = TextEditingController(text: '100');
  String _network = 'TRC20';
  Map<String, dynamic> _wallets = {'trc20': '', 'bep20': ''};
  bool _loading = true;
  bool _submitting = false;
  late final double _microCent;

  @override
  void initState() {
    super.initState();
    _microCent = (Random().nextInt(89) + 10) / 100.0;
    _loadWallets();
  }

  Future<void> _loadWallets() async {
    try {
      final row = await Supabase.instance.client
          .from('system_settings')
          .select('value')
          .eq('key', 'wallets')
          .maybeSingle();
      if (row != null && row['value'] is Map && mounted) {
        setState(() => _wallets = Map<String, dynamic>.from(row['value']));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submitDeposit(double exactAmount, String address) async {
    if (address.isEmpty || _submitting) return;
    setState(() => _submitting = true);
    try {
      await ApiService.postSigned('/deposit/create', {
        'network': _network,
        'expected_amount': exactAmount,
        'wallet_address': address,
      });
      if (mounted) {
        Navigator.pop(context);
        widget.onSuccess();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Deposit of \$${exactAmount.toStringAsFixed(2)} registered! Auto-verifying...'),
            backgroundColor: AppColors.emeraldMint,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'.replaceAll('Exception: ', '')), backgroundColor: AppColors.coralRed),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final base = double.tryParse(_amtCtrl.text.trim()) ?? 0.0;
    final fee = _network == 'TRC20' ? 1.0 : 0.0;
    final exact = base > 0 ? base + fee + _microCent : 0.0;
    final addr = (_network == 'TRC20' ? _wallets['trc20'] : _wallets['bep20'] ?? '').toString();

    return AlertDialog(
      backgroundColor: AppColors.cardDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Institutional USDT Deposit', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      content: _loading
          ? const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()))
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: _network,
                    dropdownColor: AppColors.bgNavy,
                    decoration: const InputDecoration(labelText: 'Network Rail', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'TRC20', child: Text('USDT (TRC20 • +\$1.00 Fee)')),
                      DropdownMenuItem(value: 'BEP20', child: Text('USDT (BEP20 • \$0.00 Fee)')),
                    ],
                    onChanged: (v) => setState(() => _network = v!),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _amtCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Deposit Amount (USDT)', border: OutlineInputBorder()),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.bgNavy, borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      children: [
                        Text('Send Exact: \$${exact.toStringAsFixed(2)} USDT',
                            style: const TextStyle(color: AppColors.royalGold, fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 8),
                        if (addr.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.all(8),
                            color: Colors.white,
                            child: QrImageView(data: addr, size: 135),
                          ),
                        const SizedBox(height: 8),
                        SelectableText(addr.isEmpty ? 'Wallet configuring...' : addr,
                            textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
                        TextButton.icon(
                          onPressed: addr.isEmpty
                              ? null
                              : () {
                                  Clipboard.setData(ClipboardData(text: addr));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Wallet address copied!')),
                                  );
                                },
                          icon: const Icon(Icons.copy, size: 15, color: AppColors.emeraldMint),
                          label: const Text('Copy Wallet Address', style: TextStyle(color: AppColors.emeraldMint, fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldMint, foregroundColor: AppColors.bgNavy),
          onPressed: (_submitting || exact <= 0 || addr.isEmpty) ? null : () => _submitDeposit(exact, addr),
          child: Text(_submitting ? 'Verifying...' : 'I Have Sent USDT', style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';
import '../../services/biometric_service.dart';
import '../../widgets/camera_qr_scanner.dart';

class UsdtWithdrawDialog extends StatefulWidget {
  final double availableBalance;
  final Map<String, dynamic>? profile;
  final VoidCallback onSuccess;

  const UsdtWithdrawDialog({
    super.key,
    required this.availableBalance,
    required this.profile,
    required this.onSuccess,
  });

  @override
  State<UsdtWithdrawDialog> createState() => _UsdtWithdrawDialogState();
}

class _UsdtWithdrawDialogState extends State<UsdtWithdrawDialog> {
  late final TextEditingController _addrCtrl;
  final _amtCtrl = TextEditingController();
  String _net = 'TRC20';

  @override
  void initState() {
    super.initState();
    _addrCtrl = TextEditingController(text: '${widget.profile?['usdt_address'] ?? ''}');
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cardDark,
      title: const Text('Withdraw Available Balance'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Available: \$${widget.availableBalance.toStringAsFixed(2)} USDT',
                style: const TextStyle(color: AppColors.emeraldMint, fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _net,
              dropdownColor: AppColors.bgNavy,
              decoration: const InputDecoration(labelText: 'Network'),
              items: const [
                DropdownMenuItem(value: 'TRC20', child: Text('USDT (TRC20 • \$1 Fee)')),
                DropdownMenuItem(value: 'BEP20', child: Text('USDT (BEP20 • \$0 Fee)')),
              ],
              onChanged: (v) => setState(() => _net = v!),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _addrCtrl,
              decoration: InputDecoration(
                labelText: 'Receiving USDT Address',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.qr_code_scanner, color: AppColors.emeraldMint),
                  onPressed: () async {
                    final res = await Navigator.push<Map<String, String>>(
                      context,
                      MaterialPageRoute(builder: (_) => const CameraQrScanner()),
                    );
                    if (res != null) {
                      setState(() {
                        _addrCtrl.text = res['address'] ?? '';
                        if (res['network'] == 'TRC20' || res['network'] == 'BEP20') _net = res['network']!;
                      });
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _amtCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Amount (Min \$50 USDT)'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.royalGold, foregroundColor: AppColors.bgNavy),
          onPressed: () async {
            final amt = double.tryParse(_amtCtrl.text.trim()) ?? 0;
            if (amt < 50 || amt > widget.availableBalance || _addrCtrl.text.trim().isEmpty) return;
            if (!await BiometricService.authenticate()) return;
            if (context.mounted) Navigator.pop(context);
            try {
              await ApiService.postSigned('/withdrawal/request', {
                'network': _net,
                'wallet_address': _addrCtrl.text.trim(),
                'gross_amount': amt,
                'source': 'deposit',
              });
              widget.onSuccess();
            } catch (_) {}
          },
          child: const Text('Submit Payout', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';
import '../../services/biometric_service.dart';
import '../../widgets/camera_qr_scanner.dart';

class UsdtWithdrawDialog extends StatefulWidget {
  final Map<String, dynamic>? profile;
  final double availableBalance;
  final VoidCallback onSubmitted;

  const UsdtWithdrawDialog({
    super.key,
    required this.profile,
    required this.availableBalance,
    required this.onSubmitted,
  });

  @override
  State<UsdtWithdrawDialog> createState() => _UsdtWithdrawDialogState();
}

class _UsdtWithdrawDialogState extends State<UsdtWithdrawDialog> {
  final _addrCtrl = TextEditingController();
  final _amtCtrl = TextEditingController();
  String _net = 'TRC20';
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _addrCtrl.text = '${widget.profile?['usdt_address'] ?? ''}';
    final savedNet = '${widget.profile?['usdt_network'] ?? 'TRC20'}';
    if (savedNet == 'TRC20' || savedNet == 'BEP20') _net = savedNet;
  }

  Future<void> _submit() async {
    final freeze = BiometricService.checkFreezeError(widget.profile);
    if (freeze != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(freeze), backgroundColor: AppColors.coralRed));
      return;
    }
    final amt = double.tryParse(_amtCtrl.text.trim()) ?? 0.0;
    final addr = _addrCtrl.text.trim();
    if (amt < 10 || amt > widget.availableBalance || addr.length < 15) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Min \$10 USDT within balance & valid wallet required.'), backgroundColor: AppColors.coralRed),
      );
      return;
    }
    final okBio = await BiometricService.authenticate();
    if (!okBio) return;
    setState(() => _sending = true);
    try {
      await ApiService.postSigned('/withdrawal/request', {
        'network': _net,
        'wallet_address': addr,
        'gross_amount': amt,
        'source': 'deposit',
      });
      if (mounted) Navigator.pop(context);
      widget.onSubmitted();
    } catch (e) {
      if (mounted) {
        setState(() => _sending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'.replaceAll('Exception: ', '')), backgroundColor: AppColors.coralRed),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cardDark,
      title: const Text('Withdraw USDT'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            value: _net,
            dropdownColor: AppColors.bgNavy,
            items: const [
              DropdownMenuItem(value: 'TRC20', child: Text('USDT (TRC20)')),
              DropdownMenuItem(value: 'BEP20', child: Text('USDT (BEP20)')),
            ],
            onChanged: (v) => setState(() => _net = v!),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _addrCtrl,
            decoration: InputDecoration(
              labelText: 'Receiving Wallet Address',
              suffixIcon: IconButton(
                icon: const Icon(Icons.qr_code_scanner, color: AppColors.emeraldMint),
                onPressed: () async {
                  final scanned = await Navigator.push<String>(
                    context,
                    MaterialPageRoute(builder: (_) => const QrWalletScannerScreen()),
                  );
                  if (scanned != null && scanned.isNotEmpty) {
                    setState(() => _addrCtrl.text = scanned);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _amtCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: 'Amount (Avail: \$${widget.availableBalance.toStringAsFixed(2)})'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldMint, foregroundColor: AppColors.bgNavy),
          onPressed: _sending ? null : _submit,
          child: Text(_sending ? 'Sending...' : 'Confirm'),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';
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
  String? _bannerMsg;
  bool _bannerError = false;

  @override
  void initState() {
    super.initState();
    _fillSavedWallet('TRC20');
  }

  void _fillSavedWallet(String chain) {
    final saved = widget.profile?['saved_crypto_wallets'];
    String addr = '';
    if (saved is Map && saved[chain] is Map) {
      addr = '${saved[chain]['address'] ?? ''}'.trim();
    }
    if (addr.isEmpty && chain == 'TRC20') {
      addr = '${widget.profile?['usdt_address'] ?? ''}'.trim();
    }
    _addrCtrl.text = addr;
  }

  Future<void> _submitWithdraw() async {
    final addr = _addrCtrl.text.trim();
    final amt = double.tryParse(_amtCtrl.text.trim()) ?? 0.0;

    if (addr.length < 15) {
      setState(() {
        _bannerError = true;
        _bannerMsg = 'Please enter or scan a valid $_net wallet address.';
      });
      return;
    }
    if (amt < 20) {
      setState(() {
        _bannerError = true;
        _bannerMsg = 'Minimum withdrawal amount is \$20.00 USDT.';
      });
      return;
    }
    if (amt > widget.availableBalance) {
      setState(() {
        _bannerError = true;
        _bannerMsg = 'Insufficient Available Balance (\$${widget.availableBalance.toStringAsFixed(2)}).';
      });
      return;
    }

    setState(() {
      _sending = true;
      _bannerMsg = null;
    });

    try {
      await ApiService.postSigned('/withdrawal/request', {
        'network': _net,
        'wallet_address': addr,
        'gross_amount': amt,
      });

      if (!mounted) return;
      setState(() {
        _sending = false;
        _bannerError = false;
        _bannerMsg = 'Withdrawal of \$${amt.toStringAsFixed(2)} USDT ($_net) submitted!';
      });
      widget.onSubmitted();
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) Navigator.pop(context);
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _sending = false;
          _bannerError = true;
          _bannerMsg = '${'$e'.replaceAll('Exception:', '').trim()}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTrc = _net == 'TRC20';
    final accent = isTrc ? AppColors.emeraldMint : AppColors.royalGold;

    return Dialog(
      backgroundColor: AppColors.cardDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: accent.withValues(alpha: 0.45)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_bannerMsg != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: (_bannerError ? AppColors.coralRed : AppColors.emeraldMint).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _bannerError ? AppColors.coralRed : AppColors.emeraldMint),
                ),
                child: Text(
                  _bannerMsg!,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _bannerError ? AppColors.coralRed : AppColors.emeraldMint),
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Withdraw USDT', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                Text(
                  'Avail: \$${widget.availableBalance.toStringAsFixed(2)}',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: accent),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'TRC20', label: Text('Tron (TRC20)')),
                  ButtonSegment(value: 'BEP20', label: Text('BNB (BEP20)')),
                ],
                selected: {_net},
                onSelectionChanged: (s) {
                  setState(() => _net = s.first);
                  _fillSavedWallet(s.first);
                },
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _addrCtrl,
              decoration: InputDecoration(
                labelText: '$_net Wallet Address',
                border: const OutlineInputBorder(),
                isDense: true,
                suffixIcon: IconButton(
                  icon: Icon(Icons.qr_code_scanner, size: 20, color: accent),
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
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _amtCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Amount (\$20 Min)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.royalGold, foregroundColor: AppColors.bgNavy),
                  onPressed: () => setState(() => _amtCtrl.text = widget.availableBalance.toStringAsFixed(2)),
                  child: const Text('MAX', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: accent, foregroundColor: AppColors.bgNavy, padding: const EdgeInsets.symmetric(vertical: 13)),
                    onPressed: _sending ? null : _submitWithdraw,
                    child: Text(_sending ? 'Submitting...' : 'Confirm Withdraw', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


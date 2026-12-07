import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/app_colors.dart';
import '../services/api_service.dart';

class DepositQrDialog extends StatefulWidget {
  final VoidCallback onSuccess;
  const DepositQrDialog({super.key, required this.onSuccess});

  @override
  State<DepositQrDialog> createState() => _DepositQrDialogState();
}

class _DepositQrDialogState extends State<DepositQrDialog> {
  final _amtCtrl = TextEditingController();
  final _txCtrl = TextEditingController();
  String _net = 'TRC20';

  String _trc20Addr = 'T9yD14Nj9j7xAB4dbGeiX9h8unkKHxuWwb';
  String _bep20Addr = '0x71C7656EC7ab88b098defB751B7401B5f6d8976F';

  bool _sending = false;
  String? _bannerMsg;
  bool _bannerError = false;

  @override
  void initState() {
    super.initState();
    _loadBothWallets();
  }

  Future<void> _loadBothWallets() async {
    try {
      final row = await Supabase.instance.client
          .from('system_settings')
          .select('value')
          .inFilter('key', ['deposit_wallets', 'wallets'])
          .limit(1)
          .maybeSingle();
      final val = row?['value'];
      if (val is Map && mounted) {
        final t = '${val['trc20'] ?? val['TRC20'] ?? ''}'.trim();
        final b = '${val['bep20'] ?? val['BEP20'] ?? ''}'.trim();
        setState(() {
          if (t.startsWith('T') && t.length > 20) _trc20Addr = t;
          if (b.startsWith('0x') && b.length > 20) _bep20Addr = b;
        });
      }
    } catch (_) {}
  }

  String get _activeAddress => _net == 'TRC20' ? _trc20Addr : _bep20Addr;

  Future<void> _submitPaid() async {
    final amt = double.tryParse(_amtCtrl.text.trim()) ?? 0.0;
    if (amt < 50 || amt > 5000) {
      setState(() {
        _bannerError = true;
        _bannerMsg = 'Enter deposit amount between \$50 and \$5,000 USDT.';
      });
      return;
    }

    setState(() {
      _sending = true;
      _bannerMsg = null;
    });

    try {
      final intent = await ApiService.postSigned('/deposit/intent', {
        'network': _net,
        'amount': amt,
      });
      final expected = intent['expected_amount'] ?? amt;
      try {
        await ApiService.postSigned('/deposit/sync', {});
      } catch (_) {}

      if (!mounted) return;
      setState(() {
        _sending = false;
        _bannerError = false;
        _bannerMsg = 'Paid Recorded (\$$expected USDT • $_net)! Crediting within 3–5 minutes.';
      });
      widget.onSuccess();
      Future.delayed(const Duration(milliseconds: 1400), () {
        if (mounted) Navigator.pop(context);
      });
    } catch (e) {
      if (mounted) {
        final cleanErr = '$e'.replaceAll('Exception:', '').trim();
        setState(() {
          _sending = false;
          _bannerError = true;
          _bannerMsg = cleanErr.contains('row-level') || cleanErr.contains('relation')
              ? 'Deposit server policy error. Please ensure Worker /deposit/intent uses Service Role key.'
              : cleanErr;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTrc = _net == 'TRC20';
    final accent = isTrc ? AppColors.emeraldMint : AppColors.royalGold;
    final addr = _activeAddress;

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
                child: Row(
                  children: [
                    Icon(_bannerError ? Icons.error_outline : Icons.check_circle,
                        color: _bannerError ? AppColors.coralRed : AppColors.emeraldMint, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _bannerMsg!,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _bannerError ? AppColors.coralRed : AppColors.emeraldMint),
                      ),
                    ),
                  ],
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Deposit USDT', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: accent.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(8)),
                  child: Text(isTrc ? 'TRON TRC20' : 'BNB BEP20', style: TextStyle(color: accent, fontSize: 10.5, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'TRC20', label: Text('Tron (TRC20)')),
                ButtonSegment(value: 'BEP20', label: Text('BNB (BEP20)')),
              ],
              selected: {_net},
              onSelectionChanged: (s) => setState(() => _net = s.first),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: accent, width: 2),
              ),
              child: QrImageView(data: addr, size: 145),
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: addr));
                setState(() {
                  _bannerError = false;
                  _bannerMsg = '$_net Address Copied!';
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.bgNavy,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accent.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(addr, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                    const SizedBox(width: 8),
                    Icon(Icons.copy, size: 17, color: accent),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amtCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Deposit Amount (\$50 - \$5,000 USDT)', border: OutlineInputBorder(), isDense: true),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _txCtrl,
              decoration: const InputDecoration(labelText: 'TXID / Transaction Hash (Optional)', border: OutlineInputBorder(), isDense: true),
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
                    onPressed: _sending ? null : _submitPaid,
                    child: Text(_sending ? 'Verifying...' : 'Paid', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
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

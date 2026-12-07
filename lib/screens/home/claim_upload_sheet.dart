import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';

class ClaimUploadSheet extends StatefulWidget {
  const ClaimUploadSheet({super.key});

  @override
  State<ClaimUploadSheet> createState() => _ClaimUploadSheetState();
}

class _ClaimUploadSheetState extends State<ClaimUploadSheet> {
  final _amtCtrl = TextEditingController();
  final _txCtrl = TextEditingController();
  String _net = 'TRC20';
  bool _sending = false;
  String? _bannerMsg;
  bool _bannerError = false;
  List<Map<String, dynamic>> _claimHistory = [];

  @override
  void initState() {
    super.initState();
    _loadClaims();
  }

  Future<void> _loadClaims() async {
    try {
      final rows = await ApiService.fetchTable('deposit_claims');
      if (mounted) setState(() => _claimHistory = rows);
    } catch (_) {}
  }

  String _fmtDt(dynamic raw) {
    final dt = DateTime.tryParse('${raw ?? ''}')?.toLocal();
    return dt == null ? 'Recorded' : DateFormat('dd MMM yyyy • hh:mm a').format(dt);
  }

  void _openClaimHistory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (_) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Deposit Claim History', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          if (_claimHistory.isEmpty)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No claim submissions yet.')))
          else
            ..._claimHistory.map((c) {
              final st = '${c['status'] ?? 'pending'}'.toUpperCase();
              final col = st == 'APPROVED' || st == 'CREDITED'
                  ? AppColors.emeraldMint
                  : (st == 'REJECTED' ? AppColors.coralRed : AppColors.royalGold);
              return Card(
                color: AppColors.bgNavy,
                child: ListTile(
                  title: Text('\$${c['amount'] ?? 0} USDT (${c['network'] ?? 'TRC20'})', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${_fmtDt(c['created_at'])}\nTXID: ${c['txid'] ?? 'N/A'}', style: const TextStyle(fontSize: 11)),
                  isThreeLine: true,
                  trailing: Text(st, style: TextStyle(color: col, fontWeight: FontWeight.bold, fontSize: 11)),
                ),
              );
            }),
        ],
      ),
    );
  }

  Future<void> _submitClaim() async {
    final amt = double.tryParse(_amtCtrl.text.trim()) ?? 0.0;
    final tx = _txCtrl.text.trim();
    if (amt < 50 || tx.length < 6) {
      setState(() {
        _bannerError = true;
        _bannerMsg = 'Enter valid amount (\$50+) and Transaction Hash / TXID.';
      });
      return;
    }

    setState(() {
      _sending = true;
      _bannerMsg = null;
    });

    try {
      await ApiService.postSigned('/deposit/claim', {
        'amount': amt,
        'network': _net,
        'txid': tx,
      });
      await _loadClaims();
      if (!mounted) return;
      setState(() {
        _sending = false;
        _bannerError = false;
        _bannerMsg = 'Claim submitted! Our audit team will verify & credit shortly.';
        _amtCtrl.clear();
        _txCtrl.clear();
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
    return Padding(
      padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(context).viewInsets.bottom + 22),
      child: SingleChildScrollView(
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
                child: Text(_bannerMsg!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _bannerError ? AppColors.coralRed : AppColors.emeraldMint)),
              ),
            Row(
              children: [
                const Expanded(child: Text('Submit Deposit Claim', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                TextButton.icon(
                  onPressed: _openClaimHistory,
                  icon: const Icon(Icons.history, color: AppColors.royalGold, size: 18),
                  label: const Text('History', style: TextStyle(color: AppColors.royalGold, fontWeight: FontWeight.bold)),
                ),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 10),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'TRC20', label: Text('TRC20')),
                ButtonSegment(value: 'BEP20', label: Text('BEP20')),
              ],
              selected: {_net},
              onSelectionChanged: (s) => setState(() => _net = s.first),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amtCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Deposited Amount (USDT)', border: OutlineInputBorder(), isDense: true),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _txCtrl,
              decoration: const InputDecoration(labelText: 'Blockchain TXID / Transaction Hash', border: OutlineInputBorder(), isDense: true),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.royalGold, foregroundColor: AppColors.bgNavy, padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: _sending ? null : _submitClaim,
                child: Text(_sending ? 'Submitting Claim...' : 'Submit Deposit Claim', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

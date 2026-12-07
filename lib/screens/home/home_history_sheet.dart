import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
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
  String _address = 'T9yD14Nj9j7xAB4dbGeiX9h8unkKHxuWwb';
  bool _sending = false;
  String? _bannerMsg;
  bool _bannerError = false;

  @override
  void initState() {
    super.initState();
    _fetchWalletAddress();
  }

  Future<void> _fetchWalletAddress() async {
    try {
      final res = await ApiService.postSigned('/deposit/intent', {'network': _net, 'amount': 50});
      if (mounted && '${res['address'] ?? ''}'.isNotEmpty) {
        setState(() => _address = '${res['address']}');
      }
    } catch (_) {}
  }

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
      final intent = await ApiService.postSigned('/deposit/intent', {'network': _net, 'amount': amt});
      await ApiService.postSigned('/deposit/sync', {});
      final expected = intent['expected_amount'] ?? amt;

      if (!mounted) return;
      setState(() {
        _sending = false;
        _bannerError = false;
        _bannerMsg = 'Paid Recorded (\$$expected USDT)! Crediting within 3–5 minutes.';
      });
      widget.onSuccess();
      Future.delayed(const Duration(milliseconds: 1400), () {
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
    return Dialog(
      backgroundColor: AppColors.cardDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
            const Text('Deposit USDT Vault', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'TRC20', label: Text('TRC20')),
                ButtonSegment(value: 'BEP20', label: Text('BEP20')),
              ],
              selected: {_net},
              onSelectionChanged: (s) {
                setState(() => _net = s.first);
                _fetchWalletAddress();
              },
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: QrImageView(data: _address, size: 140),
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: _address));
                setState(() {
                  _bannerError = false;
                  _bannerMsg = '$_net Wallet Address Copied!';
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(color: AppColors.bgNavy, borderRadius: BorderRadius.circular(10)),
                child: Row(
                  children: [
                    Expanded(child: Text(_address, style: const TextStyle(fontSize: 11), overflow: TextOverflow.ellipsis)),
                    const Icon(Icons.copy, size: 16, color: AppColors.emeraldMint),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amtCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Deposit Amount (\$50 - \$5,000)', border: OutlineInputBorder(), isDense: true),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _txCtrl,
              decoration: const InputDecoration(labelText: 'TXID / Hash (Optional)', border: OutlineInputBorder(), isDense: true),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldMint, foregroundColor: AppColors.bgNavy),
                    onPressed: _sending ? null : _submitPaid,
                    child: Text(_sending ? 'Verifying...' : 'Paid', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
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
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/app_colors.dart';

class HomeHistorySheet extends StatelessWidget {
  final List<Map<String, dynamic>> deposits;
  final List<Map<String, dynamic>> plans;
  final List<Map<String, dynamic>> withdrawals;

  const HomeHistorySheet({
    super.key,
    required this.deposits,
    required this.plans,
    required this.withdrawals,
  });

  String _fmtDateTime(dynamic raw) {
    final dt = DateTime.tryParse('${raw ?? ''}')?.toLocal();
    if (dt == null) return 'Date & Time Recorded';
    return DateFormat('dd MMM yyyy • hh:mm a').format(dt);
  }

  Widget _empty(String msg) => Center(child: Text(msg, style: const TextStyle(color: AppColors.textSecondary)));

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.72,
        child: Column(
          children: [
            const SizedBox(height: 12),
            const Text('Complete Account Ledger', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const TabBar(
              indicatorColor: AppColors.emeraldMint,
              labelColor: AppColors.emeraldMint,
              tabs: [Tab(text: 'Deposits'), Tab(text: 'Plans'), Tab(text: 'Withdrawals')],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  deposits.isEmpty
                      ? _empty('No deposit records yet.')
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: deposits.length,
                          itemBuilder: (_, i) {
                            final d = deposits[i];
                            final amt = d['credited_amount'] ?? d['amount'] ?? 0;
                            final st = '${d['status'] ?? 'pending'}'.toUpperCase();
                            final col = st == 'CREDITED' || st == 'APPROVED'
                                ? AppColors.emeraldMint
                                : (st == 'REJECTED' ? AppColors.coralRed : AppColors.royalGold);
                            return Card(
                              color: AppColors.bgNavy,
                              child: ListTile(
                                title: Text('\$$amt USDT (${d['network'] ?? 'TRC20'})', style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('${_fmtDateTime(d['created_at'])}\nExpected: \$${d['expected_amount'] ?? amt}', style: const TextStyle(fontSize: 11)),
                                isThreeLine: true,
                                trailing: Text(st, style: TextStyle(color: col, fontWeight: FontWeight.bold, fontSize: 11)),
                              ),
                            );
                          },
                        ),
                  plans.isEmpty
                      ? _empty('No plan records yet.')
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: plans.length,
                          itemBuilder: (_, i) {
                            final p = plans[i];
                            final amt = p['principal'] ?? p['amount'] ?? 0;
                            return Card(
                              color: AppColors.bgNavy,
                              child: ListTile(
                                title: Text('${p['plan_tier'] ?? p['tier'] ?? 'Vault'} • \$$amt', style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text(_fmtDateTime(p['created_at']), style: const TextStyle(fontSize: 11)),
                                trailing: Text('${p['status'] ?? 'active'}'.toUpperCase(), style: const TextStyle(color: AppColors.emeraldMint, fontWeight: FontWeight.bold, fontSize: 11)),
                              ),
                            );
                          },
                        ),
                  withdrawals.isEmpty
                      ? _empty('No withdrawal records yet.')
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: withdrawals.length,
                          itemBuilder: (_, i) {
                            final w = withdrawals[i];
                            final st = '${w['status'] ?? 'pending'}'.toUpperCase();
                            final col = st == 'PAID' ? AppColors.emeraldMint : (st == 'REJECTED' ? AppColors.coralRed : AppColors.royalGold);
                            return Card(
                              color: AppColors.bgNavy,
                              child: ListTile(
                                title: Text('\$${w['gross_amount']} USDT (${w['network'] ?? ''})', style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('${_fmtDateTime(w['created_at'])}\n${w['wallet_address'] ?? ''}', style: const TextStyle(fontSize: 11)),
                                isThreeLine: true,
                                trailing: Text(st, style: TextStyle(color: col, fontWeight: FontWeight.bold, fontSize: 11)),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

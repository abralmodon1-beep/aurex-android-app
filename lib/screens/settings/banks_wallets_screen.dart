import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';
import '../../services/biometric_service.dart';
import '../../services/currency_rate_service.dart';
import 'banks_data.dart';

class BanksWalletsScreen extends StatefulWidget {
  final String country;
  final Map<String, dynamic>? profile;
  const BanksWalletsScreen({super.key, required this.country, this.profile});

  @override
  State<BanksWalletsScreen> createState() => _BanksWalletsScreenState();
}

class _BanksWalletsScreenState extends State<BanksWalletsScreen> {
  bool _showBanks = false;
  String _search = '';
  Map<String, dynamic> _saved = {};
  double _availBal = 0.0;

  @override
  void initState() {
    super.initState();
    _availBal = double.tryParse('${widget.profile?['deposit_balance'] ?? 0}') ?? 0.0;
    final raw = widget.profile?['saved_bank_accounts'];
    if (raw is Map) {
      _saved = Map<String, dynamic>.from(raw);
    } else if (raw is String && raw.isNotEmpty) {
      try { _saved = Map<String, dynamic>.from(jsonDecode(raw)); } catch (_) {}
    }
    _refreshBalance();
  }

  Future<void> _refreshBalance() async {
    final p = await ApiService.fetchUserProfile();
    if (mounted && p != null) {
      setState(() => _availBal = double.tryParse('${p['deposit_balance'] ?? 0}') ?? 0.0);
    }
  }

  void _openConnectDialog(String method) {
    final ex = _saved[method] is Map ? Map<String, dynamic>.from(_saved[method]) : {};
    final titleCtrl = TextEditingController(text: '${ex['title'] ?? ''}');
    final accCtrl = TextEditingController(text: '${ex['account'] ?? ''}');
    final ibanCtrl = TextEditingController(text: '${ex['iban'] ?? ''}');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: Text('Connect $method'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Account Title (Full Name)')),
            const SizedBox(height: 10),
            TextField(controller: accCtrl, decoration: const InputDecoration(labelText: 'Account / Mobile Number')),
            const SizedBox(height: 10),
            TextField(controller: ibanCtrl, decoration: const InputDecoration(labelText: 'IBAN (Optional)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldMint, foregroundColor: AppColors.bgNavy),
            onPressed: () async {
              final uid = Supabase.instance.client.auth.currentUser?.id;
              if (uid == null || titleCtrl.text.trim().isEmpty || accCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              final updated = Map<String, dynamic>.from(_saved);
              updated[method] = {'title': titleCtrl.text.trim(), 'account': accCtrl.text.trim(), 'iban': ibanCtrl.text.trim()};
              await Supabase.instance.client.from('users').update({
                'local_bank_name': method,
                'local_account_title': titleCtrl.text.trim(),
                'local_account_number': accCtrl.text.trim(),
                'saved_bank_accounts': updated,
              }).eq('id', uid);
              if (mounted) {
                setState(() => _saved = updated);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$method Connected!'), backgroundColor: AppColors.emeraldMint));
              }
            },
            child: const Text('Save Account'),
          ),
        ],
      ),
    );
  }

  Future<void> _openWithdrawSheet(String method, Map<String, dynamic> details) async {
    final freeze = BiometricService.checkFreezeError(widget.profile);
    if (freeze != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(freeze), backgroundColor: AppColors.coralRed));
      return;
    }
    final rateInfo = await CurrencyRateService.getLiveRate(widget.country);
    if (!mounted) return;
    final amtCtrl = TextEditingController();
    final curr = rateInfo['currency'] as String;
    final rate = (rateInfo['rate'] as num).toDouble();
    bool sending = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final usdt = double.tryParse(amtCtrl.text.trim()) ?? 0.0;
          final localAmt = usdt * rate;
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Withdraw to $method', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('Available Balance: \$${_availBal.toStringAsFixed(2)} USDT', style: const TextStyle(color: AppColors.emeraldMint, fontSize: 12, fontWeight: FontWeight.bold)),
                Text('${details['title']} • ${details['account']}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 14),
                TextField(
                  controller: amtCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Enter Amount (USDT)', border: OutlineInputBorder()),
                  onChanged: (_) => setSheet(() {}),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppColors.bgNavy, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Rate: 1 USDT = $rate $curr', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      Text('${localAmt.toStringAsFixed(2)} $curr', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.royalGold)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldMint, foregroundColor: AppColors.bgNavy),
                    onPressed: sending ? null : () async {
                      if (usdt <= 0 || usdt > _availBal) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid amount within balance.'), backgroundColor: AppColors.coralRed));
                        return;
                      }
                      final okBio = await BiometricService.authenticate();
                      if (!okBio) return;
                      setSheet(() => sending = true);
                      try {
                        await ApiService.postSigned('/withdrawal/request', {
                          'network': 'LOCAL_${curr.toUpperCase()}',
                          'wallet_address': '$method | ${details['title']} | ${details['account']} (${localAmt.toStringAsFixed(2)} $curr)',
                          'gross_amount': usdt,
                          'source': 'deposit',
                        });
                        if (ctx.mounted) Navigator.pop(ctx);
                        await _refreshBalance();
                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Payout of ${localAmt.toStringAsFixed(2)} $curr Submitted!'), backgroundColor: AppColors.emeraldMint));
                      } catch (e) {
                        if (ctx.mounted) setSheet(() => sending = false);
                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'.replaceAll('Exception: ', '')), backgroundColor: AppColors.coralRed));
                      }
                    },
                    child: Text(sending ? 'Processing Payout...' : 'Confirm Bank Withdrawal', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openBankHistoryDialog() async {
    final all = await ApiService.fetchTable('withdrawals');
    final bankRows = all.where((w) => '${w['network']}'.toUpperCase().startsWith('LOCAL_')).toList();
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text('Banks & Wallets Payout History', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          height: 340,
          child: bankRows.isEmpty
              ? const Center(child: Text('No bank or wallet withdrawals yet.', style: TextStyle(color: AppColors.textSecondary)))
              : ListView.builder(
                  itemCount: bankRows.length,
                  itemBuilder: (_, i) {
                    final w = bankRows[i];
                    final st = '${w['status'] ?? 'pending'}'.toUpperCase();
                    final col = st == 'PAID' ? AppColors.emeraldMint : (st == 'REJECTED' ? AppColors.coralRed : AppColors.royalGold);
return Card(
color: AppColors.bgNavy,
child: ListTile(
title: Text('\$${w['gross_amount']} USDT', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
subtitle: Text('${w['wallet_address']}', style: const TextStyle(fontSize: 11)),
trailing: Text(st, style: TextStyle(color: col, fontWeight: FontWeight.bold, fontSize: 11)),
),
);
},
),
),
actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
),
);
}
Widget _methodTile(Map<String, String> item) {
final name = item['name']!;
final saved = _saved[name] is Map ? Map<String, dynamic>.from(_saved[name]) : null;
final connected = saved != null && '${saved['account']}'.isNotEmpty;
return Container(
margin: const EdgeInsets.only(bottom: 12),
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(
gradient: const LinearGradient(colors: [Color(0xFF162136), Color(0xFF101827)]),
borderRadius: BorderRadius.circular(16),
border: Border.all(color: connected ? AppColors.emeraldMint.withValues(alpha: 0.55) : AppColors.cardBorder),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
children: [
Container(
padding: const EdgeInsets.all(10),
decoration: BoxDecoration(color: AppColors.royalGold.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
child: const Icon(Icons.account_balance_wallet, color: AppColors.royalGold, size: 22),
),
const SizedBox(width: 12),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
const SizedBox(height: 2),
Text(connected ? '${saved['title']} • ${saved['account']}' : item['type']!, style: TextStyle(fontSize: 12, color: connected ? AppColors.emeraldMint : AppColors.textSecondary)),
],
),
),
OutlinedButton(
style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.royalGold), foregroundColor: AppColors.royalGold, padding: const EdgeInsets.symmetric(horizontal: 12)),
onPressed: () => _openConnectDialog(name),
child: Text(connected ? 'Edit' : 'Connect', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
),
],
),
if (connected) ...[
const SizedBox(height: 12),
SizedBox(
width: double.infinity,
height: 42,
child: ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldMint, foregroundColor: AppColors.bgNavy),
onPressed: () => _openWithdrawSheet(name, saved),
icon: const Icon(Icons.send_to_mobile, size: 18),
label: Text('Withdraw Now to $name', style: const TextStyle(fontWeight: FontWeight.bold)),
),
),
],
],
),
);
}
@override
Widget build(BuildContext context) {
final isPk = widget.country == 'Pakistan';
return Scaffold(
appBar: AppBar(
backgroundColor: AppColors.cardDark,
title: const Text('Banks & Digital Wallets'),
actions: [
TextButton.icon(
onPressed: _openBankHistoryDialog,
icon: const Icon(Icons.history, color: AppColors.royalGold, size: 18),
label: const Text('History', style: TextStyle(color: AppColors.royalGold, fontWeight: FontWeight.bold)),
),
],
),
body: ListView(
padding: const EdgeInsets.all(16),
children: [
if (isPk) ...[
const Text('Digital Wallets', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.royalGold)),
const SizedBox(height: 10),
...BanksData.digitalWallets.map(_methodTile),
const SizedBox(height: 8),
OutlinedButton.icon(
style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), side: const BorderSide(color: AppColors.royalGold)),
onPressed: () => setState(() => _showBanks = !_showBanks),
icon: Icon(_showBanks ? Icons.keyboard_arrow_up : Icons.account_balance, color: AppColors.royalGold),
label: Text(_showBanks ? 'Hide Commercial Banks' : 'Select Commercial Banks', style: const TextStyle(color: AppColors.royalGold, fontWeight: FontWeight.bold)),
),
if (_showBanks) ...[
const SizedBox(height: 12),
TextField(
decoration: const InputDecoration(hintText: 'Search bank (Meezan, HBL, UBL...)', prefixIcon: Icon(Icons.search, color: AppColors.emeraldMint), isDense: true, border: OutlineInputBorder()),
onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
),
const SizedBox(height: 12),
...BanksData.commercialBanks.where((b) => b['name']!.toLowerCase().contains(_search)).map(_methodTile),
],
] else ...[
_methodTile({'name': '${widget.country} Local Bank Account', 'type': 'Local IBAN / Wire Transfer'}),
_methodTile({'name': 'Binance Pay / Global UID', 'type': 'Instant USDT Rail'}),
],
],
),
);
}
}

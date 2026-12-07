import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_colors.dart';
import '../../services/auth_service.dart';

class BanksWalletsScreen extends StatefulWidget {
  final String country;
  final Map<String, dynamic>? profile;
  const BanksWalletsScreen({super.key, required this.country, required this.profile});

  @override
  State<BanksWalletsScreen> createState() => _BanksWalletsScreenState();
}

class _BanksWalletsScreenState extends State<BanksWalletsScreen> {
  Map<String, dynamic> _savedAccounts = {};
  List<Map<String, dynamic>> _payoutHistory = [];
  double _usdtRate = 278.5;
  String _currencyCode = 'PKR';

  @override
  void initState() {
    super.initState();
    _initData();
  }

  String _codeForCountry(String c) {
    final l = c.toLowerCase();
    if (l.contains('uae') || l.contains('emirates')) return 'AED';
    if (l.contains('saudi')) return 'SAR';
    if (l.contains('uk') || l.contains('kingdom')) return 'GBP';
    if (l.contains('qatar')) return 'QAR';
    if (l.contains('turkey')) return 'TRY';
    if (l.contains('india')) return 'INR';
    if (l.contains('bangladesh')) return 'BDT';
    return 'PKR';
  }

  List<String> _walletsFor(String c) {
    final l = c.toLowerCase();
    if (l.contains('pakistan')) return ['JazzCash', 'EasyPaisa', 'SadaPay', 'NayaPay'];
    if (l.contains('uae') || l.contains('emirates')) return ['PayBy', 'e& money', 'Apple Pay UAE'];
    if (l.contains('saudi')) return ['STC Pay', 'UrPay', 'AlinmaPay'];
    return ['Wise Wallet', 'Revolut', 'PayPal Payout'];
  }

  List<String> _banksFor(String c) {
    final l = c.toLowerCase();
    if (l.contains('pakistan')) return ['Meezan Bank', 'HBL (Habib Bank)', 'UBL', 'Bank Alfalah', 'MCB Bank', 'Allied Bank', 'Faysal Bank'];
    if (l.contains('uae') || l.contains('emirates')) return ['Emirates NBD', 'First Abu Dhabi Bank', 'Mashreq Bank', 'ADCB'];
    if (l.contains('saudi')) return ['Al Rajhi Bank', 'SNB (Saudi National)', 'Riyad Bank', 'Alinma Bank'];
    return ['HSBC International', 'Barclays Bank', 'Standard Chartered', 'Citibank'];
  }

  Future<void> _initData() async {
    final raw = widget.profile?['saved_payout_accounts'];
    if (raw is Map) _savedAccounts = Map<String, dynamic>.from(raw);
    final code = _codeForCountry(widget.country);
    double rate = code == 'PKR' ? 278.5 : (code == 'AED' ? 3.67 : (code == 'SAR' ? 3.75 : (code == 'GBP' ? 0.79 : 1.0)));
    try {
      final res = await http.get(Uri.parse('https://coingecko.com{code.toLowerCase()}')).timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final fetched = double.tryParse('${data['tether']?[code.toLowerCase()] ?? 0}') ?? 0.0;
        if (fetched > 0) rate = fetched;
      }
    } catch (_) {}
    if (mounted) setState(() { _currencyCode = code; _usdtRate = rate; });
    await _loadHistory();
  }

  Future<void> _loadHistory() async {
    final user = Supabase.instance.client.auth.currentUser ?? AuthService.currentUser;
    if (user == null) return;
    try {
      final uid = '${widget.profile?['id'] ?? user.id}';
      final res = await Supabase.instance.client.from('withdrawals').select().or('user_id.eq.${user.id},user_id.eq.$uid').order('created_at', ascending: false).limit(40);
      if (mounted) setState(() => _payoutHistory = List<Map<String, dynamic>>.from(res));
    } catch (_) {}
  }

  Color _brandColor(String name) {
    final l = name.toLowerCase();
    if (l.contains('jazz')) return const Color(0xFFE53935);
    if (l.contains('easy')) return const Color(0xFF00C853);
    if (l.contains('sada')) return const Color(0xFF26A69A);
    if (l.contains('naya')) return const Color(0xFFFF7043);
    if (l.contains('meezan')) return const Color(0xFF7E57C2);
    if (l.contains('hbl')) return const Color(0xFF00897B);
    if (l.contains('ubl')) return const Color(0xFF1E88E5);
    return AppColors.royalGold;
  }

  Widget _brandLogo(String name) {
    final col = _brandColor(name);
    final initials = name.trim().split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join().toUpperCase();
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: col.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(12), border: Border.all(color: col.withValues(alpha: 0.55))),
      child: Text(initials, style: TextStyle(fontWeight: FontWeight.w900, color: col, fontSize: 15)),
    );
  }

  Future<void> _persistAccounts() async {
    final user = Supabase.instance.client.auth.currentUser ?? AuthService.currentUser;
    if (user == null) return;
    final uid = '${widget.profile?['id'] ?? user.id}';
    await Supabase.instance.client.from('users').update({'saved_payout_accounts': _savedAccounts}).eq('id', uid);
  }
  void _openAccountSheet(String provider) {
    final existing = _savedAccounts[provider] is Map ? Map<String, dynamic>.from(_savedAccounts[provider]) : null;
    final nameCtrl = TextEditingController(text: '${existing?['title'] ?? ''}');
    final accCtrl = TextEditingController(text: '${existing?['account'] ?? ''}');
    final ibanCtrl = TextEditingController(text: '${existing?['iban'] ?? ''}');
    final amtCtrl = TextEditingController();
    String? bannerMsg;
    bool bannerError = false;
    bool busy = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (bannerMsg != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: (bannerError ? AppColors.coralRed : AppColors.emeraldMint).withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: bannerError ? AppColors.coralRed : AppColors.emeraldMint),
                    ),
                    child: Text(bannerMsg!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: bannerError ? AppColors.coralRed : AppColors.emeraldMint)),
                  ),
                Row(
                  children: [
                    _brandLogo(provider),
                    const SizedBox(width: 12),
                    Expanded(child: Text(provider, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                    if (existing != null)
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.coralRed),
                        onPressed: () async {
                          _savedAccounts.remove(provider);
                          await _persistAccounts();
                          if (mounted) setState(() {});
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Account Holder Full Name', border: OutlineInputBorder(), isDense: true)),
                const SizedBox(height: 10),
                TextField(controller: accCtrl, decoration: const InputDecoration(labelText: 'Account / Mobile Number', border: OutlineInputBorder(), isDense: true)),
                const SizedBox(height: 10),
                TextField(controller: ibanCtrl, decoration: const InputDecoration(labelText: 'IBAN Number (Optional)', border: OutlineInputBorder(), isDense: true)),
                const SizedBox(height: 12),
                TextField(
                  controller: amtCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: 'Withdraw USDT (1 USDT = ${_usdtRate.toStringAsFixed(2)} $_currencyCode)', border: const OutlineInputBorder(), isDense: true),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel'))),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.royalGold, foregroundColor: AppColors.bgNavy),
                        onPressed: busy ? null : () async {
                          if (nameCtrl.text.trim().isEmpty || accCtrl.text.trim().isEmpty) {
                            setSheet(() { bannerError = true; bannerMsg = 'Please enter Full Name and Account Number.'; });
                            return;
                          }
                          setSheet(() => busy = true);
                          _savedAccounts[provider] = {'title': nameCtrl.text.trim(), 'account': accCtrl.text.trim(), 'iban': ibanCtrl.text.trim()};
                          await _persistAccounts();
                          if (mounted) setState(() {});
                          setSheet(() { busy = false; bannerError = false; bannerMsg = '$provider account saved successfully!'; });
                        },
                        child: const Text('Save Account', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldMint, foregroundColor: AppColors.bgNavy),
                        onPressed: busy ? null : () async {
                          final amt = double.tryParse(amtCtrl.text.trim()) ?? 0.0;
                          if (nameCtrl.text.trim().isEmpty || accCtrl.text.trim().isEmpty) {
                            setSheet(() { bannerError = true; bannerMsg = 'Enter Name & Account Number first.'; });
                            return;
                          }
                          if (amt < 20) {
                            setSheet(() { bannerError = true; bannerMsg = 'Minimum withdrawal is \$20 USDT.'; });
                            return;
                          }
                          final user = Supabase.instance.client.auth.currentUser ?? AuthService.currentUser;
                          if (user == null) return;
                          setSheet(() { busy = true; bannerMsg = null; });
                          try {
                            final uid = '${widget.profile?['id'] ?? user.id}';
                            final row = await Supabase.instance.client.from('users').select('deposit_balance').eq('id', uid).single();
                            final bal = double.tryParse('${row['deposit_balance'] ?? 0}') ?? 0.0;
                            if (bal < amt) {
                              setSheet(() { busy = false; bannerError = true; bannerMsg = 'Insufficient balance (\$${bal.toStringAsFixed(2)}).'; });
                              return;
                            }
                            _savedAccounts[provider] = {'title': nameCtrl.text.trim(), 'account': accCtrl.text.trim(), 'iban': ibanCtrl.text.trim()};
                            await _persistAccounts();
                            await Supabase.instance.client.from('users').update({'deposit_balance': bal - amt}).eq('id', uid);
                            await Supabase.instance.client.from('withdrawals').insert({
                              'user_id': uid,
                              'network': '$provider ($_currencyCode)',
                              'gross_amount': amt,
                              'wallet_address': '${nameCtrl.text.trim()} • ${accCtrl.text.trim()}',
                              'status': 'pending',
                              'created_at': DateTime.now().toUtc().toIso8601String(),
                            });
                            await _loadHistory();
                            setSheet(() { busy = false; bannerError = false; bannerMsg = 'Withdraw of \$${amt.toStringAsFixed(2)} (${(amt * _usdtRate).toStringAsFixed(0)} $_currencyCode) submitted!'; });
                          } catch (e) {
                            setSheet(() { busy = false; bannerError = true; bannerMsg = 'Withdraw error: $e'; });
                          }
                        },
                        child: const Text('Withdraw', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  void _openHistoryModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardDark,
      builder: (_) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Banks & Wallets Payout History', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          if (_payoutHistory.isEmpty)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No payout records found yet.')))
          else
            ..._payoutHistory.map((w) {
              final dt = DateTime.tryParse('${w['created_at'] ?? ''}')?.toLocal();
              final dateStr = dt == null ? '' : DateFormat('dd MMM yyyy • hh:mm a').format(dt);
              return Card(
                color: AppColors.bgNavy,
                child: ListTile(
                  title: Text('\$${w['gross_amount']} USDT • ${w['network'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('$dateStr\n${w['wallet_address'] ?? ''}', style: const TextStyle(fontSize: 11)),
                  isThreeLine: true,
                  trailing: Text('${w['status'] ?? 'pending'}'.toUpperCase(), style: const TextStyle(color: AppColors.royalGold, fontWeight: FontWeight.bold, fontSize: 11)),
                ),
              );
            }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wallets = _walletsFor(widget.country);
    final banks = _banksFor(widget.country);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.cardDark,
        title: const Text('Banks & Digital Wallets'),
        actions: [
          TextButton.icon(
            onPressed: _openHistoryModal,
            icon: const Icon(Icons.history, color: AppColors.emeraldMint, size: 18),
            label: const Text('History', style: TextStyle(color: AppColors.emeraldMint, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Digital Wallets', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.emeraldMint)),
          const SizedBox(height: 8),
          ...wallets.map((w) {
            final saved = _savedAccounts[w] != null;
            return Card(
              child: ListTile(
                leading: _brandLogo(w),
                title: Text(w, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(saved ? '${_savedAccounts[w]['title']} • ${_savedAccounts[w]['account']}' : 'Tap to add details or withdraw', style: const TextStyle(fontSize: 11.5)),
                trailing: Icon(saved ? Icons.edit_outlined : Icons.chevron_right, color: saved ? AppColors.emeraldMint : Colors.white54),
                onTap: () => _openAccountSheet(w),
              ),
            );
          }),
          const SizedBox(height: 16),
          const Text('Commercial Banks', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.royalGold)),
          const SizedBox(height: 8),
          ...banks.map((b) {
            final saved = _savedAccounts[b] != null;
            return Card(
              child: ListTile(
                leading: _brandLogo(b),
                title: Text(b, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(saved ? '${_savedAccounts[b]['title']} • ${_savedAccounts[b]['account']}' : 'Tap to add bank account or withdraw', style: const TextStyle(fontSize: 11.5)),
                trailing: Icon(saved ? Icons.edit_outlined : Icons.chevron_right, color: saved ? AppColors.royalGold : Colors.white54),
                onTap: () => _openAccountSheet(b),
              ),
            );
          }),
        ],
      ),
    );
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';

class PlansTab extends StatefulWidget {
  const PlansTab({super.key});
  @override
  State<PlansTab> createState() => _PlansTabState();
}

class _PlansTabState extends State<PlansTab> {
  double _walletBalance = 0.0;
  List<Map<String, dynamic>> _activePlans = [];
  Timer? _profitTicker;
  bool _busy = false;
  static const String _curr = '\u0024';

  static const List<Map<String, dynamic>> _vipTiers = [
    {
      'name': 'Silver',
      'badge': 'TIER 01 • SILVER',
      'min': 50.0,
      'max': 900.0,
      'rate': 7.0,
      'boostRate': 7.5,
      'color': Color(0xFF38BDF8),
      'icon': Icons.workspace_premium,
      'packages': [50.0, 100.0, 200.0, 400.0, 500.0, 600.0, 700.0, 800.0, 900.0],
    },
    {
      'name': 'Gold',
      'badge': 'TIER 02 • GOLD',
      'min': 1000.0,
      'max': 1900.0,
      'rate': 7.5,
      'boostRate': 8.0,
      'color': AppColors.royalGold,
      'icon': Icons.diamond_outlined,
      'packages': [1000.0, 1100.0, 1200.0, 1300.0, 1400.0, 1500.0, 1600.0, 1700.0, 1800.0, 1900.0],
    },
    {
      'name': 'Diamond',
      'badge': 'TIER 03 • DIAMOND',
      'min': 2000.0,
      'max': 2900.0,
      'rate': 8.0,
      'boostRate': 8.5,
      'color': AppColors.emeraldMint,
      'icon': Icons.auto_awesome,
      'packages': [2000.0, 2100.0, 2200.0, 2300.0, 2400.0, 2500.0, 2600.0, 2700.0, 2800.0, 2900.0],
    },
    {
      'name': 'Platinum',
      'badge': 'TIER 04 • PLATINUM',
      'min': 3000.0,
      'max': 4000.0,
      'rate': 8.5,
      'boostRate': 9.0,
      'color': Color(0xFFC084FC),
      'icon': Icons.military_tech,
      'packages': [3000.0, 3100.0, 3200.0, 3300.0, 3400.0, 3500.0, 3600.0, 3700.0, 3800.0, 3900.0, 4000.0],
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
    _profitTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _activePlans.isNotEmpty) setState(() {});
    });
  }

  @override
  void dispose() {
    _profitTicker?.cancel();
    super.dispose();
  }
  Future<void> _loadData() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser ?? AuthService.currentUser;
    if (user == null) return;
    try {
      Map<String, dynamic>? prof = await ApiService.fetchUserProfile();
      if (prof == null && user.email != null) {
        final byEmail = await client.from('users').select().eq('email', user.email!).maybeSingle();
        if (byEmail != null) prof = Map<String, dynamic>.from(byEmail);
      }
      final uid = (prof?['id'] ?? user.id).toString();
      final plansRes = await client
          .from('user_plans')
          .select()
          .or('user_id.eq.' + user.id + ',user_id.eq.' + uid)
          .eq('status', 'active')
          .order('created_at', ascending: false);

      if (mounted) {
        setState(() {
          _walletBalance = double.tryParse((prof?['deposit_balance'] ?? 0).toString()) ?? 0.0;
          _activePlans = List<Map<String, dynamic>>.from(plansRes);
        });
      }
    } catch (_) {}
  }

  int _elapsedDays(Map<String, dynamic> p) {
    final created = DateTime.tryParse((p['created_at'] ?? '').toString())?.toUtc();
    if (created == null) return 1;
    return (DateTime.now().toUtc().difference(created).inDays + 1).clamp(1, 30);
  }

  double _effectiveRate(Map<String, dynamic> p) {
    double raw = double.tryParse((p['daily_rate'] ?? 7.0).toString()) ?? 7.0;
    if (raw >= 1.0) raw = raw / 100.0;
    return raw + (_elapsedDays(p) > 15 ? 0.005 : 0.0);
  }

  double _liveAccruedProfit(Map<String, dynamic> p) {
    final amt = double.tryParse((p['principal'] ?? p['amount'] ?? 0).toString()) ?? 0.0;
    final rate = _effectiveRate(p);
    final refIso = (p['last_claim_at'] ?? p['last_payout_at'] ?? p['created_at'] ?? '').toString();
    final start = DateTime.tryParse(refIso)?.toUtc() ?? DateTime.now().toUtc();
    final elapsedSec = DateTime.now().toUtc().difference(start).inMilliseconds / 1000.0;
    final paid = double.tryParse((p['total_profit_paid'] ?? p['profit_pocket'] ?? 0).toString()) ?? 0.0;
    return paid + (amt * rate * (elapsedSec.clamp(0, 86400 * 30) / 86400.0));
  }
  void _openTierPackages(Map<String, dynamic> tier) {
    final name = tier['name'].toString();
    final Color accent = tier['color'] as Color;
    final double rate = tier['rate'] as double;
    final double boostRate = tier['boostRate'] as double;
    final List<double> pkgs = List<double>.from(tier['packages']);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgNavy,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.90,
        minChildSize: 0.50,
        builder: (_, scrollCtrl) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
          child: Column(
            children: [
              Container(width: 44, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4))),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(name + ' VIP Packages', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: accent)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: accent.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(10)),
                    child: Text('Wallet: ' + _curr + _walletBalance.toStringAsFixed(2), style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('30-Day Term • +0.5% Principal Boost After Day 15 • Anytime Cancel', style: TextStyle(fontSize: 11.5, color: Colors.white70)),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  controller: scrollCtrl,
                  itemCount: pkgs.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.12),
                  itemBuilder: (_, idx) {
                    final amt = pkgs[idx];
                    final d1 = amt * (rate / 100.0);
                    final weekly = d1 * 7.0;
                    final monthly = d1 * 30.0;
                    return InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        Navigator.pop(ctx);
                        _openRulesAndAgreement(tier, amt, rate, boostRate);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [AppColors.cardDark, accent.withValues(alpha: 0.10)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: accent.withValues(alpha: 0.50)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_curr + amt.toStringAsFixed(0), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: accent)),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Per Day: +' + _curr + d1.toStringAsFixed(2), style: const TextStyle(fontSize: 11.5, color: Colors.white, fontWeight: FontWeight.w700)),
                                Text('Weekly: +' + _curr + weekly.toStringAsFixed(2), style: const TextStyle(fontSize: 11, color: Colors.white70)),
                                Text('Monthly: +' + _curr + monthly.toStringAsFixed(2), style: TextStyle(fontSize: 11, color: accent, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 7),
                              decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(10)),
                              alignment: Alignment.center,
                              child: const Text('Select Plan', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 12)),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  void _openRulesAndAgreement(Map<String, dynamic> tier, double amount, double rate, double boostRate) {
    final name = tier['name'].toString();
    final Color accent = tier['color'] as Color;
    final double d1 = amount * (rate / 100.0);
    final double d2 = amount * (boostRate / 100.0);
    final double perSec = d1 / 86400.0;
    bool agreed = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgNavy,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 44, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4)))),
                const SizedBox(height: 14),
                Text(name + ' Plan Rules & Terms', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: accent)),
                const SizedBox(height: 4),
                Text('Allocation: ' + _curr + amount.toStringAsFixed(2) + ' USDT • Duration: 30 Days', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.cardDark, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.cardBorder)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ruleRow('1. Live Per-Second Yield:', '+' + _curr + perSec.toStringAsFixed(6) + '/sec (+' + _curr + d1.toStringAsFixed(2) + ' per day for Days 1–15).'),
                      const SizedBox(height: 8),
                      _ruleRow('2. 15-Day Principal Boost:', 'After Day 15, daily yield increases by +0.5% (+' + _curr + d2.toStringAsFixed(2) + ' per day) strictly on your original ' + _curr + amount.toStringAsFixed(0) + ' principal.'),
                      const SizedBox(height: 8),
                      _ruleRow('3. 30-Day Auto Maturity:', 'Completes on Day 30 and returns 100% of your original ' + _curr + amount.toStringAsFixed(0) + ' principal to Available Wallet (0% fee).'),
                      const SizedBox(height: 8),
                      _ruleRow('4. Anytime Cancel:', 'Cancel at any time before Day 30 (5% early exit fee; 95% principal returned immediately).'),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () => setSheet(() => agreed = !agreed),
                  child: Row(
                    children: [
                       Future<void> _activatePlan(String tierName, double amount, double rate) async {
    if (_walletBalance < amount) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Insufficient Available Wallet balance. Please deposit first.')));
      return;
    }
    setState(() => _busy = true);
    try {
      final token = Supabase.instance.client.auth.currentSession?.accessToken ?? '';
      final url = Uri.parse('https://' 'aurex-backend.abralmodon1' '.workers.dev/plan/activate');
      final res = await http.post(
        url,
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token},
        body: jsonEncode({'tier': tierName, 'principal': amount, 'daily_rate': rate}),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode != 200 || data['ok'] != true) {
        throw Exception(data['error'] ?? 'Failed to activate plan');
      }
      await _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: AppColors.emeraldMint, content: Text(tierName + ' Plan (' + _curr + amount.toStringAsFixed(0) + ') Activated!', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold))));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancelPlan(Map<String, dynamic> p) async {
    final days = _elapsedDays(p);
    final isMature = days >= 30;
    final principal = double.tryParse((p['principal'] ?? p['amount'] ?? 0).toString()) ?? 0.0;
    final refund = isMature ? principal : principal * 0.95;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text('Cancel Active Plan?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text(isMature
            ? '30-Day term complete! 100% principal (' + _curr + refund.toStringAsFixed(2) + ') will be returned with 0% fee.'
            : 'Early exit before Day 30 incurs a 5% fee. ' + _curr + refund.toStringAsFixed(2) + ' USDT will be refunded immediately to your Available Wallet.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep Plan')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white), onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirm Cancel')),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _busy = true);
    try {
      final token = Supabase.instance.client.auth.currentSession?.accessToken ?? '';
      final url = Uri.parse('https://' 'aurex-backend.abralmodon1' '.workers.dev/plan/cancel');
      final res = await http.post(
        url,
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token},
        body: jsonEncode({'plan_id': p['id'], 'normal_cancel': isMature}),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode != 200 || data['ok'] != true) {
        throw Exception(data['error'] ?? 'Failed to cancel plan');
      }
      await _loadData();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Plan cancelled. ' + _curr + refund.toStringAsFixed(2) + ' refunded to wallet.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
    final days = _elapsedDays(p);
    final isMature = days >= 30;
    final principal = double.tryParse((p['principal'] ?? p['amount'] ?? 0).toString()) ?? 0.0;
    final refund = isMature ? principal : principal * 0.95;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text('Cancel Active Plan?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text(isMature
            ? '30-Day term complete! 100% principal (' + _curr + refund.toStringAsFixed(2) + ') will be returned with 0% fee.'
            : 'Early exit before Day 30 incurs a 5% fee. ' + _curr + refund.toStringAsFixed(2) + ' USDT will be refunded immediately to your Available Wallet.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep Plan')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white), onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirm Cancel')),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _busy = true);
    try {
      await ApiService.post('/plan/cancel', {'plan_id': p['id'], 'normal_cancel': isMature});
      await _loadData();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Plan cancelled. ' + _curr + refund.toStringAsFixed(2) + ' refunded to wallet.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.emeraldMint,
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('VIP Investment Plans', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(color: AppColors.emeraldMint.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(12)),
                child: Text('Wallet: ' + _curr + _walletBalance.toStringAsFixed(2), style: const TextStyle(color: AppColors.emeraldMint, fontWeight: FontWeight.bold, fontSize: 12.5)),
              ),
            ],
          ),
          const SizedBox(height: 5),
          const Text('30-Day Term • Live Per-Second Yield • +0.5% Principal Boost After Day 15', style: TextStyle(fontSize: 11.5, color: AppColors.royalGold, fontWeight: FontWeight.w600)),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _vipTiers.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.80,
            ),
            itemBuilder: (_, i) {
              final tier = _vipTiers[i];
              final name = tier['name'].toString();
              final badge = tier['badge'].toString();
              final double minA = tier['min'] as double;
              final double maxA = tier['max'] as double;
              final double rate = tier['rate'] as double;
              final Color accent = tier['color'] as Color;
              final IconData icon = tier['icon'] as IconData;
              final minDaily = minA * (rate / 100.0);
              final maxDaily = maxA * (rate / 100.0);

              return InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _openTierPackages(tier),
                child: Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.cardDark, accent.withValues(alpha: 0.14)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: accent.withValues(alpha: 0.55), width: 1.3),
                    boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.12), blurRadius: 12, offset: const Offset(0, 5))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(color: accent.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(7)),
                            child: Text(badge, style: TextStyle(color: accent, fontSize: 8.5, fontWeight: FontWeight.w900)),
                          ),
                          Icon(icon, color: accent, size: 20),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 3),
                          Text(_curr + minA.toStringAsFixed(0) + ' – ' + _curr + maxA.toStringAsFixed(0), style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: accent)),
                          const SizedBox(height: 5),
                          Text('Per Day: ' + _curr + minDaily.toStringAsFixed(2) + ' – ' + _curr + maxDaily.toStringAsFixed(2), style: const TextStyle(fontSize: 10.5, color: Colors.white70)),
                        ],
                      ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(10)),
                        alignment: Alignment.center,
                        child: Text('Open ' + name + '  →', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 12)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          if (_activePlans.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('Active Plans • Live Per-Second Counter', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            ..._activePlans.map((p) {
              final effPct = (_effectiveRate(p) * 100).toStringAsFixed(1);
              final liveEarn = _liveAccruedProfit(p);
              final days = _elapsedDays(p);
              final amt = double.tryParse((p['principal'] ?? p['amount'] ?? 0).toString()) ?? 0.0;
              final perSec = (amt * _effectiveRate(p)) / 86400.0;

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.cardDark, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.emeraldMint.withValues(alpha: 0.45))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text((p['tier'] ?? p['plan_tier'] ?? 'VIP').toString() + ' • ' + _curr + amt.toStringAsFixed(0) + ' USDT', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)), Text('+' + _curr + liveEarn.toStringAsFixed(6), style: const TextStyle(color: AppColors.emeraldMint, fontWeight: FontWeight.w900, fontSize: 15))]),
                    const SizedBox(height: 6),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('Day ' + days.toString() + '/30 • Rate: ' + effPct + '% (+' + _curr + perSec.toStringAsFixed(6) + '/s)', style: const TextStyle(fontSize: 11.5, color: AppColors.royalGold)),
                      SizedBox(height: 30, child: OutlinedButton(style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent, side: const BorderSide(color: Colors.redAccent), padding: const EdgeInsets.symmetric(horizontal: 10)), onPressed: _busy ? null : () => _cancelPlan(p), child: const Text('Cancel Plan', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)))),
                    ]),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

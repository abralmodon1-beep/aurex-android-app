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
      'badge': 'SILVER VIP TIER',
      'min': 50.0,
      'max': 1000.0,
      'rate': 7.0,
      'boostRate': 8.0,
      'color': Color(0xFF38BDF8),
      'icon': Icons.workspace_premium,
      'packages': [50.0, 100.0, 250.0, 500.0, 750.0, 1000.0],
    },
    {
      'name': 'Gold',
      'badge': 'GOLD ELITE TIER',
      'min': 1100.0,
      'max': 2000.0,
      'rate': 8.0,
      'boostRate': 9.0,
      'color': AppColors.royalGold,
      'icon': Icons.diamond_outlined,
      'packages': [1100.0, 1300.0, 1500.0, 1700.0, 1900.0, 2000.0],
    },
    {
      'name': 'Diamond',
      'badge': 'DIAMOND INSTITUTIONAL',
      'min': 2100.0,
      'max': 3500.0,
      'rate': 9.0,
      'boostRate': 10.0,
      'color': AppColors.emeraldMint,
      'icon': Icons.auto_awesome,
      'packages': [2100.0, 2400.0, 2700.0, 3000.0, 3250.0, 3500.0],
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
    return raw + (_elapsedDays(p) > 15 ? 0.01 : 0.0);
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
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 44, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4))),
              const SizedBox(height: 14),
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
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Days 1–15: ' + rate.toStringAsFixed(0) + '%/day • Days 16–30: ' + boostRate.toStringAsFixed(0) + '%/day • 30-Day Term', style: const TextStyle(fontSize: 11.5, color: Colors.white70)),
              ),
              const SizedBox(height: 14),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: pkgs.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.25),
                itemBuilder: (_, idx) {
                  final amt = pkgs[idx];
                  final d1 = amt * (rate / 100.0);
                  final d2 = amt * (boostRate / 100.0);
                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.pop(ctx);
                      _openRulesAndAgreement(tier, amt);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppColors.cardDark, borderRadius: BorderRadius.circular(16), border: Border.all(color: accent.withValues(alpha: 0.45))),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(_curr + amt.toStringAsFixed(0), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                              Text(rate.toStringAsFixed(0) + '%/d', style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 12)),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('D1–15: +' + _curr + d1.toStringAsFixed(2) + '/day', style: const TextStyle(fontSize: 11, color: Colors.white70)),
                              Text('D16–30: +' + _curr + d2.toStringAsFixed(2) + '/day', style: TextStyle(fontSize: 11, color: accent, fontWeight: FontWeight.w600)),
                            ],
                          ),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(9)),
                            alignment: Alignment.center,
                            child: const Text('Review & Buy', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
  void _openRulesAndAgreement(Map<String, dynamic> tier, double amount) {
    final name = tier['name'].toString();
    final Color accent = tier['color'] as Color;
    final double rate = tier['rate'] as double;
    final double boostRate = tier['boostRate'] as double;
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
                      _ruleRow('1. Live Per-Second Yield:', '+' + _curr + perSec.toStringAsFixed(6) + '/sec (+' + _curr + d1.toStringAsFixed(2) + '/day for Days 1–15).'),
                      const SizedBox(height: 8),
                      _ruleRow('2. 15-Day Principal Boost:', 'After Day 15, daily rate increases by +1% (' + boostRate.toStringAsFixed(0) + '%/day = +' + _curr + d2.toStringAsFixed(2) + '/day) strictly on your original ' + _curr + amount.toStringAsFixed(0) + ' principal.'),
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
                      Checkbox(value: agreed, activeColor: accent, checkColor: Colors.black, onChanged: (v) => setSheet(() => agreed = v == true)),
                      const Expanded(child: Text('I Agree to the 30-day plan rules, principal-only yield calculation, and early exit policy.', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: agreed ? accent : Colors.white12, foregroundColor: agreed ? Colors.black : Colors.white38, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    onPressed: (!agreed || _busy) ? null : () async { Navigator.pop(ctx); await _activatePlan(name, amount, rate); },
                    child: Text(agreed ? 'Confirm & Activate ' + _curr + amount.toStringAsFixed(0) + ' Plan' : 'Select "I Agree" to Continue', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

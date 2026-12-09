import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import 'plans_list_data.dart';
import 'tier_allocations_screen.dart';

class PlansTab extends StatefulWidget {
  const PlansTab({super.key});
  @override
  State<PlansTab> createState() => _PlansTabState();
}

class _PlansTabState extends State<PlansTab> {
  double _walletBalance = 0.0;
  List<Map<String, dynamic>> _activePlans = [];
  Timer? _profitTicker;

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
      final uid = '${prof?['id'] ?? user.id}';
      final plansRes = await client
          .from('user_plans')
          .select()
          .or('user_id.eq.${user.id},user_id.eq.$uid')
          .eq('status', 'active')
          .order('created_at', ascending: false);

      if (mounted) {
        setState(() {
          _walletBalance = double.tryParse('${prof?['deposit_balance'] ?? 0}') ?? 0.0;
          _activePlans = List<Map<String, dynamic>>.from(plansRes);
        });
      }
    } catch (_) {}
  }

  double _effectiveRate(Map<String, dynamic> p) {
    double raw = double.tryParse('${p['daily_rate'] ?? 0.03}') ?? 0.03;
    if (raw >= 1.0) raw = raw / 100.0;
    final created = DateTime.tryParse('${p['created_at'] ?? ''}')?.toUtc();
    final days = created == null ? 1 : (DateTime.now().toUtc().difference(created).inDays + 1);
    final streakBonus = days >= 15 ? 0.02 : (days >= 7 ? 0.01 : 0.0);
    return raw + streakBonus;
  }

  double _liveAccruedProfit(Map<String, dynamic> p) {
    final amt = double.tryParse('${p['amount'] ?? p['principal'] ?? 0}') ?? 0.0;
    final rate = _effectiveRate(p);
    final refIso = '${p['last_claim_at'] ?? p['last_payout_at'] ?? p['created_at'] ?? ''}';
    final start = DateTime.tryParse(refIso)?.toUtc() ?? DateTime.now().toUtc();
    final elapsedSec = DateTime.now().toUtc().difference(start).inMilliseconds / 1000.0;
    final paid = double.tryParse('${p['total_profit_paid'] ?? p['profit_pocket'] ?? 0}') ?? 0.0;
    return paid + (amt * rate * (elapsedSec.clamp(0, 86400 * 30) / 86400.0));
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
              const Text('Institutional Vault Plans', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: AppColors.emeraldMint.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(12)),
                child: Text('Wallet: \$${_walletBalance.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.emeraldMint, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text('Base 3%–6% Daily • +1% at Day 7 • +2% at Day 15 • Monthly Cycle.', style: TextStyle(fontSize: 11.5, color: AppColors.royalGold, fontWeight: FontWeight.w600)),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: PlansListData.tiers.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.86,
            ),
            itemBuilder: (_, i) {
              final tier = PlansListData.tiers[i];
              final name = '${tier['name']}';
              final badge = '${tier['badge'] ?? 'VAULT'}';
              final range = '${tier['range']}';
              final roi = '${tier['roi'] ?? tier['rateLabel']}';
              final ref = '${tier['referral'] ?? tier['ref']}';
              final Color accent = (tier['color'] is Color)
                  ? tier['color'] as Color
                  : (name.toLowerCase().contains('diamond') || name.toLowerCase().contains('gold') ? AppColors.royalGold : AppColors.emeraldMint);

              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () async {
                  await Navigator.push(context, MaterialPageRoute(builder: (_) => TierAllocationsScreen(tier: tier, walletBalance: _walletBalance, onPurchased: _loadData)));
                  _loadData();
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cardDark,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: accent.withValues(alpha: 0.45)),
                    boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: accent.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(8)),
                        child: Text(badge, style: TextStyle(color: accent, fontSize: 9, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 4),
                          Text(roi, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: accent)),
                          const SizedBox(height: 3),
                          Text(range, style: const TextStyle(fontSize: 11.5, color: Colors.white70)),
                          Text(ref, style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                        ],
                      ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(10)),
                        alignment: Alignment.center,
                        child: const Text('Select Vault', style: TextStyle(color: AppColors.bgNavy, fontWeight: FontWeight.bold, fontSize: 12.5)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          if (_activePlans.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('Your Active Running Vaults (Live Profit)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ..._activePlans.map((p) {
              final effPct = (_effectiveRate(p) * 100).toStringAsFixed(1);
              final liveEarn = _liveAccruedProfit(p);
              return Card(
                color: AppColors.cardDark,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: AppColors.emeraldMint.withValues(alpha: 0.35))),
                child: ListTile(
                  leading: const Icon(Icons.lock_clock, color: AppColors.emeraldMint),
                  title: Text('${p['plan_tier'] ?? p['tier'] ?? 'Vault'} • \$${p['amount'] ?? p['principal']} USDT', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Effective Rate: $effPct% / day • LIVE', style: const TextStyle(fontSize: 11, color: AppColors.royalGold)),
                  trailing: Text('+\$${liveEarn.toStringAsFixed(5)}', style: const TextStyle(color: AppColors.emeraldMint, fontWeight: FontWeight.w900, fontSize: 13.5)),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

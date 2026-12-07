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

  @override
  void initState() {
    super.initState();
    _loadData();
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
              const Text('Institutional Vault Plans', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.emeraldMint.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Wallet: \$${_walletBalance.toStringAsFixed(2)}',
                  style: const TextStyle(color: AppColors.emeraldMint, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Select any vault tier (\$50 – \$5,000 max allocation) to view contracts & daily ROI.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 14),
          ...PlansListData.tiers.map((tier) {
            final name = '${tier['name']}';
            final range = '${tier['range']}';
            final roi = '${tier['roi']}';
            final ref = '${tier['referral']}';
            final isVip = name.toLowerCase().contains('diamond') || name.toLowerCase().contains('gold');
            final accent = isVip ? AppColors.royalGold : AppColors.emeraldMint;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: accent.withValues(alpha: 0.4)),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TierAllocationsScreen(
                        tier: tier,
                        walletBalance: _walletBalance,
                        onPurchased: _loadData,
                      ),
                    ),
                  );
                  _loadData();
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: accent.withValues(alpha: 0.16),
                        child: Icon(Icons.account_balance, color: accent),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 3),
                            Text('Range: $range • Ref Bonus: $ref',
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(roi, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: accent)),
                          const SizedBox(height: 4),
                          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white54),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          if (_activePlans.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text('Your Active Running Vaults', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ..._activePlans.map((p) => Card(
                  color: AppColors.cardDark,
                  child: ListTile(
                    leading: const Icon(Icons.lock_clock, color: AppColors.emeraldMint),
                    title: Text('${p['plan_tier'] ?? p['tier'] ?? 'Vault'} • \$${p['amount'] ?? p['principal']} USDT',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Daily Rate: ${((double.tryParse('${p['daily_rate'] ?? 0.03}') ?? 0.03) * 100).toStringAsFixed(1)}% • Status: ACTIVE',
                        style: const TextStyle(fontSize: 11, color: AppColors.emeraldMint)),
                  ),
                )),
          ],
        ],
      ),
    );
  }
}

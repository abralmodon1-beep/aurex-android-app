import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../auth/auth_screen.dart';
import 'plans_list_data.dart';
import 'tier_allocations_screen.dart';

class PlansTab extends StatefulWidget {
  const PlansTab({super.key});

  @override
  State<PlansTab> createState() => _PlansTabState();
}

class _PlansTabState extends State<PlansTab> {
  double _balance = 0.0;
  List<Map<String, dynamic>> _activePlans = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!AuthService.isLoggedIn) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final prof = await ApiService.fetchUserProfile();
      final plans = await ApiService.fetchTable('user_plans', status: 'active');
      if (mounted) {
        setState(() {
          _balance = double.tryParse('${prof?['deposit_balance'] ?? 0}') ?? 0.0;
          _activePlans = plans;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openTier(Map<String, dynamic> tier) async {
    if (!AuthService.isLoggedIn) {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
      _loadData();
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TierAllocationsScreen(tier: tier, availableBalance: _balance)),
    );
    _loadData();
  }

  Future<void> _cancelPlan(Map<String, dynamic> plan) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text('Early Vault Cancellation'),
        content: const Text('Cancelling within 30 days refunds principal minus prior profit and a 5% early exit fee.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep Active')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.coralRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm Cancel'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ApiService.postSigned('/plans/cancel', {'plan_id': plan['id']});
    _loadData();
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
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Institutional Staking Plans', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                    Text('30-Day Principal-Protected • Max \$5,000', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: AppColors.emeraldMint.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
                child: Text('\$${_balance.toStringAsFixed(2)}',
                    style: const TextStyle(color: AppColors.emeraldMint, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: PlansListData.tiers.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 255,
            ),
            itemBuilder: (_, i) {
              final t = PlansListData.tiers[i];
              final Color accent = t['color'] as Color;
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: accent.withValues(alpha: 0.45)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: accent.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(6)),
                      child: Text(t['badge'], style: TextStyle(color: accent, fontSize: 9, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 10),
                    Text(t['name'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(t['rateLabel'], style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: accent)),
                    const Spacer(),
                    Text('Range: ${t['range']}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    Text('30 Days • ${t['ref']}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 38,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: accent, foregroundColor: AppColors.bgNavy),
                        onPressed: () => _openTier(t),
                        child: const Text('Activate', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          const Text('Active Running Vaults', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_activePlans.isEmpty)
            const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('No active vaults running yet.')))
          else
            ..._activePlans.map((p) {
              final amt = double.tryParse('${p['amount'] ?? p['principal'] ?? 0}') ?? 0.0;
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.lock_clock, color: AppColors.emeraldMint),
                  title: Text('${p['plan_tier'] ?? p['tier'] ?? 'Vault'} • \$${amt.toStringAsFixed(2)}'),
                  subtitle: Text('Auto-Renew: ${p['auto_renew'] == true ? 'ON' : 'OFF'}'),
                  trailing: TextButton(
                    onPressed: () => _cancelPlan(p),
                    child: const Text('Cancel', style: TextStyle(color: AppColors.coralRed)),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

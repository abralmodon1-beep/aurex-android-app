import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/app_config.dart';
import '../services/api_client.dart';
import 'auth_screen.dart';

class PlansTab extends StatefulWidget {
  const PlansTab({super.key});

  @override
  State<PlansTab> createState() => _PlansTabState();
}

class _PlansTabState extends State<PlansTab> {
  double _depositBalance = 0.0;
  List<Map<String, dynamic>> _activePlans = [];
  bool _loading = true;

  static const List<Map<String, dynamic>> _tiers = [
    {
      'name': 'Silver',
      'badge': 'STARTER VAULT',
      'rate': 0.03,
      'rateLabel': '3.0% Daily',
      'range': '\$50–\$499',
      'ref': '+\$10 Ref',
      'color': AppConfig.emeraldMint,
      'allocations': [50.0, 100.0, 200.0, 300.0, 400.0, 499.0],
    },
    {
      'name': 'Gold',
      'badge': 'PRIORITY YIELD',
      'rate': 0.035,
      'rateLabel': '3.5% Daily',
      'range': '\$500–\$1999',
      'ref': '+\$35 Ref',
      'color': AppConfig.royalGold,
      'allocations': [500.0, 800.0, 1000.0, 1400.0, 1700.0, 1999.0],
    },
    {
      'name': 'Platinum',
      'badge': 'EXECUTIVE POOL',
      'rate': 0.04,
      'rateLabel': '4.0% Daily',
      'range': '\$2000–\$4999',
      'ref': '+\$100 Ref',
      'color': Colors.cyanAccent,
      'allocations': [2000.0, 2500.0, 3000.0, 3500.0, 4200.0, 4999.0],
    },
    {
      'name': 'Diamond VIP',
      'badge': 'SOVEREIGN VAULT',
      'rate': 0.05,
      'rateLabel': '5.0% Daily',
      'range': '\$5000–\$50000',
      'ref': '+\$250 Ref',
      'color': Colors.purpleAccent,
      'allocations': [5000.0, 10000.0, 15000.0, 25000.0, 35000.0, 50000.0],
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!ApiClient.isLoggedIn) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final profile = await ApiClient.fetchUserProfile();
      final uid = Supabase.instance.client.auth.currentUser?.id;
      List<Map<String, dynamic>> plans = [];
      if (uid != null) {
        final rows = await Supabase.instance.client
            .from('user_plans')
            .select()
            .eq('user_id', uid)
            .eq('status', 'active')
            .order('created_at', ascending: false);
        plans = List<Map<String, dynamic>>.from(rows);
      }
      if (mounted) {
        setState(() {
          _depositBalance = double.tryParse('${profile?['deposit_balance'] ?? 0}') ?? 0.0;
          _activePlans = plans;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openTierAllocations(Map<String, dynamic> tier) async {
    if (!ApiClient.isLoggedIn) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen())).then((_) => _loadData());
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TierAllocationsScreen(
          tier: tier,
          availableBalance: _depositBalance,
        ),
      ),
    );
    _loadData();
  }

  Future<void> _cancelPlan(Map<String, dynamic> plan) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppConfig.cardDark,
        title: const Text('Early Vault Cancellation'),
        content: const Text(
          'Cancelling within 30 days refunds original principal minus prior profit earned and a 5% early exit fee.',
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep Active')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppConfig.coralRed, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm Cancel'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await ApiClient.postSigned('/plans/cancel', {'plan_id': plan['id']});
      await _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Plan cancelled & refund credited.'), backgroundColor: AppConfig.emeraldMint),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'.replaceAll('Exception: ', '')), backgroundColor: AppConfig.coralRed),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppConfig.emeraldMint,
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
                    SizedBox(height: 2),
                    Text('30-Day Principal-Protected Yield', style: TextStyle(fontSize: 12, color: AppConfig.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppConfig.emeraldMint.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppConfig.emeraldMint.withValues(alpha: 0.4)),
                ),
                child: Text(
                  '\$${_depositBalance.toStringAsFixed(2)}',
                  style: const TextStyle(color: AppConfig.emeraldMint, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _tiers.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 258,
            ),
            itemBuilder: (_, i) {
              final t = _tiers[i];
              final Color accent = t['color'] as Color;
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppConfig.cardDark,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: accent.withValues(alpha: 0.45)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(t['badge'], style: TextStyle(color: accent, fontSize: 9, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 10),
                    Text(t['name'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(t['rateLabel'], style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: accent)),
                    const Spacer(),
                    Text('Range: ${t['range']}', style: const TextStyle(fontSize: 11, color: AppConfig.textSecondary)),
                    const SizedBox(height: 2),
                    Text('Cycle: 30 Days • ${t['ref']}', style: const TextStyle(fontSize: 11, color: AppConfig.textSecondary)),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 38,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: AppConfig.bgNavy,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _openTierAllocations(t),
                        child: const Text('Activate', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 22),
          const Text('Active Running Vaults', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          if (_loading)
            const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
          else if (_activePlans.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No active vaults running yet. Select a tier above to start daily yield.',
                    style: TextStyle(color: AppConfig.textSecondary, fontSize: 12)),
              ),
            )
          else
            ..._activePlans.map((p) {
              final amt = double.tryParse('${p['amount'] ?? p['principal'] ?? 0}') ?? 0.0;
              final tierName = (p['plan_tier'] ?? p['tier'] ?? 'Vault').toString();
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.lock_clock, color: AppConfig.emeraldMint),
                  title: Text('$tierName Vault • \$${amt.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Auto-Renew: ${p['auto_renew'] == true ? 'ON' : 'OFF'} • Status: ACTIVE',
                      style: const TextStyle(fontSize: 11, color: AppConfig.textSecondary)),
                  trailing: TextButton(
                    onPressed: () => _cancelPlan(p),
                    child: const Text('Cancel', style: TextStyle(color: AppConfig.coralRed, fontSize: 12)),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class TierAllocationsScreen extends StatelessWidget {
  final Map<String, dynamic> tier;
  final double availableBalance;

  const TierAllocationsScreen({
    super.key,
    required this.tier,
    required this.availableBalance,
  });

  Widget _specRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppConfig.textSecondary)),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: valueColor ?? Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  void _openInspectAndBuySheet(BuildContext context, double amount, int index) {
    final String name = tier['name'] as String;
    final double rate = (tier['rate'] as num).toDouble();
    final Color accent = tier['color'] as Color;
    final String refBonus = tier['ref'] as String;
    final double dailyProfit = amount * rate;
    final double net30d = dailyProfit * 30;
    final double totalMaturity = amount + net30d;
    bool autoRenew = false;
    bool submitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppConfig.cardDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$name Allocation #$index', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const Text('Institutional Yield Contract Sheet', style: TextStyle(fontSize: 11, color: AppConfig.textSecondary)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: accent.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(8)),
                      child: Text('\$${amount.toStringAsFixed(0)} USDT', style: TextStyle(color: accent, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppConfig.bgNavy,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: accent.withValues(alpha: 0.35)),
                  ),
                  child: Column(
                    children: [
                      _specRow('Available Wallet Balance', '\$${availableBalance.toStringAsFixed(2)} USDT', valueColor: AppConfig.emeraldMint),
                      const Divider(height: 14),
                      _specRow('Principal Allocation', '\$${amount.toStringAsFixed(2)} USDT'),
                      _specRow('Daily ROI Rate', '${(rate * 100).toStringAsFixed(1)}% / Day', valueColor: accent),
                      _specRow('Daily Payout Credit', '+\$${dailyProfit.toStringAsFixed(2)} USDT', valueColor: AppConfig.emeraldMint),
                      _specRow('30-Day Net Profit', '+\$${net30d.toStringAsFixed(2)} USDT', valueColor: AppConfig.emeraldMint),
                      _specRow('Total Maturity Return', '\$${totalMaturity.toStringAsFixed(2)} USDT', valueColor: AppConfig.royalGold),
                      _specRow('Partner Referral Reward', refBonus),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppConfig.bgNavy.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Contract Terms & Protection Rules', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppConfig.royalGold)),
                      SizedBox(height: 6),
                      Text('• Principal Protection: 100% locked capital returned upon 30-day cycle completion.',
                          style: TextStyle(fontSize: 11, color: AppConfig.textSecondary)),
                      SizedBox(height: 3),
                      Text('• Hold Streak Booster: +1.0% extra daily ROI after Day 7, +2.0% after Day 15 (Any withdrawal resets streak).',
                          style: TextStyle(fontSize: 11, color: AppConfig.textSecondary)),
                      SizedBox(height: 3),
                      Text('• Early Exit Policy: Cancellation prior to Day 30 deducts accrued yield plus a 5% early exit fee.',
                          style: TextStyle(fontSize: 11, color: AppConfig.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: accent,
                  title: const Text('Auto-Renew After 30 Days', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  subtitle: const Text('Automatically compound into next 30-day cycle', style: TextStyle(fontSize: 11, color: AppConfig.textSecondary)),
                  value: autoRenew,
                  onChanged: (v) => setSheet(() => autoRenew = v),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: accent, foregroundColor: AppConfig.bgNavy),
                    onPressed: submitting
                        ? null
                        : () async {
                            if (availableBalance < amount) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Insufficient balance! Need \$${amount.toStringAsFixed(0)} USDT.'),
                                  backgroundColor: AppConfig.coralRed,
                                ),
                              );
                              return;
                            }
                            setSheet(() => submitting = true);
                            try {
                              await ApiClient.postSigned('/plans/activate', {
                                'tier': name,
                                'plan_tier': name,
                                'amount': amount,
                                'auto_renew': autoRenew,
                              });
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (context.mounted) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('$name Allocation #$index (\$${amount.toStringAsFixed(0)}) Activated!'),
                                    backgroundColor: AppConfig.emeraldMint,
                                  ),
                                );
                              }
                            } catch (e) {
                              if (ctx.mounted) setSheet(() => submitting = false);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('$e'.replaceAll('Exception: ', '')), backgroundColor: AppConfig.coralRed),
                                );
                              }
                            }
                          },
                    child: Text(
                      submitting ? 'Activating Vault...' : 'Confirm & Activate $name #$index',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String name = tier['name'] as String;
    final double rate = (tier['rate'] as num).toDouble();
    final Color accent = tier['color'] as Color;
    final List<double> allocations = List<double>.from(tier['allocations'] as List);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConfig.cardDark,
        title: Text('$name Vault • 6 Tiers'),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: allocations.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          mainAxisExtent: 175,
        ),
        itemBuilder: (_, i) {
          final amt = allocations[i];
          final net30 = amt * rate * 30;
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppConfig.cardDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: accent.withValues(alpha: 0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('\$${amt.toStringAsFixed(0)}',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: accent)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: accent.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(6)),
                      child: Text('${(rate * 100).toStringAsFixed(1)}%/d',
                          style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('$name Allocation #${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 2),
                Text('30d Net: \$${net30.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 11, color: AppConfig.textSecondary)),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 34,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent.withValues(alpha: 0.22),
                      foregroundColor: accent,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () => _openInspectAndBuySheet(context, amt, i + 1),
                    child: const Text('Inspect & Buy', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

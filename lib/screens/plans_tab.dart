import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/app_config.dart';
import '../services/api_client.dart';
import 'auth_screen.dart';

class PlansTab extends StatelessWidget {
  const PlansTab({super.key});

  static const List<Map<String, dynamic>> _vaults = [
    {
      'tier': 'Start',
      'title': 'Silver',
      'badge': 'SILVER MEMBER',
      'subtitle': 'Entry Institutional Liquidity',
      'rate': '3% – 5%',
      'range': '\$50 – \$400',
      'icon': Icons.shield_outlined,
      'color': Color(0xFFD0D8E8),
      'g1': Color(0xFF1D2638),
      'g2': Color(0xFF111827),
    },
    {
      'tier': 'Silver',
      'title': 'Gold',
      'badge': 'GOLD MEMBER',
      'subtitle': 'Sovereign Growth Desk',
      'rate': '4% – 6%',
      'range': '\$500 – \$950',
      'icon': Icons.workspace_premium_rounded,
      'color': AppConfig.royalGold,
      'g1': Color(0xFF2B2111),
      'g2': Color(0xFF121927),
    },
    {
      'tier': 'Gold',
      'title': 'Platinum',
      'badge': 'PLATINUM MEMBER',
      'subtitle': 'Premier Treasury Reserve',
      'rate': '5% – 7%',
      'range': '\$1,000 – \$1,950',
      'icon': Icons.auto_awesome_rounded,
      'color': AppConfig.emeraldMint,
      'g1': Color(0xFF0E2923),
      'g2': Color(0xFF111827),
    },
    {
      'tier': 'VIP',
      'title': 'Diamond VIP',
      'badge': 'DIAMOND VIP',
      'subtitle': 'Private Sovereign Wealth',
      'rate': '6% – 8%',
      'range': '\$2,000 – \$10,000',
      'icon': Icons.diamond_rounded,
      'color': Color(0xFFB794F4),
      'g1': Color(0xFF24173B),
      'g2': Color(0xFF111827),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Institutional Plans', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                SizedBox(height: 3),
                Text('Unlock your Member Rank & Daily Yield', style: TextStyle(color: AppConfig.textSecondary, fontSize: 12)),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppConfig.royalGold.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppConfig.royalGold.withOpacity(0.45)),
              ),
              child: const Text('4 TIERS', style: TextStyle(color: AppConfig.royalGold, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _vaults.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.84,
          ),
          itemBuilder: (_, i) {
            final v = _vaults[i];
            final accent = v['color'] as Color;
            return InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VaultTierListScreen(
                    tierKey: v['tier'] as String,
                    vaultTitle: v['title'] as String,
                    accentColor: accent,
                  ),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [v['g1'] as Color, v['g2'] as Color],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accent.withOpacity(0.55), width: 1.4),
                  boxShadow: [
                    BoxShadow(color: accent.withOpacity(0.1), blurRadius: 14, offset: const Offset(0, 5)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(v['icon'] as IconData, color: accent, size: 22),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('${v['rate']}/d', style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(v['badge'] as String, style: TextStyle(color: accent, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1)),
                        const SizedBox(height: 2),
                        Text(v['title'] as String, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 3),
                        Text(v['subtitle'] as String, style: const TextStyle(color: AppConfig.textSecondary, fontSize: 11)),
                        const SizedBox(height: 6),
                        Text('${v['range']} USDT', style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 12)),
                      ],
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: accent.withOpacity(0.35)),
                      ),
                      child: Center(
                        child: Text('View 6 Plans →', style: TextStyle(color: accent, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: AppConfig.cardDark,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppConfig.royalGold.withOpacity(0.35)),
          ),
          child: const Row(
            children: [
              Icon(Icons.military_tech_rounded, color: AppConfig.royalGold, size: 28),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Instant Member Rank & Hold Bonus', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    SizedBox(height: 2),
                    Text('Activating any plan grants your official Silver, Gold, Platinum, or Diamond VIP badge + up to +2% daily Hold Bonus.',
                        style: TextStyle(color: AppConfig.textSecondary, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
class VaultTierListScreen extends StatelessWidget {
  final String tierKey;
  final String vaultTitle;
  final Color accentColor;

  const VaultTierListScreen({
    super.key,
    required this.tierKey,
    required this.vaultTitle,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final plans = AppConfig.planTiers.where((t) => t['tier'] == tierKey).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConfig.cardDark,
        title: Text('$vaultTitle • 6 Plans'),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: plans.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.96,
        ),
        itemBuilder: (_, i) {
          final p = plans[i];
          final double principal = p['principal'];
          final double rate = p['rate'];
          final double profit30d = p['profit30d'];

          return InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => PlanDetailsScreen(plan: p, vaultTitle: vaultTitle)),
            ),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [accentColor.withOpacity(0.16), AppConfig.cardDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: accentColor.withOpacity(0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('\$${principal.toStringAsFixed(0)}', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: accentColor)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(color: AppConfig.royalGold.withOpacity(0.18), borderRadius: BorderRadius.circular(8)),
                        child: Text('${rate.toStringAsFixed(0)}%/d', style: const TextStyle(color: AppConfig.royalGold, fontWeight: FontWeight.bold, fontSize: 11)),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$vaultTitle #${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 3),
                      Text('30d Profit: \$${profit30d.toStringAsFixed(0)}', style: const TextStyle(color: AppConfig.textSecondary, fontSize: 11)),
                    ],
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text('Activate Plan', style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 11)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class PlanDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> plan;
  final String vaultTitle;
  const PlanDetailsScreen({super.key, required this.plan, required this.vaultTitle});

  @override
  State<PlanDetailsScreen> createState() => _PlanDetailsScreenState();
}

class _PlanDetailsScreenState extends State<PlanDetailsScreen> {
  bool _autoRenew = false;
  bool _agreed = false;
  bool _submitting = false;

  Future<void> _activate() async {
    if (!ApiClient.isLoggedIn) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppConfig.cardDark,
          title: const Text('Member Sign In Required'),
          content: const Text('Please sign in or register to activate this plan and unlock your Member Badge.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
              },
              child: const Text('Sign In / Register'),
            ),
          ],
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      await ApiClient.postSigned('/plan/activate', {
        'tier': widget.vaultTitle,
        'principal': widget.plan['principal'],
        'daily_rate': widget.plan['rate'],
        'ref_bonus': widget.plan['refBonus'],
        'auto_renew': _autoRenew,
        'agreed_to_terms': true,
      });
      final uid = Supabase.instance.client.auth.currentUser?.id;
      if (uid != null) {
        await Supabase.instance.client.from('users').update({'member_rank': widget.vaultTitle}).eq('id', uid);
      }
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.vaultTitle} Plan Activated & ${widget.vaultTitle} Badge Unlocked!'),
          backgroundColor: AppConfig.emeraldMint,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppConfig.coralRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    final p = widget.plan;
    final double principal = p['principal'];
    final double rate = p['rate'];
    final double d1 = principal * (rate / 100);
    final double d8 = principal * ((rate + 1) / 100);
    final double d16 = principal * ((rate + 2) / 100);
    final double profit30d = p['profit30d'];
    final double refBonus = p['refBonus'];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConfig.cardDark,
        title: Text('${widget.vaultTitle} • \$${principal.toStringAsFixed(0)}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF172338), Color(0xFF101726)]),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppConfig.emeraldMint.withOpacity(0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${widget.vaultTitle} Tier', style: const TextStyle(color: AppConfig.royalGold, fontWeight: FontWeight.bold)),
                    const Chip(label: Text('30 Days Cycle', style: TextStyle(fontSize: 11))),
                  ],
                ),
                const SizedBox(height: 8),
                Text('\$${principal.toStringAsFixed(2)} USDT', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(
                  'Estimated 30-Day Full Hold Profit: \$${profit30d.toStringAsFixed(2)} USDT',
                  style: const TextStyle(color: AppConfig.emeraldMint, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Daily Yield & Hold Bonus Schedule', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const Divider(height: 20),
                  _row('Days 1 – 7 (Base ${rate.toStringAsFixed(0)}%/day)', '\$${d1.toStringAsFixed(2)} / day'),
                  _row('Days 8 – 15 (+1% Hold Bonus)', '\$${d8.toStringAsFixed(2)} / day'),
                  _row('Days 16 – 30 (+2% Hold Bonus)', '\$${d16.toStringAsFixed(2)} / day'),
                  _row('Direct Referral Partner Bonus', '\$${refBonus.toStringAsFixed(2)} USDT'),
                  _row('Total Return (Principal + Profit)', '\$${(principal + profit30d).toStringAsFixed(2)} USDT'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Institutional Terms & Risk Disclosures', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('• Returns calculate strictly on original principal (zero compounding).', style: TextStyle(fontSize: 12, color: AppConfig.textSecondary)),
                  const SizedBox(height: 4),
                  const Text("• Withdrawing daily profit resets only this plan's Hold Streak to Day 1.", style: TextStyle(fontSize: 12, color: AppConfig.textSecondary)),
                  const SizedBox(height: 4),
                  const Text('• Early exit prior to 30 days carries a 5% administrative fee minus paid profit.', style: TextStyle(fontSize: 12, color: AppConfig.textSecondary)),
                  const Divider(height: 20),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Auto-Renew Plan After 30 Days (Optional)', style: TextStyle(fontSize: 13)),
                    value: _autoRenew,
                    activeColor: AppConfig.emeraldMint,
                    onChanged: (v) => setState(() => _autoRenew = v ?? false),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('I have read and agree to all 10 Aurex Institutional Policies', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    value: _agreed,
                    activeColor: AppConfig.emeraldMint,
                    onChanged: (v) => setState(() => _agreed = v ?? false),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConfig.emeraldMint,
                foregroundColor: AppConfig.bgNavy,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: (!_agreed || _submitting) ? null : _activate,
              child: Text(
                _submitting ? 'Activating Plan...' : 'Confirm & Activate Plan (\$${principal.toStringAsFixed(0)})',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppConfig.textSecondary, fontSize: 12)),
          Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }
}

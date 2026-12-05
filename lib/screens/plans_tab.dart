import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../services/api_client.dart';
import 'auth_screen.dart';

class PlansTab extends StatelessWidget {
  const PlansTab({super.key});

  static const List<Map<String, dynamic>> _vaults = [
    {
      'tier': 'Start',
      'title': 'Aurex Genesis',
      'badge': 'TIER I • CORE',
      'subtitle': 'Entry Institutional Liquidity & Daily Yield Desk',
      'rate': '3% – 5% Daily',
      'range': '\$50 – \$400 USDT',
      'icon': Icons.bolt_rounded,
      'color': AppConfig.emeraldMint,
      'g1': Color(0xFF0E2923),
      'g2': Color(0xFF121A2A),
    },
    {
      'tier': 'Silver',
      'title': 'Aurex Sovereign',
      'badge': 'TIER II • ALPHA',
      'subtitle': 'Balanced Capital Expansion & Hold Multiplier',
      'rate': '4% – 6% Daily',
      'range': '\$500 – \$950 USDT',
      'icon': Icons.shield_outlined,
      'color': Color(0xFFD0D8E8),
      'g1': Color(0xFF1C263B),
      'g2': Color(0xFF111827),
    },
    {
      'tier': 'Gold',
      'title': 'Aurex Reserve',
      'badge': 'TIER III • PREMIER',
      'subtitle': 'High-Yield Sovereign Treasury Allocation',
      'rate': '5% – 7% Daily',
      'range': '\$1,000 – \$1,950 USDT',
      'icon': Icons.workspace_premium_rounded,
      'color': AppConfig.royalGold,
      'g1': Color(0xFF2B2111),
      'g2': Color(0xFF131A29),
    },
    {
      'tier': 'VIP',
      'title': 'Aurex Apex',
      'badge': 'TIER IV • PRIVATE',
      'subtitle': 'Bespoke Institutional Private Wealth Desk',
      'rate': '6% – 8% Daily',
      'range': '\$2,000 – \$10,000 USDT',
      'icon': Icons.diamond_rounded,
      'color': Color(0xFFB794F4),
      'g1': Color(0xFF23173A),
      'g2': Color(0xFF121928),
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
                Text('Institutional Vaults', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                SizedBox(height: 3),
                Text('Principal-only yield desks • +2% Hold Multiplier', style: TextStyle(color: AppConfig.textSecondary, fontSize: 12)),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppConfig.royalGold.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppConfig.royalGold.withOpacity(0.45)),
              ),
              child: const Text('4 DESKS', style: TextStyle(color: AppConfig.royalGold, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ..._vaults.map((v) {
          final accent = v['color'] as Color;
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: InkWell(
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
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [v['g1'] as Color, v['g2'] as Color],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accent.withOpacity(0.55), width: 1.4),
                  boxShadow: [
                    BoxShadow(color: accent.withOpacity(0.08), blurRadius: 14, offset: const Offset(0, 5)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(v['icon'] as IconData, color: accent, size: 28),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(v['badge'] as String, style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                              const SizedBox(height: 2),
                              Text(v['title'] as String, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(v['rate'] as String, style: TextStyle(color: accent, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(v['subtitle'] as String, style: const TextStyle(color: AppConfig.textSecondary, fontSize: 12)),
                    const Divider(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(v['range'] as String, style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 13)),
                        Row(
                          children: [
                            Text('Explore 6 Allocations', style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 12)),
                            const SizedBox(width: 4),
                            Icon(Icons.arrow_forward_rounded, color: accent, size: 16),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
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
        title: Text('$vaultTitle • 6 Allocations'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: plans.length,
        itemBuilder: (_, i) {
          final p = plans[i];
          final double principal = p['principal'];
          final double rate = p['rate'];
          final double profit30d = p['profit30d'];
          final double dailyBase = principal * (rate / 100);

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PlanDetailsScreen(plan: p, vaultTitle: vaultTitle)),
              ),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accentColor.withOpacity(0.14), AppConfig.cardDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: accentColor.withOpacity(0.45)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('$vaultTitle • Tranche #${i + 1}', style: TextStyle(color: accentColor, fontSize: 11, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text('\$${principal.toStringAsFixed(0)} USDT', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(color: AppConfig.royalGold.withOpacity(0.18), borderRadius: BorderRadius.circular(10)),
                              child: Text('Base ${rate.toStringAsFixed(0)}% / day', style: const TextStyle(color: AppConfig.royalGold, fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                            const SizedBox(height: 6),
                            Text('+\$${dailyBase.toStringAsFixed(2)}/day', style: const TextStyle(color: AppConfig.emeraldMint, fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('30-Day Full Hold Profit: \$${profit30d.toStringAsFixed(0)}', style: const TextStyle(color: AppConfig.textSecondary, fontSize: 12)),
                        Row(
                          children: [
                            Text('Inspect & Activate', style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 12)),
                            const SizedBox(width: 4),
                            Icon(Icons.chevron_right, color: accentColor, size: 18),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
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
          content: const Text('Please sign in or register to activate this institutional vault allocation.'),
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
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Plan activated successfully!'),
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
                    Text('${widget.vaultTitle} Plan', style: const TextStyle(color: AppConfig.royalGold, fontWeight: FontWeight.bold)),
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


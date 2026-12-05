import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../services/api_client.dart';

class PlansTab extends StatelessWidget {
  const PlansTab({super.key});

  static const List<Map<String, dynamic>> _categories = [
    {
      'name': 'Start',
      'subtitle': 'Entry Liquidity',
      'rate': '3% – 5%',
      'range': '\$50 – \$400',
      'icon': Icons.rocket_launch_outlined,
      'color': AppConfig.emeraldMint,
    },
    {
      'name': 'Silver',
      'subtitle': 'Balanced Growth',
      'rate': '4% – 6%',
      'range': '\$500 – \$950',
      'icon': Icons.shield_outlined,
      'color': Color(0xFFC0C8D8),
    },
    {
      'name': 'Gold',
      'subtitle': 'Sovereign Vault',
      'rate': '5% – 7%',
      'range': '\$1,000 – \$1,950',
      'icon': Icons.workspace_premium,
      'color': AppConfig.royalGold,
    },
    {
      'name': 'VIP',
      'subtitle': 'Private Wealth',
      'rate': '6% – 8%',
      'range': '\$2,000 – \$10,000',
      'icon': Icons.diamond_outlined,
      'color': Color(0xFFA78BFA),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Institutional Yield Vaults', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text(
            'Select any vault below to explore its 6 fixed institutional plans',
            style: TextStyle(color: AppConfig.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 14.0;
                final itemWidth = (constraints.maxWidth - spacing) / 2;
                final itemHeight = (constraints.maxHeight - spacing) / 2;
                final aspect = itemWidth / itemHeight;

                return GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _categories.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: spacing,
                    crossAxisSpacing: spacing,
                    childAspectRatio: aspect,
                  ),
                  itemBuilder: (_, i) {
                    final cat = _categories[i];
                    final name = cat['name'] as String;
                    final accent = cat['color'] as Color;
                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => VaultTierListScreen(tierName: name, accentColor: accent),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppConfig.cardDark,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: accent.withOpacity(0.55), width: 1.5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: accent.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(cat['icon'] as IconData, color: accent, size: 28),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: accent.withOpacity(0.18),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text('${cat['rate']}/d', style: TextStyle(color: accent, fontSize: 11, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('$name Vault', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Text(cat['subtitle'] as String, style: const TextStyle(color: AppConfig.textSecondary, fontSize: 12)),
                                const SizedBox(height: 6),
                                Text(cat['range'] as String, style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 13)),
                              ],
                            ),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: accent.withOpacity(0.18),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text('Open 6 Plans →', style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
class VaultTierListScreen extends StatelessWidget {
  final String tierName;
  final Color accentColor;
  const VaultTierListScreen({super.key, required this.tierName, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    final plans = AppConfig.planTiers.where((t) => t['tier'] == tierName).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConfig.cardDark,
        title: Text('$tierName Vault • 6 Plans'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 14.0;
            final itemWidth = (constraints.maxWidth - spacing) / 2;
            final itemHeight = (constraints.maxHeight - (spacing * 2)) / 3;
            final aspect = itemWidth / itemHeight;

            return GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: plans.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: spacing,
                crossAxisSpacing: spacing,
                childAspectRatio: aspect,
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
                    MaterialPageRoute(builder: (_) => PlanDetailsScreen(plan: p)),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppConfig.cardDark,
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
                            Text('\$${principal.toStringAsFixed(0)}', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: accentColor)),
                            Text('${rate.toStringAsFixed(0)}%/d', style: const TextStyle(color: AppConfig.royalGold, fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('$tierName Tier #${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(height: 4),
                            Text('30d Profit: \$${profit30d.toStringAsFixed(0)}', style: const TextStyle(color: AppConfig.textSecondary, fontSize: 12)),
                          ],
                        ),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: accentColor.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text('Select Plan', style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
class PlanDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> plan;
  const PlanDetailsScreen({super.key, required this.plan});

  @override
  State<PlanDetailsScreen> createState() => _PlanDetailsScreenState();
}

class _PlanDetailsScreenState extends State<PlanDetailsScreen> {
  bool _autoRenew = false;
  bool _agreed = false;
  bool _submitting = false;

  Future<void> _activate() async {
    setState(() => _submitting = true);
    try {
      await ApiClient.postSigned('/plan/activate', {
        'tier': widget.plan['tier'],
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
        title: Text('${p['tier']} Vault • \$${principal.toStringAsFixed(0)}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppConfig.cardDark,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppConfig.emeraldMint.withOpacity(0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${p['tier']} Institutional Plan', style: const TextStyle(color: AppConfig.royalGold, fontWeight: FontWeight.bold)),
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

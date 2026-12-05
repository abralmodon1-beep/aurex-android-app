import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../services/api_client.dart';

class PlansTab extends StatefulWidget {
  const PlansTab({super.key});

  @override
  State<PlansTab> createState() => _PlansTabState();
}

class _PlansTabState extends State<PlansTab> {
  String _selectedTier = 'Start';

  static const List<Map<String, dynamic>> _categories = [
    {'name': 'Start', 'rate': '3% – 5%', 'range': '\$50 – \$400', 'icon': Icons.rocket_launch_outlined, 'color': AppConfig.emeraldMint},
    {'name': 'Silver', 'rate': '4% – 6%', 'range': '\$500 – \$950', 'icon': Icons.shield_outlined, 'color': Color(0xFFC0C8D8)},
    {'name': 'Gold', 'rate': '5% – 7%', 'range': '\$1,000 – \$1,950', 'icon': Icons.workspace_premium, 'color': AppConfig.royalGold},
    {'name': 'VIP', 'rate': '6% – 8%', 'range': '\$2,000 – \$10,000', 'icon': Icons.diamond_outlined, 'color': Color(0xFFA78BFA)},
  ];

  void _openPlanDetails(Map<String, dynamic> plan) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PlanDetailsScreen(plan: plan)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = AppConfig.planTiers.where((t) => t['tier'] == _selectedTier).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Institutional Yield Vaults', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text(
          'Select a vault tier below to inspect 6 fixed institutional plans',
          style: TextStyle(color: AppConfig.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.55,
          ),
          itemBuilder: (_, i) {
            final cat = _categories[i];
            final name = cat['name'] as String;
            final active = _selectedTier == name;
            final accent = cat['color'] as Color;

            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => setState(() => _selectedTier = name),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: active ? accent.withOpacity(0.14) : AppConfig.cardDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: active ? accent : AppConfig.cardBorder,
                    width: active ? 1.8 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(cat['icon'] as IconData, color: accent, size: 24),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${cat['rate']} /d',
                            style: TextStyle(color: accent, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                        Text(cat['range'] as String, style: const TextStyle(color: AppConfig.textSecondary, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$_selectedTier Vault Plans (6 Tiers)', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Text('Tap box for full details →', style: TextStyle(color: AppConfig.royalGold, fontSize: 11)),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filtered.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.05,
          ),
          itemBuilder: (_, i) {
            final p = filtered[i];
            final double principal = p['principal'];
            final double rate = p['rate'];
            final double profit30d = p['profit30d'];

            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _openPlanDetails(p),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppConfig.cardDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppConfig.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '\$${principal.toStringAsFixed(0)}',
                          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: AppConfig.emeraldMint),
                        ),
                        Text(
                          '${rate.toStringAsFixed(0)}%/d',
                          style: const TextStyle(color: AppConfig.royalGold, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${p['tier']} Tier #${i + 1}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 3),
                        Text(
                          '30d Net: \$${profit30d.toStringAsFixed(0)}',
                          style: const TextStyle(color: AppConfig.textSecondary, fontSize: 11),
                        ),
                      ],
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: AppConfig.emeraldMint.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Center(
                        child: Text(
                          'View Details',
                          style: TextStyle(color: AppConfig.emeraldMint, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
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
      Navigator.pop(context);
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

import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../services/api_client.dart';

class PlansTab extends StatefulWidget {
  const PlansTab({super.key});

  @override
  State<PlansTab> createState() => _PlansTabState();
}

class _PlansTabState extends State<PlansTab> {
  String _selectedTier = 'Starter';

  Future<void> _openAgreementModal(Map<String, dynamic> plan) async {
    bool autoRenew = true;
    bool agreed = false;
    bool submitting = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: AppConfig.cardDark,
          title: Text('Activate ${plan['tier']} — \$${(plan['principal'] as double).toStringAsFixed(0)}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Base Daily Rate: ${plan['rate']}% (Principal-only, no compounding)'),
                Text('30-Day Full Hold Profit: \$${(plan['profit30d'] as double).toStringAsFixed(2)}',
                    style: const TextStyle(color: AppConfig.emeraldMint, fontWeight: FontWeight.bold)),
                const Divider(height: 20),
                const Text('5 Key Institutional Rules:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                const Text('1. Profit calculates strictly on original invested principal.', style: TextStyle(fontSize: 12)),
                const Text('2. Hold Bonus: +1% after Day 7, +2% after Day 15.', style: TextStyle(fontSize: 12)),
                const Text('3. Withdrawing profit resets Hold Streak to Day 1.', style: TextStyle(fontSize: 12)),
                const Text('4. Early exit (<30 days) incurs a 5% fee minus prior profit.', style: TextStyle(fontSize: 12)),
                const Text('5. Minimum withdrawal is \$50.00 (1 request per 24h).', style: TextStyle(fontSize: 12)),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Auto-Renew After 30 Days', style: TextStyle(fontSize: 13)),
                  value: autoRenew,
                  activeColor: AppConfig.emeraldMint,
                  onChanged: (v) => setModalState(() => autoRenew = v),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('I agree to all 10 Aurex Institutional Policies', style: TextStyle(fontSize: 12)),
                  value: agreed,
                  activeColor: AppConfig.emeraldMint,
                  onChanged: (v) => setModalState(() => agreed = v ?? false),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
              onPressed: (!agreed || submitting)
                  ? null
                  : () async {
                      setModalState(() => submitting = true);
                      try {
                        await ApiClient.postSigned('/v1/plan/activate', {
                          'principal': plan['principal'],
                          'auto_renew': autoRenew,
                          'agreed_to_terms': true,
                        });
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Plan activated successfully!'),
                              backgroundColor: AppConfig.emeraldMint,
                            ),
                          );
                        }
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
                        setModalState(() => submitting = false);
                      }
                    },
              child: Text(submitting ? 'Activating...' : 'Agree & Activate Plan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = AppConfig.planTiers.where((t) => t['tier'] == _selectedTier).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Institutional Yield Plans', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Principal-only daily returns with +1% (Day 8) & +2% (Day 16) Hold Bonuses',
            style: TextStyle(color: AppConfig.textSecondary, fontSize: 12)),
        const SizedBox(height: 14),
        Row(
          children: ['Starter', 'Silver', 'Gold', 'VIP'].map((tier) {
            final active = _selectedTier == tier;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: ChoiceChip(
                  label: Center(child: Text(tier, style: const TextStyle(fontSize: 12))),
                  selected: active,
                  selectedColor: AppConfig.emeraldMint,
                  labelStyle: TextStyle(color: active ? AppConfig.bgNavy : Colors.white, fontWeight: FontWeight.bold),
                  onSelected: (_) => setState(() => _selectedTier = tier),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        ...filtered.map((p) {
          final double principal = p['principal'];
          final double rate = p['rate'];
          final double d1 = principal * (rate / 100);
          final double d8 = principal * ((rate + 1) / 100);
          final double d16 = principal * ((rate + 2) / 100);

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('\$${principal.toStringAsFixed(0)} ${p['tier']}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('Base ${rate.toStringAsFixed(0)}% Daily',
                          style: const TextStyle(color: AppConfig.royalGold, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'D1–7: \$${d1.toStringAsFixed(2)}/d  •  D8–15: \$${d8.toStringAsFixed(2)}/d  •  D16–30: \$${d16.toStringAsFixed(2)}/d',
                    style: const TextStyle(fontSize: 12, color: AppConfig.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '30-Day Full Hold Profit: \$${(p['profit30d'] as double).toStringAsFixed(2)}  |  Ref Bonus: \$${(p['refBonus'] as double).toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 12, color: AppConfig.emeraldMint, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConfig.emeraldMint,
                        foregroundColor: AppConfig.bgNavy,
                      ),
                      onPressed: () => _openAgreementModal(p),
                      child: const Text('Buy Plan Now', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}


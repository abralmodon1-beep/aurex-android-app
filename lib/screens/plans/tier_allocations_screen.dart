import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import 'plan_inspect_buy_sheet.dart';

class TierAllocationsScreen extends StatelessWidget {
  final Map<String, dynamic> tier;
  final double availableBalance;

  const TierAllocationsScreen({super.key, required this.tier, required this.availableBalance});

  @override
  Widget build(BuildContext context) {
    final String name = tier['name'] as String;
    final double rate = (tier['rate'] as num).toDouble();
    final Color accent = tier['color'] as Color;
    final List<double> allocations = List<double>.from(tier['allocations'] as List);

    return Scaffold(
      appBar: AppBar(backgroundColor: AppColors.cardDark, title: Text('$name Vault • 6 Tiers')),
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
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: accent.withValues(alpha: 0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('\$${amt.toStringAsFixed(0)}', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: accent)),
                    Text('${(rate * 100).toStringAsFixed(1)}%/d', style: TextStyle(color: accent, fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                Text('$name Allocation #${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Text('30d Net: \$${net30.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 34,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: accent.withValues(alpha: 0.22), foregroundColor: accent, elevation: 0),
                    onPressed: () => PlanInspectBuySheet.show(context, tier: tier, amount: amt, index: i + 1, availableBalance: availableBalance),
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

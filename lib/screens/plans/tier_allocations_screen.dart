import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import 'plan_inspect_buy_sheet.dart';

class TierAllocationsScreen extends StatelessWidget {
  final Map<String, dynamic> tier;
  final double walletBalance;
  final VoidCallback onPurchased;

  const TierAllocationsScreen({
    super.key,
    required this.tier,
    required this.walletBalance,
    required this.onPurchased,
  });

  @override
  Widget build(BuildContext context) {
    final name = '${tier['name']}';
    final roi = '${tier['roi']}';
    final rawAmounts = (tier['amounts'] as List?)?.map((e) => double.tryParse('$e') ?? 50.0).toList() ?? [50.0, 100.0, 200.0, 300.0, 400.0];
    final amounts = rawAmounts.where((a) => a >= 50 && a <= 5000).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.cardDark,
        title: Text('$name Allocations'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.emeraldMint.withValues(alpha: 0.4)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Available Balance:', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                Text('\$${walletBalance.toStringAsFixed(2)} USDT',
                    style: const TextStyle(color: AppColors.emeraldMint, fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...amounts.map((amt) {
            final rate = double.tryParse('${tier['rate'] ?? 0.03}') ?? 0.03;
            final dailyEarn = amt * rate;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.royalGold.withValues(alpha: 0.16),
                  child: const Icon(Icons.savings_outlined, color: AppColors.royalGold),
                ),
                title: Text('\$${amt.toStringAsFixed(0)} USDT Vault', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                subtitle: Text('Daily Return ($roi): +\$${dailyEarn.toStringAsFixed(2)} / day • 30 Days',
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldMint, foregroundColor: AppColors.bgNavy),
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: AppColors.cardDark,
                      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
                      builder: (_) => PlanInspectBuySheet(
                        tierName: name,
                        amount: amt,
                        dailyRate: rate,
                        walletBalance: walletBalance,
                        onSuccess: () {
                          onPurchased();
                          Navigator.pop(context);
                        },
                      ),
                    );
                  },
                  child: const Text('Select', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

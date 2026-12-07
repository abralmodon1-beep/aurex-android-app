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

  List<double> _amountsForTier(String name) {
    final l = name.toLowerCase();
    if (l.contains('diamond')) return [2000.0, 3000.0, 4000.0, 5000.0];
    if (l.contains('gold')) return [1000.0, 1250.0, 1500.0, 1950.0];
    if (l.contains('silver')) return [500.0, 650.0, 800.0, 950.0];
    return [50.0, 100.0, 200.0, 300.0, 400.0];
  }

  double _rateForTier(String name) {
    final l = name.toLowerCase();
    if (l.contains('diamond')) return 0.06;
    if (l.contains('gold')) return 0.05;
    if (l.contains('silver')) return 0.04;
    return 0.03;
  }

  String _fmt(double v) => v.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');

  @override
  Widget build(BuildContext context) {
    final name = '${tier['name'] ?? 'Start Vault'}';
    final amounts = _amountsForTier(name);
    final rate = _rateForTier(name);
    final roiPct = (rate * 100).toStringAsFixed(1);
    final isVip = name.toLowerCase().contains('diamond') || name.toLowerCase().contains('gold');
    final accent = isVip ? AppColors.royalGold : AppColors.emeraldMint;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.cardDark,
        title: Text('$name Vaults'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.cardDark, accent.withValues(alpha: 0.14)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: accent.withValues(alpha: 0.45)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Available Wallet', style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5)),
                  const SizedBox(height: 2),
                  Text('\$${walletBalance.toStringAsFixed(2)} USDT', style: TextStyle(color: accent, fontWeight: FontWeight.w900, fontSize: 17)),
                ]),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: accent.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(10)),
                  child: Text('$roiPct% DAILY', style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 11)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: amounts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.84,
            ),
            itemBuilder: (_, i) {
              final amt = amounts[i];
              final dailyEarn = amt * rate;
              final total30d = dailyEarn * 30;
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: accent.withValues(alpha: 0.42)),
                  boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: accent.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(8)),
                          child: Text('30 DAYS', style: TextStyle(color: accent, fontSize: 9.5, fontWeight: FontWeight.bold)),
                        ),
                        Icon(Icons.verified_outlined, color: accent, size: 17),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('\$${_fmt(amt)}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 4),
                        Text('+\$${dailyEarn.toStringAsFixed(2)} / day', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: accent)),
                        Text('Total: +\$${total30d.toStringAsFixed(0)}', style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                      ],
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: AppColors.bgNavy,
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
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
                        child: const Text('Activate', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

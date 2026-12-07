import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';
import 'plans_list_data.dart';

class PlanInspectBuySheet {
  static Widget _row(String k, String v, {Color? c}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            Text(v, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: c ?? Colors.white)),
          ],
        ),
      );

  static void show(
    BuildContext context, {
    required Map<String, dynamic> tier,
    required double amount,
    required int index,
    required double availableBalance,
  }) {
    final String name = tier['name'] as String;
    final double rate = (tier['rate'] as num).toDouble();
    final Color accent = tier['color'] as Color;
    final double daily = amount * rate;
    final double net30 = daily * 30;
    bool autoRenew = false;
    bool sending = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardDark,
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
                    Text('$name Allocation #$index', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('\$${amount.toStringAsFixed(0)} USDT', style: TextStyle(color: accent, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.bgNavy, borderRadius: BorderRadius.circular(14)),
                  child: Column(
                    children: [
                      _row('Available Wallet Balance', '\$${availableBalance.toStringAsFixed(2)} USDT', c: AppColors.emeraldMint),
                      const Divider(height: 12),
                      _row('Principal Allocation', '\$${amount.toStringAsFixed(2)} USDT'),
                      _row('Daily ROI Rate', '${(rate * 100).toStringAsFixed(1)}% / Day', c: accent),
                      _row('Daily Payout Credit', '+\$${daily.toStringAsFixed(2)} USDT', c: AppColors.emeraldMint),
                      _row('30-Day Net Profit', '+\$${net30.toStringAsFixed(2)} USDT', c: AppColors.emeraldMint),
                      _row('Total Maturity Return', '\$${(amount + net30).toStringAsFixed(2)} USDT', c: AppColors.royalGold),
                      _row('Partner Referral Bonus', '${tier['ref']}'),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  '• Principal Protection: 100% locked capital returned after 30 days.\n• Hold Streak Bonus: +1% after Day 7, +2% after Day 15 (Withdraw resets streak).\n• Early Exit Policy: Cancel before Day 30 deducts prior profit + 5% fee.',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: accent,
                  title: const Text('Auto-Renew After 30 Days', style: TextStyle(fontSize: 13)),
                  value: autoRenew,
                  onChanged: (v) => setSheet(() => autoRenew = v),
                ),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: accent, foregroundColor: AppColors.bgNavy),
                    onPressed: sending
                        ? null
                        : () async {
                            if (amount > PlansListData.maxPlanCap || availableBalance < amount) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Check wallet balance or \$5,000 max limit.'), backgroundColor: AppColors.coralRed),
                              );
                              return;
                            }
                            setSheet(() => sending = true);
                            try {
                              await ApiService.postSigned('/plans/activate', {
                                'tier': name,
                                'plan_tier': name,
                                'amount': amount,
                                'auto_renew': autoRenew,
                              });
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (context.mounted) Navigator.pop(context);
                            } catch (e) {
                              if (ctx.mounted) setSheet(() => sending = false);
                            }
                          },
                    child: Text(sending ? 'Activating...' : 'Confirm & Activate $name #$index',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

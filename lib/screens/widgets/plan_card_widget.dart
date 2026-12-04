import 'package:flutter/material.dart';
import '../../core/app_config.dart';
import '../../services/api_client.dart';
import '../../services/security_service.dart';

class PlanCardWidget extends StatelessWidget {
  final Map<String, dynamic> plan;
  final VoidCallback onRefresh;

  const PlanCardWidget({super.key, required this.plan, required this.onRefresh});

  void _toast(BuildContext context, String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppConfig.coralRed : AppConfig.emeraldMint,
      ),
    );
  }

  Future<void> _withdrawProfit(BuildContext context) async {
    final pocket = double.tryParse('${plan['profit_pocket']}') ?? 0.0;
    if (pocket < 50.0) {
      _toast(context, 'Minimum withdrawal is \$50.00 (Current: \$${pocket.toStringAsFixed(2)})', isError: true);
      return;
    }

    final int streak = plan['streak_days'] ?? 0;
    final String bonusStatus = streak >= 15
        ? '+2% Hold Bonus Active'
        : (streak >= 7 ? '+1% Hold Bonus Active (${15 - streak}d to +2%)' : 'Base Rate (${7 - streak}d to +1% Bonus)');

    final bool? proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppConfig.cardDark,
        title: const Text('Account Health & Streak Preview'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Plan: ${plan['plan_tier']} (\$${plan['principal']} Principal stays active)',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Current Streak: Day $streak — $bonusStatus', style: const TextStyle(color: AppConfig.royalGold)),
            const SizedBox(height: 12),
            const Text(
              'Withdrawing profit resets ONLY this plan Hold Streak to Day 1. Your principal remains active for 30 days.',
              style: TextStyle(fontSize: 12, color: AppConfig.textSecondary),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Holding & Earn More'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Continue Withdrawal', style: TextStyle(color: AppConfig.coralRed)),
          ),
        ],
      ),
    );

    if (proceed != true) return;
    final verified = await SecurityService.authenticateBiometrics();
    if (!verified) return;

    try {
      await ApiClient.postSigned('/v1/withdraw/request', {
        'source_type': 'profit_pockets',
        'amount': pocket,
        'pockets': [
          {'plan_id': plan['id'], 'amount': pocket}
        ],
      });
      if (context.mounted) {
        _toast(context, 'Withdrawal of \$${pocket.toStringAsFixed(2)} submitted!');
        onRefresh();
      }
    } catch (e) {
      if (context.mounted) {
        _toast(context, e.toString().replaceAll('Exception: ', ''), isError: true);
      }
    }
  }

  Future<void> _cancelPlan(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppConfig.cardDark,
        title: const Text('Cancel Plan Early?'),
        content: const Text(
          'Rule #3: Cancelling within 30 days refunds remaining principal minus prior credited profit and a 5% early exit fee to your Deposit Wallet.',
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep Plan')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppConfig.coralRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm Cancel'),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    try {
      final res = await ApiClient.postSigned('/v1/plan/cancel', {'plan_id': plan['id']});
      if (context.mounted) {
        _toast(context, 'Plan cancelled. Refunded \$${res['refunded_to_deposit_wallet']} to Deposit Wallet.');
        onRefresh();
      }
    } catch (e) {
      if (context.mounted) {
        _toast(context, e.toString().replaceAll('Exception: ', ''), isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pocket = double.tryParse('${plan['profit_pocket']}') ?? 0.0;
    final streak = plan['streak_days'] ?? 0;
    final bonusPct = streak >= 15 ? 2 : (streak >= 7 ? 1 : 0);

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
                Text('${plan['plan_tier']} Plan — \$${plan['principal']}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppConfig.royalGold.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Day ${plan['cycle_day']}/30 • +$bonusPct% Bonus',
                    style: const TextStyle(color: AppConfig.royalGold, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Profit Pocket: \$${pocket.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppConfig.emeraldMint),
            ),
            Text(
              'Hold Streak: $streak Days • Auto-Renew: ${plan['auto_renew'] == true ? 'ON' : 'OFF'}',
              style: const TextStyle(fontSize: 12, color: AppConfig.textSecondary),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConfig.emeraldMint,
                      foregroundColor: AppConfig.bgNavy,
                    ),
                    onPressed: () => _withdrawProfit(context),
                    child: const Text('Withdraw Profit', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppConfig.coralRed),
                    foregroundColor: AppConfig.coralRed,
                  ),
                  onPressed: () => _cancelPlan(context),
                  child: const Text('Cancel Plan'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';

class HomePlanDialogs {
  static void showCancelDialog(
    BuildContext context, {
    required Map<String, dynamic> plan,
    required VoidCallback onDone,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text('Cancel Active Plan'),
        content: const Text(
          'Cancelling before 30 days refunds principal minus prior claimed profit and a 5% early exit fee.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Keep Plan')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.coralRed),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ApiService.postSigned('/plans/cancel', {'plan_id': plan['id']});
                onDone();
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$e'.replaceAll('Exception: ', '')), backgroundColor: AppColors.coralRed),
                  );
                }
              }
            },
            child: const Text('Confirm Cancel'),
          ),
        ],
      ),
    );
  }

  static void showTransferProfitDialog(
    BuildContext context, {
    required Map<String, dynamic> plan,
    required double profit,
    required VoidCallback onDone,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text('Claim Accrued Yield'),
        content: Text(
          'Transfer \$${profit.toStringAsFixed(4)} USDT yield to your main wallet? Note: Claiming resets your Day-7 / Day-15 hold streak bonus.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hold Streak')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldMint, foregroundColor: AppColors.bgNavy),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ApiService.postSigned('/plans/claim', {'plan_id': plan['id']});
                onDone();
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$e'.replaceAll('Exception: ', '')), backgroundColor: AppColors.coralRed),
                  );
                }
              }
            },
            child: const Text('Claim Now', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

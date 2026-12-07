import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';

class HomePlanDialogs {
  static void openProfitTransfer(BuildContext context, double profitBal, VoidCallback onSuccess) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text('Transfer Profit to Wallet'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Available Profit: \$${profitBal.toStringAsFixed(2)} USDT',
                style: const TextStyle(color: AppColors.emeraldMint, fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: ctrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Amount (USDT)', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldMint, foregroundColor: AppColors.bgNavy),
            onPressed: () async {
              final amt = double.tryParse(ctrl.text.trim()) ?? 0;
              if (amt <= 0 || amt > profitBal) return;
              Navigator.pop(ctx);
              await ApiService.postSigned('/plan/claim', {'amount': amt});
              onSuccess();
            },
            child: const Text('Transfer to Wallet', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  static void openCancelPlan(BuildContext context, List<Map<String, dynamic>> plans, VoidCallback onSuccess) {
    if (plans.isEmpty) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text('Cancel Active Plan'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: plans.length,
            itemBuilder: (_, i) {
              final p = plans[i];
              return ListTile(
                title: Text('${p['plan_tier'] ?? p['tier']} • \$${p['principal'] ?? p['amount']} USDT'),
                subtitle: const Text('Refunds principal minus prior profit & 5% fee'),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.coralRed),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await ApiService.postSigned('/plan/cancel', {'plan_id': p['id']});
                    onSuccess();
                  },
                  child: const Text('Cancel'),
                ),
              );
            },
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
      ),
    );
  }
}

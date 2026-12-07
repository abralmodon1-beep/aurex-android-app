import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class HomeProfitCard extends StatelessWidget {
  final double profit;
  final VoidCallback onWithdrawProfit;

  const HomeProfitCard({
    super.key,
    required this.profit,
    required this.onWithdrawProfit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.emeraldMint.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.trending_up, size: 16, color: AppColors.emeraldMint),
              SizedBox(width: 6),
              Text('Withdrawable Profit', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 8),
          Text('\$${profit.toStringAsFixed(4)}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.emeraldMint)),
          const Text('Accrued Plan Yield', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 32,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.emeraldMint,
                foregroundColor: AppColors.bgNavy,
                padding: EdgeInsets.zero,
              ),
              onPressed: onWithdrawProfit,
              child: const Text('Withdraw Profit', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

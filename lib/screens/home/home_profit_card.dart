import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class HomeProfitCard extends StatelessWidget {
  final double profit;
  final VoidCallback onTapYield;

  const HomeProfitCard({
    super.key,
    required this.profit,
    required this.onTapYield,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTapYield,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.cardDark, AppColors.emeraldMint.withValues(alpha: 0.14)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.emeraldMint.withValues(alpha: 0.45)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldMint.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.trending_up, color: AppColors.emeraldMint, size: 15),
                ),
                const SizedBox(width: 7),
                const Expanded(
                  child: Text(
                    'Profit',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '\$${profit.toStringAsFixed(4)}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.emeraldMint),
            ),
            const SizedBox(height: 3),
            const Text(
              'Live Plan Profit',
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.emeraldMint,
                  foregroundColor: AppColors.bgNavy,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: onTapYield,
                child: const Text('Withdraw Profit', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

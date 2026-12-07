import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class HomeCapitalCard extends StatelessWidget {
  final double capital;
  final int count;
  final VoidCallback onTapPlans;

  const HomeCapitalCard({
    super.key,
    required this.capital,
    required this.count,
    required this.onTapPlans,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTapPlans,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.cardDark, AppColors.royalGold.withValues(alpha: 0.12)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.royalGold.withValues(alpha: 0.45)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: AppColors.royalGold.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.pie_chart_outline, color: AppColors.royalGold, size: 15),
                ),
                const SizedBox(width: 7),
                const Expanded(
                  child: Text(
                    'Active Plans',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '\$${capital.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 3),
            Text(
              '$count Active Plan(s)',
              style: const TextStyle(fontSize: 11, color: AppColors.royalGold, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.royalGold.withValues(alpha: 0.75)),
                  foregroundColor: AppColors.royalGold,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: onTapPlans,
                child: const Text('View Plans', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class HomeCapitalCard extends StatelessWidget {
  final double capital;
  final int count;
  final VoidCallback onCancel;

  const HomeCapitalCard({
    super.key,
    required this.capital,
    required this.count,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.layers, size: 16, color: AppColors.royalGold),
              SizedBox(width: 6),
              Text('Active Plan Capital', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 8),
          Text('\$${capital.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text('$count Running Vault(s)', style: const TextStyle(color: AppColors.royalGold, fontSize: 11)),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 32,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.coralRed),
                foregroundColor: AppColors.coralRed,
                padding: EdgeInsets.zero,
              ),
              onPressed: onCancel,
              child: const Text('Cancel Plan', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

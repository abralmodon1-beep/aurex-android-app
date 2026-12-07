import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class HomeBalanceBox extends StatelessWidget {
  final double totalBalance;
  final double availableBalance;
  final VoidCallback onHistory;
  final VoidCallback onClaim;
  final VoidCallback onDeposit;
  final VoidCallback onWithdraw;

  const HomeBalanceBox({
    super.key,
    required this.totalBalance,
    required this.availableBalance,
    required this.onHistory,
    required this.onClaim,
    required this.onDeposit,
    required this.onWithdraw,
  });

  Widget _chip(String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF162136), Color(0xFF101827)]),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.emeraldMint.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Wallet Balance', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              Row(
                children: [
                  _chip('History', AppColors.emeraldMint, onHistory),
                  const SizedBox(width: 6),
                  _chip('Claim', AppColors.royalGold, onClaim),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('\$${totalBalance.toStringAsFixed(2)}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          Text('Available to Withdraw: \$${availableBalance.toStringAsFixed(2)} USDT',
              style: const TextStyle(color: AppColors.emeraldMint, fontSize: 11, fontWeight: FontWeight.w600)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emeraldMint,
                    foregroundColor: AppColors.bgNavy,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: onDeposit,
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('Deposit', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.royalGold),
                    foregroundColor: AppColors.royalGold,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: onWithdraw,
                  icon: const Icon(Icons.outbox_outlined, size: 18),
                  label: const Text('Withdraw', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

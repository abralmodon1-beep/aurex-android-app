import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class MemberRankBadge extends StatelessWidget {
  final String rank;
  const MemberRankBadge({super.key, required this.rank});

  @override
  Widget build(BuildContext context) {
    final lower = rank.toLowerCase();
    Color color = AppColors.emeraldMint;
    if (lower.contains('diamond') || lower.contains('vip')) {
      color = Colors.purpleAccent;
    } else if (lower.contains('gold')) {
      color = AppColors.royalGold;
    } else if (lower.contains('platinum')) {
      color = Colors.cyanAccent;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        rank.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}

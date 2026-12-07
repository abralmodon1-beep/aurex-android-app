import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class HomeAlertBanner extends StatelessWidget {
  final List<Map<String, dynamic>> deposits;
  const HomeAlertBanner({super.key, required this.deposits});

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic>? banner;
    for (final d in deposits) {
      final st = '${d['status'] ?? ''}'.toLowerCase();
      if (st == 'pending' || st == 'processing') {
        banner = {'text': 'Deposit Processing (\$${d['credited_amount'] ?? d['expected_amount']} USDT) • Verifying...', 'rej': false};
        break;
      }
      if (st == 'rejected') {
        final dt = DateTime.tryParse('${d['updated_at'] ?? d['created_at'] ?? ''}');
        if (dt != null && DateTime.now().difference(dt).inHours < 12) {
          banner = {'text': 'Deposit Rejected (\$${d['credited_amount'] ?? d['expected_amount']} USDT) • Contact Support', 'rej': true};
          break;
        }
      }
    }
    if (banner == null) return const SizedBox.shrink();
    final isRej = banner['rej'] == true;
    final col = isRej ? AppColors.coralRed : AppColors.royalGold;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: col.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: col),
      ),
      child: Row(
        children: [
          Icon(isRej ? Icons.error_outline : Icons.sync, size: 16, color: col),
          const SizedBox(width: 8),
          Expanded(child: Text(banner['text'], style: TextStyle(color: col, fontSize: 12, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }
}

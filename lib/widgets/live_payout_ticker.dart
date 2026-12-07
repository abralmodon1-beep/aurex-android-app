import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class LivePayoutTickerCard extends StatefulWidget {
  const LivePayoutTickerCard({super.key});

  @override
  State<LivePayoutTickerCard> createState() => _LivePayoutTickerCardState();
}

class _LivePayoutTickerCardState extends State<LivePayoutTickerCard> {
  final _rng = Random();
  late Timer _timer;
  String _entry = 'AX-84920 • Withdrew \$420.00 USDT (BEP20) • Verified';

  static const _rails = ['TRC20', 'BEP20', 'Raast', 'IBAN'];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      final id = 10000 + _rng.nextInt(89999);
      final amt = (50 + _rng.nextInt(2450)).toStringAsFixed(2);
      final rail = _rails[_rng.nextInt(_rails.length)];
      setState(() => _entry = 'AX-$id • Payout \$$amt USDT ($rail) • Settled');
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.emeraldMint.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_outlined, color: AppColors.emeraldMint, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _entry,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

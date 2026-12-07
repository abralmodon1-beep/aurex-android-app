import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'member_rank_badge.dart';

class LivePayoutTickerCard extends StatefulWidget {
  const LivePayoutTickerCard({super.key});

  @override
  State<LivePayoutTickerCard> createState() => _LivePayoutTickerCardState();
}

class _LivePayoutTickerCardState extends State<LivePayoutTickerCard> {
  final _rng = Random();
  Timer? _timer;

  static const _entries = [
    {'flag': '🇵🇰', 'name': 'Bilal M. (AX-8834)', 'rank': 'Silver Pro', 'dep': '50.00', 'wd': '210.00', 'net': 'TRC20'},
    {'flag': '🇦🇪', 'name': 'Saad F. (AX-6192)', 'rank': 'Gold VIP', 'dep': '500.00', 'wd': '1,368.00', 'net': 'BEP20'},
    {'flag': '🇸🇦', 'name': 'Tariq A. (AX-4029)', 'rank': 'Diamond VIP', 'dep': '2,000.00', 'wd': '840.00', 'net': 'TRC20'},
    {'flag': '🇬🇧', 'name': 'Zain K. (AX-7741)', 'rank': 'Gold VIP', 'dep': '1,000.00', 'wd': '495.00', 'net': 'BEP20'},
    {'flag': '🇵🇰', 'name': 'Usman R. (AX-9105)', 'rank': 'Silver Pro', 'dep': '200.00', 'wd': '320.00', 'net': 'TRC20'},
    {'flag': '🇶🇦', 'name': 'Hamza S. (AX-3381)', 'rank': 'Platinum', 'dep': '1,500.00', 'wd': '1,120.00', 'net': 'BEP20'},
  ];

  int _depIdx = 0;
  int _wdIdx = 1;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      setState(() {
        _depIdx = _rng.nextInt(_entries.length);
        _wdIdx = (_depIdx + 1 + _rng.nextInt(_entries.length - 1)) % _entries.length;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _buildFeedCard({
    required String title,
    required Color accent,
    required Map<String, String> item,
    required String amount,
    required String actionText,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.bolt, color: accent, size: 18),
                  const SizedBox(width: 6),
                  Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: accent.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(10)),
                child: Text('● LIVE', style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${item['flag']} ${item['name']}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              Text('\$$amount USDT', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: accent)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              MemberRankBadge(rank: item['rank']!),
              Text('${item['net']} • $actionText', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final depItem = _entries[_depIdx];
    final wdItem = _entries[_wdIdx];
    return Column(
      children: [
        _buildFeedCard(
          title: 'Live Vault Deposits Credited',
          accent: AppColors.emeraldMint,
          item: depItem,
          amount: depItem['dep']!,
          actionText: 'Credited 2m ago',
        ),
        const SizedBox(height: 12),
        _buildFeedCard(
          title: 'Live Withdrawals Settled',
          accent: AppColors.royalGold,
          item: wdItem,
          amount: wdItem['wd']!,
          actionText: 'Settled 3m ago',
        ),
      ],
    );
  }
}

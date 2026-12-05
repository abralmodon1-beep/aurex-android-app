import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/app_config.dart';

class MemberRankBadge extends StatelessWidget {
  final String rank;
  const MemberRankBadge({super.key, required this.rank});

  @override
  Widget build(BuildContext context) {
    Color color = const Color(0xFFD0D8E8);
    IconData icon = Icons.shield_outlined;
    if (rank.contains('Diamond') || rank.contains('VIP')) {
      color = const Color(0xFFB794F4);
      icon = Icons.diamond_rounded;
    } else if (rank.contains('Platinum')) {
      color = AppConfig.emeraldMint;
      icon = Icons.auto_awesome_rounded;
    } else if (rank.contains('Gold')) {
      color = AppConfig.royalGold;
      icon = Icons.workspace_premium_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(rank.toUpperCase(), style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class TopRankMembersCard extends StatelessWidget {
  const TopRankMembersCard({super.key});

  static const List<Map<String, String>> _leaders = [
    {'name': 'Tariq M. (AX-9041)', 'rank': 'Diamond VIP', 'capital': '\$18,500', 'profit': '+\$3,420'},
    {'name': 'Zainab K. (AX-4412)', 'rank': 'Diamond VIP', 'capital': '\$12,000', 'profit': '+\$2,160'},
    {'name': 'Usman R. (AX-7783)', 'rank': 'Platinum', 'capital': '\$6,500', 'profit': '+\$1,140'},
    {'name': 'Bilal H. (AX-3190)', 'rank': 'Gold', 'capital': '\$3,200', 'profit': '+\$580'},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppConfig.cardDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppConfig.royalGold.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.emoji_events_rounded, color: AppConfig.royalGold, size: 20),
                  SizedBox(width: 8),
                  Text('Top Rank Members', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ],
              ),
              Text('VERIFIED DESK', style: TextStyle(color: AppConfig.royalGold, fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
          const Divider(height: 18),
          ..._leaders.asMap().entries.map((entry) {
            final idx = entry.key + 1;
            final m = entry.value;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: AppConfig.royalGold.withOpacity(0.18),
                    child: Text('#$idx', style: const TextStyle(color: AppConfig.royalGold, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m['name']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        const SizedBox(height: 2),
                        MemberRankBadge(rank: m['rank']!),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(m['capital']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      Text(m['profit']!, style: const TextStyle(color: AppConfig.emeraldMint, fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class LivePayoutTickerCard extends StatefulWidget {
  const LivePayoutTickerCard({super.key});

  @override
  State<LivePayoutTickerCard> createState() => _LivePayoutTickerCardState();
}

class _LivePayoutTickerCardState extends State<LivePayoutTickerCard> {
  int _index = 0;
  Timer? _timer;

  static const List<Map<String, String>> _payouts = [
    {'user': 'Hamza S. (AX-8120)', 'rank': 'Diamond VIP', 'amount': '\$1,250.00 USDT', 'net': 'TRC20 • Settled Just Now'},
    {'user': 'Ayesha N. (AX-5534)', 'rank': 'Platinum', 'amount': '\$480.00 USDT', 'net': 'BEP20 • Settled 1m ago'},
    {'user': 'Kamran A. (AX-6912)', 'rank': 'Gold', 'amount': '\$310.00 USDT', 'net': 'TRC20 • Settled 2m ago'},
    {'user': 'Faisal M. (AX-2098)', 'rank': 'Diamond VIP', 'amount': '\$2,400.00 USDT', 'net': 'BEP20 • Settled 4m ago'},
    {'user': 'Sana T. (AX-9401)', 'rank': 'Silver', 'amount': '\$145.00 USDT', 'net': 'TRC20 • Settled 5m ago'},
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted) setState(() => _index = (_index + 1) % _payouts.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = _payouts[_index];
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF10241F), Color(0xFF121A2A)]),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppConfig.emeraldMint.withOpacity(0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.bolt_rounded, color: AppConfig.emeraldMint, size: 18),
                  SizedBox(width: 6),
                  Text('Live Withdrawals Settled', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppConfig.emeraldMint.withOpacity(0.18), borderRadius: BorderRadius.circular(10)),
                child: const Text('● LIVE', style: TextStyle(color: AppConfig.emeraldMint, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: Row(
              key: ValueKey(_index),
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item['user']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 4),
                    MemberRankBadge(rank: item['rank']!),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(item['amount']!, style: const TextStyle(color: AppConfig.emeraldMint, fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 3),
                    Text(item['net']!, style: const TextStyle(color: AppConfig.textSecondary, fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

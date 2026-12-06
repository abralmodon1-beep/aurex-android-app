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
    {'name': '🇵🇰 Tariq M. (AX-9041)', 'rank': 'Diamond VIP', 'capital': '\$18,500', 'profit': '+\$3,420'},
    {'name': '🇵🇰 Zainab K. (AX-4412)', 'rank': 'Diamond VIP', 'capital': '\$12,000', 'profit': '+\$2,160'},
    {'name': '🇦🇪 Omar A. (AX-7783)', 'rank': 'Platinum', 'capital': '\$6,500', 'profit': '+\$1,140'},
    {'name': '🇵🇰 Bilal H. (AX-3190)', 'rank': 'Gold', 'capital': '\$3,200', 'profit': '+\$580'},
    {'name': '🇬🇧 Liam W. (AX-1129)', 'rank': 'Gold', 'capital': '\$2,800', 'profit': '+\$490'},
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
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AppConfig.royalGold.withOpacity(0.18),
                    child: Text('#$idx', style: const TextStyle(color: AppConfig.royalGold, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m['name']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 3),
                        MemberRankBadge(rank: m['rank']!),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(m['capital']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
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

  static const List<Map<String, String>> _feed = [
    {'user': 'Ali R. (AX-4102)', 'flag': '🇵🇰', 'rank': 'Silver', 'type': 'LIVE DEPOSIT', 'amount': '+\$65.00 USDT', 'net': 'TRC20 • Just Now'},
    {'user': 'Sana T. (AX-9401)', 'flag': '🇵🇰', 'rank': 'Silver', 'type': 'LIVE WITHDRAWAL', 'amount': '-\$85.00 USDT', 'net': 'BEP20 • 1m ago'},
    {'user': 'Usman K. (AX-3321)', 'flag': '🇵🇰', 'rank': 'Gold', 'type': 'LIVE DEPOSIT', 'amount': '+\$120.00 USDT', 'net': 'TRC20 • 1m ago'},
    {'user': 'Rashid M. (AX-7812)', 'flag': '🇦🇪', 'rank': 'Gold', 'type': 'LIVE WITHDRAWAL', 'amount': '-\$550.00 USDT', 'net': 'BEP20 • 2m ago'},
    {'user': 'Hina B. (AX-2910)', 'flag': '🇵🇰', 'rank': 'Silver', 'type': 'LIVE DEPOSIT', 'amount': '+\$50.00 USDT', 'net': 'BEP20 • 2m ago'},
    {'user': 'Hamza S. (AX-8120)', 'flag': '🇵🇰', 'rank': 'Diamond VIP', 'type': 'LIVE WITHDRAWAL', 'amount': '-\$2,400.00 USDT', 'net': 'TRC20 • 3m ago'},
    {'user': 'Bilal A. (AX-6019)', 'flag': '🇵🇰', 'rank': 'Silver', 'type': 'LIVE WITHDRAWAL', 'amount': '-\$75.00 USDT', 'net': 'TRC20 • 3m ago'},
    {'user': 'Zoya N. (AX-5534)', 'flag': '🇵🇰', 'rank': 'Platinum', 'type': 'LIVE DEPOSIT', 'amount': '+\$480.00 USDT', 'net': 'BEP20 • 4m ago'},
    {'user': 'Farhan J. (AX-1184)', 'flag': '🇵🇰', 'rank': 'Silver', 'type': 'LIVE DEPOSIT', 'amount': '+\$100.00 USDT', 'net': 'TRC20 • 4m ago'},
    {'user': 'Arif H. (AX-9023)', 'flag': '🇸🇦', 'rank': 'Silver', 'type': 'LIVE WITHDRAWAL', 'amount': '-\$95.00 USDT', 'net': 'BEP20 • 5m ago'},
    {'user': 'Nadia K. (AX-4490)', 'flag': '🇵🇰', 'rank': 'Silver', 'type': 'LIVE DEPOSIT', 'amount': '+\$150.00 USDT', 'net': 'BEP20 • 5m ago'},
    {'user': 'Kamran A. (AX-6912)', 'flag': '🇵🇰', 'rank': 'Gold', 'type': 'LIVE WITHDRAWAL', 'amount': '-\$320.00 USDT', 'net': 'TRC20 • 6m ago'},
    {'user': 'Oliver B. (AX-8841)', 'flag': '🇬🇧', 'rank': 'Platinum', 'type': 'LIVE DEPOSIT', 'amount': '+\$750.00 USDT', 'net': 'BEP20 • 6m ago'},
    {'user': 'Imran Z. (AX-3740)', 'flag': '🇵🇰', 'rank': 'Silver', 'type': 'LIVE WITHDRAWAL', 'amount': '-\$60.00 USDT', 'net': 'TRC20 • 7m ago'},
    {'user': 'Mahnoor F. (AX-7192)', 'flag': '🇵🇰', 'rank': 'Silver', 'type': 'LIVE DEPOSIT', 'amount': '+\$90.00 USDT', 'net': 'BEP20 • 7m ago'},
    {'user': 'Faisal M. (AX-2098)', 'flag': '🇵🇰', 'rank': 'Diamond VIP', 'type': 'LIVE DEPOSIT', 'amount': '+\$3,100.00 USDT', 'net': 'TRC20 • 8m ago'},
    {'user': 'Daniyal R. (AX-5120)', 'flag': '🇵🇰', 'rank': 'Silver', 'type': 'LIVE WITHDRAWAL', 'amount': '-\$110.00 USDT', 'net': 'BEP20 • 8m ago'},
    {'user': 'Mei L. (AX-6631)', 'flag': '🇲🇾', 'rank': 'Gold', 'type': 'LIVE DEPOSIT', 'amount': '+\$140.00 USDT', 'net': 'TRC20 • 9m ago'},
    {'user': 'Saad P. (AX-9914)', 'flag': '🇵🇰', 'rank': 'Silver', 'type': 'LIVE WITHDRAWAL', 'amount': '-\$70.00 USDT', 'net': 'BEP20 • 9m ago'},
    {'user': 'Amina Q. (AX-1409)', 'flag': '🇵🇰', 'rank': 'Silver', 'type': 'LIVE DEPOSIT', 'amount': '+\$115.00 USDT', 'net': 'TRC20 • 10m ago'},
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted) setState(() => _index = (_index + 1) % _feed.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = _feed[_index];
    final isDep = item['type'] == 'LIVE DEPOSIT';
    final accent = isDep ? AppConfig.royalGold : AppConfig.emeraldMint;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF10241F), Color(0xFF121A2A)]),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withOpacity(0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(isDep ? Icons.arrow_downward_rounded : Icons.bolt_rounded, color: accent, size: 18),
                  const SizedBox(width: 6),
                  Text(isDep ? 'Live Deposits Settled' : 'Live Withdrawals Settled',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: accent.withOpacity(0.18), borderRadius: BorderRadius.circular(10)),
                child: Text('● LIVE', style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.bold)),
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
                    Row(
                      children: [
                        Text(item['flag']!, style: const TextStyle(fontSize: 14)),
                        const SizedBox(width: 6),
                        MemberRankBadge(rank: item['rank']!),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(item['amount']!, style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 15)),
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

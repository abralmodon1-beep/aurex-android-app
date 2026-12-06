import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/app_config.dart';

class MemberRankBadge extends StatelessWidget {
  final String rank;
  const MemberRankBadge({super.key, required this.rank});

  @override
  Widget build(BuildContext context) {
    final isGold = rank.toLowerCase().contains('gold') ||
        rank.toLowerCase().contains('vip') ||
        rank.toLowerCase().contains('diamond');
    final color = isGold ? AppConfig.royalGold : AppConfig.emeraldMint;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        rank.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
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
  final _rng = Random();
  Timer? _timer;
  late Map<String, String> _currentDeposit;
  late Map<String, String> _currentWithdrawal;

  static const List<Map<String, String>> _pkUsers = [
    {'flag': '🇵🇰', 'name': 'Faisal M.', 'id': 'AX-2098', 'tier': 'DIAMOND VIP'},
    {'flag': '🇵🇰', 'name': 'Hamza K.', 'id': 'AX-4812', 'tier': 'PLATINUM VIP'},
    {'flag': '🇵🇰', 'name': 'Ayesha R.', 'id': 'AX-7391', 'tier': 'GOLD ELITE'},
    {'flag': '🇵🇰', 'name': 'Usman T.', 'id': 'AX-5120', 'tier': 'PLATINUM VIP'},
    {'flag': '🇵🇰', 'name': 'Bilal M.', 'id': 'AX-8834', 'tier': 'GOLD ELITE'},
    {'flag': '🇵🇰', 'name': 'Zainab S.', 'id': 'AX-3904', 'tier': 'DIAMOND VIP'},
    {'flag': '🇵🇰', 'name': 'Tariq A.', 'id': 'AX-6421', 'tier': 'SILVER PRO'},
    {'flag': '🇵🇰', 'name': 'Hina N.', 'id': 'AX-9105', 'tier': 'GOLD ELITE'},
  ];

  static const List<Map<String, String>> _asiaUsers = [
    {'flag': '🇦🇪', 'name': 'Omar A.', 'id': 'AX-1184', 'tier': 'DIAMOND VIP'},
    {'flag': '🇸🇦', 'name': 'Faisal H.', 'id': 'AX-3309', 'tier': 'PLATINUM VIP'},
    {'flag': '🇮🇳', 'name': 'Rohan V.', 'id': 'AX-6750', 'tier': 'GOLD ELITE'},
    {'flag': '🇲🇾', 'name': 'Amina Z.', 'id': 'AX-8240', 'tier': 'SILVER PRO'},
  ];

  static const List<Map<String, String>> _euUsers = [
    {'flag': '🇬🇧', 'name': 'Oliver W.', 'id': 'AX-1042', 'tier': 'DIAMOND VIP'},
    {'flag': '🇩🇪', 'name': 'Lukas M.', 'id': 'AX-2976', 'tier': 'PLATINUM VIP'},
  ];

  Map<String, String> _randomUser() {
    final roll = _rng.nextInt(100);
    if (roll < 80) return _pkUsers[_rng.nextInt(_pkUsers.length)];
    if (roll < 95) return _asiaUsers[_rng.nextInt(_asiaUsers.length)];
    return _euUsers[_rng.nextInt(_euUsers.length)];
  }

  Map<String, String> _makeTickerItem(bool isDeposit) {
    final u = _randomUser();
    final amt = isDeposit
        ? ['250.00', '500.00', '1,000.00', '1,500.00', '3,000.00', '5,000.00'][_rng.nextInt(6)]
        : ['120.00', '350.00', '840.00', '1,250.00', '2,400.00', '4,100.00'][_rng.nextInt(6)];
    final net = _rng.nextBool() ? 'BEP20' : 'TRC20';
    final mins = _rng.nextInt(5) + 1;
    return {
      'flag': u['flag']!,
      'name': u['name']!,
      'id': u['id']!,
      'tier': u['tier']!,
      'amount': '\$$amt USDT',
      'sub': isDeposit ? '$net • Credited ${mins}m ago' : '$net • Settled ${mins}m ago',
    };
  }

  @override
  void initState() {
    super.initState();
    _currentDeposit = _makeTickerItem(true);
    _currentWithdrawal = _makeTickerItem(false);
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      setState(() {
        _currentDeposit = _makeTickerItem(true);
        _currentWithdrawal = _makeTickerItem(false);
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
  Widget _buildSingleTickerCard(String title, Color accent, Map<String, String> item) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [accent.withOpacity(0.14), AppConfig.cardDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withOpacity(0.45), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.bolt_rounded, color: accent, size: 20),
                  const SizedBox(width: 6),
                  Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 7, height: 7, decoration: BoxDecoration(color: accent, shape: BoxShape.circle)),
                    const SizedBox(width: 5),
                    Text('LIVE', style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: Row(
              key: ValueKey('${item['id']}_${item['amount']}'),
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item['flag']} ${item['name']} (${item['id']})',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.diamond_outlined, size: 12, color: Colors.white70),
                            const SizedBox(width: 5),
                            Text(
                              item['tier']!,
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white70, letterSpacing: 0.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      item['amount']!,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: accent),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item['sub']!,
                      style: const TextStyle(fontSize: 11, color: AppConfig.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildSingleTickerCard('Live Vault Deposits Credited', AppConfig.emeraldMint, _currentDeposit),
        const SizedBox(height: 12),
        _buildSingleTickerCard('Live Withdrawals Settled', AppConfig.royalGold, _currentWithdrawal),
      ],
    );
  }
}

class TopRankMembersCard extends StatelessWidget {
  const TopRankMembersCard({super.key});

  static const List<Map<String, String>> _leaders = [
    {'rank': '#1', 'flag': '🇵🇰', 'name': 'Sheikh Daniyal R.', 'country': 'Pakistan', 'tier': 'DIAMOND VIP', 'volume': '\$148,500'},
    {'rank': '#2', 'flag': '🇵🇰', 'name': 'Chaudhry Tariq M.', 'country': 'Pakistan', 'tier': 'PLATINUM VIP', 'volume': '\$112,800'},
    {'rank': '#3', 'flag': '🇦🇪', 'name': 'Al-Maktoum Vaults', 'country': 'UAE', 'tier': 'PLATINUM VIP', 'volume': '\$96,400'},
    {'rank': '#4', 'flag': '🇵🇰', 'name': 'Malik Usman K.', 'country': 'Pakistan', 'tier': 'GOLD ELITE', 'volume': '\$74,200'},
    {'rank': '#5', 'flag': '🇵🇰', 'name': 'Zainab Siddiqui', 'country': 'Pakistan', 'tier': 'GOLD ELITE', 'volume': '\$68,900'},
    {'rank': '#6', 'flag': '🇬🇧', 'name': 'Harrison Capital UK', 'country': 'UK', 'tier': 'GOLD ELITE', 'volume': '\$61,400'},
    {'rank': '#7', 'flag': '🇵🇰', 'name': 'Hamza Khalid', 'country': 'Pakistan', 'tier': 'SILVER PRO', 'volume': '\$49,200'},
    {'rank': '#8', 'flag': '🇸🇦', 'name': 'Faisal Al-Harbi', 'country': 'Saudi Arabia', 'tier': 'SILVER PRO', 'volume': '\$42,750'},
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppConfig.cardDark,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppConfig.royalGold.withOpacity(0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.emoji_events, color: AppConfig.royalGold, size: 22),
                      SizedBox(width: 8),
                      Text('Top Rank Leaderboard', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppConfig.emeraldMint.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      '1,280+ ACTIVE USERS',
                      style: TextStyle(color: AppConfig.emeraldMint, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Verified global vault partners ranked by active liquidity.',
                style: TextStyle(color: AppConfig.textSecondary, fontSize: 12),
              ),
              const Divider(height: 20),
              ..._leaders.map((m) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 28,
                          child: Text(m['rank']!,
                              style: const TextStyle(color: AppConfig.royalGold, fontWeight: FontWeight.bold, fontSize: 13)),
                        ),
                        Text(m['flag']!, style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${m['name']} (${m['country']})',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              Text(m['tier']!,
                                  style: const TextStyle(color: AppConfig.emeraldMint, fontSize: 10, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Text(m['volume']!,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ],
    );
  }
}

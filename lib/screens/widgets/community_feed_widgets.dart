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
  int _activeMembersCount = 1284;
  final List<Map<String, String>> _liveDeposits = [];
  final List<Map<String, String>> _liveWithdrawals = [];

  static const List<Map<String, String>> _topLeaders = [
    {'rank': '#1', 'flag': '🇵🇰', 'name': 'Sheikh Daniyal R.', 'tier': 'DIAMOND VIP', 'volume': '\$148,500'},
    {'rank': '#2', 'flag': '🇵🇰', 'name': 'Chaudhry Tariq M.', 'tier': 'PLATINUM VIP', 'volume': '\$112,800'},
    {'rank': '#3', 'flag': '🇦🇪', 'name': 'Al-Maktoum Vaults', 'tier': 'PLATINUM VIP', 'volume': '\$96,400'},
    {'rank': '#4', 'flag': '🇵🇰', 'name': 'Malik Usman K.', 'tier': 'GOLD ELITE', 'volume': '\$74,200'},
    {'rank': '#5', 'flag': '🇬🇧', 'name': 'Harrison Capital UK', 'tier': 'GOLD ELITE', 'volume': '\$61,900'},
  ];

  static const List<Map<String, String>> _pkUsers = [
    {'flag': '🇵🇰', 'name': 'Hamza K.', 'country': 'Pakistan'},
    {'flag': '🇵🇰', 'name': 'Ayesha R.', 'country': 'Pakistan'},
    {'flag': '🇵🇰', 'name': 'Usman T.', 'country': 'Pakistan'},
    {'flag': '🇵🇰', 'name': 'Bilal M.', 'country': 'Pakistan'},
    {'flag': '🇵🇰', 'name': 'Zainab S.', 'country': 'Pakistan'},
    {'flag': '🇵🇰', 'name': 'Tariq A.', 'country': 'Pakistan'},
    {'flag': '🇵🇰', 'name': 'Hina N.', 'country': 'Pakistan'},
    {'flag': '🇵🇰', 'name': 'Kamran J.', 'country': 'Pakistan'},
  ];

  static const List<Map<String, String>> _asiaUsers = [
    {'flag': '🇦🇪', 'name': 'Omar A.', 'country': 'UAE'},
    {'flag': '🇸🇦', 'name': 'Faisal H.', 'country': 'Saudi Arabia'},
    {'flag': '🇮🇳', 'name': 'Rohan V.', 'country': 'India'},
    {'flag': '🇲🇾', 'name': 'Amina Z.', 'country': 'Malaysia'},
  ];

  static const List<Map<String, String>> _euUsers = [
    {'flag': '🇬🇧', 'name': 'Oliver W.', 'country': 'UK'},
    {'flag': '🇩🇪', 'name': 'Lukas M.', 'country': 'Germany'},
  ];

  Map<String, String> _randomUser() {
    final roll = _rng.nextInt(100);
    if (roll < 80) return _pkUsers[_rng.nextInt(_pkUsers.length)];
    if (roll < 95) return _asiaUsers[_rng.nextInt(_asiaUsers.length)];
    return _euUsers[_rng.nextInt(_euUsers.length)];
  }

  Map<String, String> _makeEntry(bool isDeposit) {
    final u = _randomUser();
    final amt = isDeposit
        ? [100, 250, 500, 1000, 1500, 3000][_rng.nextInt(6)]
        : [65, 120, 240, 480, 950, 1800][_rng.nextInt(6)];
    final net = _rng.nextBool() ? 'TRC20' : 'BEP20';
    return {
      'flag': u['flag']!,
      'name': u['name']!,
      'country': u['country']!,
      'amount': '\$$amt.00',
      'net': net,
      'time': '${_rng.nextInt(9) + 1}s ago',
    };
  }

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 4; i++) {
      _liveDeposits.add(_makeEntry(true));
      _liveWithdrawals.add(_makeEntry(false));
    }
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      setState(() {
        _activeMembersCount += _rng.nextBool() ? 1 : 0;
        _liveDeposits.insert(0, _makeEntry(true));
        if (_liveDeposits.length > 4) _liveDeposits.removeLast();
        _liveWithdrawals.insert(0, _makeEntry(false));
        if (_liveWithdrawals.length > 4) _liveWithdrawals.removeLast();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
  Widget _buildTopRankBox() {
    return Container(
      padding: const EdgeInsets.all(14),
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
                  Icon(Icons.emoji_events, color: AppConfig.royalGold, size: 19),
                  SizedBox(width: 8),
                  Text('Top Rank Vault Leaders', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppConfig.emeraldMint.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '1,000+ USERS ($_activeMembersCount)',
                  style: const TextStyle(color: AppConfig.emeraldMint, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const Divider(height: 18),
          ..._topLeaders.map((leader) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Container(
                      width: 26,
                      alignment: Alignment.center,
                      child: Text(leader['rank']!,
                          style: const TextStyle(color: AppConfig.royalGold, fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                    Text(leader['flag']!, style: const TextStyle(fontSize: 17)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(leader['name']!, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                          Text(leader['tier']!, style: const TextStyle(color: AppConfig.emeraldMint, fontSize: 10, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    Text(leader['volume']!,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildBox(String title, IconData icon, Color accent, List<Map<String, String>> items, String tag) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppConfig.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: accent, size: 18),
                  const SizedBox(width: 8),
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: accent.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                child: Text(tag, style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const Divider(height: 18),
          ...items.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Text(item['flag']!, style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${item['name']} (${item['country']})',
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                          Text('${item['net']} • ${item['time']}',
                              style: const TextStyle(color: AppConfig.textSecondary, fontSize: 10)),
                        ],
                      ),
                    ),
                    Text(item['amount']!,
                        style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildTopRankBox(),
        const SizedBox(height: 14),
        _buildBox('Live Vault Deposits', Icons.arrow_downward_rounded, AppConfig.emeraldMint, _liveDeposits, 'CREDITED'),
        const SizedBox(height: 14),
        _buildBox('Live Global Withdrawals', Icons.arrow_upward_rounded, AppConfig.royalGold, _liveWithdrawals, 'PAID OUT'),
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

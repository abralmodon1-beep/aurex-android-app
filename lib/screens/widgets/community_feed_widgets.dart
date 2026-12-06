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
    {'flag': '🇵🇰', 'name': 'Hamza K.', 'id': 'AX-4812'},
    {'flag': '🇵🇰', 'name': 'Ayesha R.', 'id': 'AX-7391'},
    {'flag': '🇵🇰', 'name': 'Usman T.', 'id': 'AX-5120'},
    {'flag': '🇵🇰', 'name': 'Bilal M.', 'id': 'AX-8834'},
    {'flag': '🇵🇰', 'name': 'Zainab S.', 'id': 'AX-3904'},
    {'flag': '🇵🇰', 'name': 'Tariq A.', 'id': 'AX-6421'},
    {'flag': '🇵🇰', 'name': 'Hina N.', 'id': 'AX-9105'},
    {'flag': '🇵🇰', 'name': 'Kamran J.', 'id': 'AX-2749'},
    {'flag': '🇵🇰', 'name': 'Faisal M.', 'id': 'AX-2098'},
    {'flag': '🇵🇰', 'name': 'Saad F.', 'id': 'AX-6192'},
  ];

  static const List<Map<String, String>> _asiaUsers = [
    {'flag': '🇦🇫', 'name': 'Ahmad Z.', 'id': 'AX-1401'},
    {'flag': '🇦🇲', 'name': 'Arman H.', 'id': 'AX-1402'},
    {'flag': '🇦🇿', 'name': 'Elvin M.', 'id': 'AX-1403'},
    {'flag': '🇧🇭', 'name': 'Khalid A.', 'id': 'AX-1404'},
    {'flag': '🇧🇩', 'name': 'Tanvir R.', 'id': 'AX-1405'},
    {'flag': '🇧🇹', 'name': 'Dorji W.', 'id': 'AX-1406'},
    {'flag': '🇧🇳', 'name': 'Hafiz Y.', 'id': 'AX-1407'},
    {'flag': '🇰🇭', 'name': 'Sokha C.', 'id': 'AX-1408'},
    {'flag': '🇨🇳', 'name': 'Wei L.', 'id': 'AX-1409'},
    {'flag': '🇨🇾', 'name': 'Nikos P.', 'id': 'AX-1410'},
    {'flag': '🇬🇪', 'name': 'Giorgi K.', 'id': 'AX-1411'},
    {'flag': '🇮🇳', 'name': 'Rohan V.', 'id': 'AX-1412'},
    {'flag': '🇮🇩', 'name': 'Budi S.', 'id': 'AX-1413'},
    {'flag': '🇮🇷', 'name': 'Reza T.', 'id': 'AX-1414'},
    {'flag': '🇮🇶', 'name': 'Mustafa H.', 'id': 'AX-1415'},
    {'flag': '🇮🇱', 'name': 'Avi D.', 'id': 'AX-1416'},
    {'flag': '🇯🇵', 'name': 'Kenji S.', 'id': 'AX-1417'},
    {'flag': '🇯🇴', 'name': 'Zaid M.', 'id': 'AX-1418'},
    {'flag': '🇰🇿', 'name': 'Nurlan B.', 'id': 'AX-1419'},
    {'flag': '🇰🇼', 'name': 'Nasser Q.', 'id': 'AX-1420'},
    {'flag': '🇰🇬', 'name': 'Azamat A.', 'id': 'AX-1421'},
    {'flag': '🇱🇦', 'name': 'Kham P.', 'id': 'AX-1422'},
    {'flag': '🇱🇧', 'name': 'Sami K.', 'id': 'AX-1423'},
    {'flag': '🇲🇾', 'name': 'Amina Z.', 'id': 'AX-1424'},
    {'flag': '🇲🇻', 'name': 'Ibrahim R.', 'id': 'AX-1425'},
    {'flag': '🇲🇳', 'name': 'Batbayar T.', 'id': 'AX-1426'},
    {'flag': '🇲🇲', 'name': 'Kyaw M.', 'id': 'AX-1427'},
    {'flag': '🇳🇵', 'name': 'Suman G.', 'id': 'AX-1428'},
    {'flag': '🇰🇵', 'name': 'Jin H.', 'id': 'AX-1429'},
    {'flag': '🇴🇲', 'name': 'Salim B.', 'id': 'AX-1430'},
    {'flag': '🇵🇭', 'name': 'Marco R.', 'id': 'AX-1431'},
    {'flag': '🇶🇦', 'name': 'Hamad T.', 'id': 'AX-1432'},
    {'flag': '🇸🇦', 'name': 'Faisal H.', 'id': 'AX-1433'},
    {'flag': '🇸🇬', 'name': 'Marcus T.', 'id': 'AX-1434'},
    {'flag': '🇰🇷', 'name': 'Minho K.', 'id': 'AX-1435'},
    {'flag': '🇱🇰', 'name': 'Kasun P.', 'id': 'AX-1436'},
    {'flag': '🇵🇸', 'name': 'Mahmoud A.', 'id': 'AX-1437'},
    {'flag': '🇸🇾', 'name': 'Kareem N.', 'id': 'AX-1438'},
    {'flag': '🇹🇯', 'name': 'Rustam S.', 'id': 'AX-1439'},
    {'flag': '🇹🇭', 'name': 'Nattapong C.', 'id': 'AX-1440'},
    {'flag': '🇹🇱', 'name': 'Jose X.', 'id': 'AX-1441'},
    {'flag': '🇹🇷', 'name': 'Emre Y.', 'id': 'AX-1442'},
    {'flag': '🇹🇲', 'name': 'Serdar O.', 'id': 'AX-1443'},
    {'flag': '🇦🇪', 'name': 'Omar A.', 'id': 'AX-1444'},
    {'flag': '🇺🇿', 'name': 'Timur R.', 'id': 'AX-1445'},
    {'flag': '🇻🇳', 'name': 'Minh N.', 'id': 'AX-1446'},
    {'flag': '🇾🇪', 'name': 'Saleh M.', 'id': 'AX-1447'},
  ];

  static const List<Map<String, String>> _euUsers = [
    {'flag': '🇦🇱', 'name': 'Arben K.', 'id': 'AX-2501'},
    {'flag': '🇦🇩', 'name': 'Marc V.', 'id': 'AX-2502'},
    {'flag': '🇦🇹', 'name': 'Lukas H.', 'id': 'AX-2503'},
    {'flag': '🇧🇾', 'name': 'Dmitry P.', 'id': 'AX-2504'},
    {'flag': '🇧🇪', 'name': 'Thomas D.', 'id': 'AX-2505'},
    {'flag': '🇧🇦', 'name': 'Emir H.', 'id': 'AX-2506'},
    {'flag': '🇧🇬', 'name': 'Ivan G.', 'id': 'AX-2507'},
    {'flag': '🇭🇷', 'name': 'Luka M.', 'id': 'AX-2508'},
    {'flag': '🇨🇿', 'name': 'Jakub N.', 'id': 'AX-2509'},
    {'flag': '🇩🇰', 'name': 'Mikkel J.', 'id': 'AX-2510'},
    {'flag': '🇪🇪', 'name': 'Kristjan T.', 'id': 'AX-2511'},
    {'flag': '🇫🇮', 'name': 'Mikko L.', 'id': 'AX-2512'},
    {'flag': '🇫🇷', 'name': 'Lucas B.', 'id': 'AX-2513'},
    {'flag': '🇩🇪', 'name': 'Lukas M.', 'id': 'AX-2514'},
    {'flag': '🇬🇷', 'name': 'Dimitris P.', 'id': 'AX-2515'},
    {'flag': '🇭🇺', 'name': 'Bence K.', 'id': 'AX-2516'},
    {'flag': '🇮🇸', 'name': 'Jon S.', 'id': 'AX-2517'},
    {'flag': '🇮🇪', 'name': 'Connor O.', 'id': 'AX-2518'},
    {'flag': '🇮🇹', 'name': 'Marco R.', 'id': 'AX-2519'},
    {'flag': '🇱🇻', 'name': 'Janis B.', 'id': 'AX-2520'},
    {'flag': '🇱🇮', 'name': 'Stefan W.', 'id': 'AX-2521'},
    {'flag': '🇱🇹', 'name': 'Mantas K.', 'id': 'AX-2522'},
    {'flag': '🇱🇺', 'name': 'Pierre M.', 'id': 'AX-2523'},
    {'flag': '🇲🇹', 'name': 'Matthew C.', 'id': 'AX-2524'},
    {'flag': '🇲🇩', 'name': 'Ion R.', 'id': 'AX-2525'},
    {'flag': '🇲🇨', 'name': 'Antoine L.', 'id': 'AX-2526'},
    {'flag': '🇲🇪', 'name': 'Marko V.', 'id': 'AX-2527'},
    {'flag': '🇳🇱', 'name': 'Daan V.', 'id': 'AX-2528'},
    {'flag': '🇲🇰', 'name': 'Aleksandar S.', 'id': 'AX-2529'},
    {'flag': '🇳🇴', 'name': 'Henrik O.', 'id': 'AX-2530'},
    {'flag': '🇵🇱', 'name': 'Piotr K.', 'id': 'AX-2531'},
    {'flag': '🇵🇹', 'name': 'Joao S.', 'id': 'AX-2532'},
    {'flag': '🇷🇴', 'name': 'Andrei P.', 'id': 'AX-2533'},
    {'flag': '🇷🇺', 'name': 'Alexei V.', 'id': 'AX-2534'},
    {'flag': '🇸🇲', 'name': 'Matteo G.', 'id': 'AX-2535'},
    {'flag': '🇷🇸', 'name': 'Nikola J.', 'id': 'AX-2536'},
    {'flag': '🇸🇰', 'name': 'Martin H.', 'id': 'AX-2537'},
    {'flag': '🇸🇮', 'name': 'Matej K.', 'id': 'AX-2538'},
    {'flag': '🇪🇸', 'name': 'Carlos G.', 'id': 'AX-2539'},
    {'flag': '🇸🇪', 'name': 'Erik L.', 'id': 'AX-2540'},
    {'flag': '🇨🇭', 'name': 'Noah M.', 'id': 'AX-2541'},
    {'flag': '🇺🇦', 'name': 'Oleksandr K.', 'id': 'AX-2542'},
    {'flag': '🇬🇧', 'name': 'Oliver W.', 'id': 'AX-2543'},
  ];
  // Pakistan 55%, Asia 30%, Europe 15%
  Map<String, String> _randomUser() {
    final roll = _rng.nextInt(100);
    if (roll < 55) return _pkUsers[_rng.nextInt(_pkUsers.length)];
    if (roll < 85) return _asiaUsers[_rng.nextInt(_asiaUsers.length)];
    return _euUsers[_rng.nextInt(_euUsers.length)];
  }

  // Silver 60%, Gold 25%, Platinum 10%, Diamond 5%
  String _randomTierByWeight() {
    final roll = _rng.nextInt(100);
    if (roll < 60) return 'SILVER PRO';
    if (roll < 85) return 'GOLD ELITE';
    if (roll < 95) return 'PLATINUM VIP';
    return 'DIAMOND VIP';
  }

  Map<String, String> _makeTickerItem(bool isDeposit) {
    final u = _randomUser();
    final tier = _randomTierByWeight();
    final amt = tier == 'DIAMOND VIP'
        ? (isDeposit ? ['2,500.00', '5,000.00'][_rng.nextInt(2)] : ['1,800.00', '3,400.00'][_rng.nextInt(2)])
        : tier == 'PLATINUM VIP'
            ? (isDeposit ? ['1,000.00', '1,500.00'][_rng.nextInt(2)] : ['750.00', '1,250.00'][_rng.nextInt(2)])
            : tier == 'GOLD ELITE'
                ? (isDeposit ? ['500.00', '800.00'][_rng.nextInt(2)] : ['320.00', '540.00'][_rng.nextInt(2)])
                : (isDeposit ? ['50.00', '150.00', '300.00'][_rng.nextInt(3)] : ['60.00', '120.00', '210.00'][_rng.nextInt(3)]);
    final net = _rng.nextBool() ? 'BEP20' : 'TRC20';
    final mins = _rng.nextInt(5) + 1;
    return {
      'flag': u['flag']!,
      'name': u['name']!,
      'id': u['id']!,
      'tier': tier,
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
                decoration: BoxDecoration(color: accent.withOpacity(0.18), borderRadius: BorderRadius.circular(20)),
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
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${item['flag']} ${item['name']} (${item['id']})',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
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
                            Text(item['tier']!, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white70)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(item['amount']!, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: accent)),
                    const SizedBox(height: 4),
                    Text(item['sub']!, style: const TextStyle(fontSize: 11, color: AppConfig.textSecondary)),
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

class TopRankMembersCard extends StatefulWidget {
  const TopRankMembersCard({super.key});

  @override
  State<TopRankMembersCard> createState() => _TopRankMembersCardState();
}

class _TopRankMembersCardState extends State<TopRankMembersCard> {
  int _page = 1;
  static const int _pageSize = 10;

  // 20 Leaders: Pakistan 55% (11), Asia 30% (6), Europe 15% (3)
  // Tiers: Diamond 5% (1), Platinum 10% (2), Gold 25% (5), Silver 60% (12)
  static final List<Map<String, String>> _allLeaders = [
    {'flag': '🇵🇰', 'name': 'Sheikh Daniyal R.', 'country': 'Pakistan', 'tier': 'DIAMOND VIP', 'vol': '\$148,500'},
    {'flag': '🇵🇰', 'name': 'Chaudhry Tariq M.', 'country': 'Pakistan', 'tier': 'PLATINUM VIP', 'vol': '\$112,800'},
    {'flag': '🇦🇪', 'name': 'Omar Al-Maktoum', 'country': 'UAE', 'tier': 'PLATINUM VIP', 'vol': '\$96,400'},
    {'flag': '🇵🇰', 'name': 'Malik Usman K.', 'country': 'Pakistan', 'tier': 'GOLD ELITE', 'vol': '\$74,200'},
    {'flag': '🇬🇧', 'name': 'Oliver Wright', 'country': 'United Kingdom', 'tier': 'GOLD ELITE', 'vol': '\$68,900'},
    {'flag': '🇵🇰', 'name': 'Zainab Siddiqui', 'country': 'Pakistan', 'tier': 'GOLD ELITE', 'vol': '\$61,400'},
    {'flag': '🇸🇦', 'name': 'Faisal Al-Harbi', 'country': 'Saudi Arabia', 'tier': 'GOLD ELITE', 'vol': '\$54,900'},
    {'flag': '🇵🇰', 'name': 'Bilal Mehmood', 'country': 'Pakistan', 'tier': 'GOLD ELITE', 'vol': '\$49,400'},
    {'flag': '🇵🇰', 'name': 'Ayesha Rasheed', 'country': 'Pakistan', 'tier': 'SILVER PRO', 'vol': '\$42,200'},
    {'flag': '🇹🇷', 'name': 'Emre Yilmaz', 'country': 'Turkey', 'tier': 'SILVER PRO', 'vol': '\$38,750'},
    {'flag': '🇵🇰', 'name': 'Hamza Khalid', 'country': 'Pakistan', 'tier': 'SILVER PRO', 'vol': '\$34,800'},
    {'flag': '🇩🇪', 'name': 'Lukas Meyer', 'country': 'Germany', 'tier': 'SILVER PRO', 'vol': '\$31,100'},
    {'flag': '🇵🇰', 'name': 'Kamran Javed', 'country': 'Pakistan', 'tier': 'SILVER PRO', 'vol': '\$28,500'},
    {'flag': '🇮🇳', 'name': 'Rohan Verma', 'country': 'India', 'tier': 'SILVER PRO', 'vol': '\$25,200'},
    {'flag': '🇵🇰', 'name': 'Hina Nasir', 'country': 'Pakistan', 'tier': 'SILVER PRO', 'vol': '\$22,750'},
    {'flag': '🇲🇾', 'name': 'Amina Zulkifli', 'country': 'Malaysia', 'tier': 'SILVER PRO', 'vol': '\$19,800'},
    {'flag': '🇵🇰', 'name': 'Waqas Ahmed', 'country': 'Pakistan', 'tier': 'SILVER PRO', 'vol': '\$18,100'},
    {'flag': '🇫🇷', 'name': 'Lucas Bernard', 'country': 'France', 'tier': 'SILVER PRO', 'vol': '\$16,900'},
    {'flag': '🇵🇰', 'name': 'Saad Farooq', 'country': 'Pakistan', 'tier': 'SILVER PRO', 'vol': '\$14,200'},
    {'flag': '🇶🇦', 'name': 'Hamad Al-Thani', 'country': 'Qatar', 'tier': 'SILVER PRO', 'vol': '\$12,400'},
  ];

  @override
  Widget build(BuildContext context) {
    final totalPages = (_allLeaders.length / _pageSize).ceil();
    final start = (_page - 1) * _pageSize;
    final end = (start + _pageSize).clamp(0, _allLeaders.length);
    final pageItems = _allLeaders.sublist(start, end);

    return Container(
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
                  Text('Global Leaderboard', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(color: AppConfig.emeraldMint.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                child: const Text('1,280+ USERS', style: TextStyle(color: AppConfig.emeraldMint, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const Divider(height: 20),
          ...List.generate(pageItems.length, (idx) {
            final rankNum = start + idx + 1;
            final m = pageItems[idx];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  SizedBox(
                    width: 32,
                    child: Text('#$rankNum',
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
                  Text(m['vol']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                ],
              ),
            );
          }),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ...List.generate(totalPages, (i) {
                final pNum = i + 1;
                final active = _page == pNum;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    onTap: () => setState(() => _page = pNum),
                    child: Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? AppConfig.emeraldMint : AppConfig.bgNavy,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: active ? AppConfig.emeraldMint : AppConfig.cardBorder),
                      ),
                      child: Text(
                        '$pNum',
                        style: TextStyle(
                          color: active ? AppConfig.bgNavy : Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(width: 6),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConfig.royalGold,
                  foregroundColor: AppConfig.bgNavy,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: const Size(0, 34),
                ),
                onPressed: () => setState(() => _page = _page < totalPages ? _page + 1 : 1),
                child: const Text('Next >', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

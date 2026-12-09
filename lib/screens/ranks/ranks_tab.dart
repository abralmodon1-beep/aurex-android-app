import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../core/app_colors.dart';
import '../../services/api_service.dart';

class RanksTab extends StatefulWidget {
  const RanksTab({super.key});
  @override
  State<RanksTab> createState() => _RanksTabState();
}

class _RanksTabState extends State<RanksTab> {
  Timer? _tickTimer;
  String _selectedTier = 'Diamond';
  String _userCountry = 'Pakistan';
  Map<String, dynamic> _rankCfg = {};
  List<Map<String, dynamic>> _leaders = [];
  static const String _curr = '\u0024';

  static const _asiaPool = [
    'Pakistan 🇵🇰', 'United Arab Emirates 🇦🇪', 'Saudi Arabia 🇸🇦', 'Qatar 🇶🇦',
    'Kuwait 🇰🇼', 'Oman 🇴🇲', 'Bahrain 🇧🇭', 'Turkey 🇹🇷', 'Malaysia 🇲🇾',
    'Indonesia 🇮🇩', 'Japan 🇯🇵', 'Singapore 🇸🇬', 'South Korea 🇰🇷', 'India 🇮🇳',
    'Bangladesh 🇧🇩', 'Kazakhstan 🇰🇿', 'Uzbekistan 🇺🇿', 'Jordan 🇯🇴',
  ];

  static const _europePool = [
    'United Kingdom 🇬🇧', 'Germany 🇩🇪', 'France 🇫🇷', 'Switzerland 🇨🇭',
    'Italy 🇮🇹', 'Spain 🇪🇸', 'Netherlands 🇳🇱', 'Sweden 🇸🇪', 'Norway 🇳🇴',
    'Austria 🇦🇹', 'Poland 🇵🇱', 'Belgium 🇧🇪', 'Ireland 🇮🇪', 'Portugal 🇵🇹',
  ];

  static const _pakNames = [
    'Bilal M.', 'Usman R.', 'Hamza T.', 'Zeeshan A.', 'Tariq M.', 'Kamran A.',
    'Adeel N.', 'Salman Z.', 'Daniyal R.', 'Farhan T.', 'Noman S.', 'Waqas K.',
    'Asad J.', 'Haris B.', 'Junaid P.', 'Saqib L.', 'Faisal H.', 'Umair D.',
    'Rizwan Q.', 'Shahzad W.', 'Taimoor G.', 'Yasir V.', 'Imran C.', 'Kashif F.',
  ];

  static const _arabNames = [
    'Saad Al-Farsi', 'Rashid M.', 'Faisal Al-Saud', 'Omar N.', 'Khalid A.',
    'Sultan M.', 'Zayed K.', 'Nasser B.', 'Majid S.', 'Yusuf H.', 'Mansoor R.',
    'Hamad T.', 'Rami D.', 'Kareem W.', 'Tariq Al-Maktoum', 'Ziad H.',
  ];

  static const _westNames = [
    'Oliver H.', 'Liam W.', 'Noah B.', 'Ethan C.', 'Lucas M.', 'Mason K.',
    'James R.', 'Henry D.', 'Alexander G.', 'Daniel P.', 'Matteo V.', 'Lukas S.',
    'Sebastian F.', 'Julian N.', 'Arthur L.', 'Leo K.', 'Oscar M.', 'Hugo B.',
  ];

  @override
  void initState() {
    super.initState();
    _generateLeaders();
    _loadRemoteConfig();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        for (final item in _leaders) {
          final dep = item['deposit'] as double;
          final rate = item['rate'] as double;
          final perSec = (dep * (rate / 100.0)) / 86400.0;
          item['profit'] = (item['profit'] as double) + perSec;
        }
      });
    });
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadRemoteConfig() async {
    try {
      final p = await ApiService.fetchUserProfile();
      final c = (p?['country'] ?? p?['kyc_country'] ?? '').toString().trim();
      if (c.isNotEmpty && mounted) setState(() => _userCountry = c);
      final res = await http.get(Uri.parse('https://' 'aurex-backend.abralmodon1' '.workers.dev/public/live-feed'));
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body);
        final feeds = Map<String, dynamic>.from(data['live_feeds'] ?? {});
        setState(() => _rankCfg = feeds['rank'] is Map ? Map<String, dynamic>.from(feeds['rank']) : {});
        _generateLeaders();
      }
    } catch (_) {}
  }

  String _flagFor(String raw) {
    final m = RegExp(r'[\u{1F1E6}-\u{1F1FF}]{2}', unicode: true).firstMatch(raw);
    if (m != null) return m.group(0)!;
    final clean = raw.toLowerCase();
    for (final item in [..._asiaPool, ..._europePool]) {
      if (item.toLowerCase().contains(clean) && clean.isNotEmpty) {
        final fm = RegExp(r'[\u{1F1E6}-\u{1F1FF}]{2}', unicode: true).firstMatch(item);
        if (fm != null) return fm.group(0)!;
      }
    }
    return '🇵🇰';
  }

  String _cleanCountry(String raw) => raw.replaceAll(RegExp(r'[\u{1F1E6}-\u{1F1FF}]', unicode: true), '').trim();

  int _weeklyEpoch() => DateTime.now().toUtc().millisecondsSinceEpoch ~/ (7 * 86400 * 1000);

  int _dayOfWeekInCycle() {
    final d = (DateTime.now().toUtc().millisecondsSinceEpoch ~/ (86400 * 1000)) % 7;
    return d + 1;
  }

  void _generateLeaders() {
    final tierSeed = _selectedTier == 'Diamond' ? 303 : (_selectedTier == 'Gold' ? 202 : 101);
    final rng = Random(_weeklyEpoch() * 1000 + tierSeed);

    final double minDep = _selectedTier == 'Diamond' ? 2100.0 : (_selectedTier == 'Gold' ? 1100.0 : 50.0);
    final double maxDep = _selectedTier == 'Diamond' ? 3500.0 : (_selectedTier == 'Gold' ? 2000.0 : 1000.0);
    final double baseRate = _selectedTier == 'Diamond' ? 9.0 : (_selectedTier == 'Gold' ? 8.0 : 7.0);

    final samePct = (_rankCfg['same_country_pct'] ?? 70) as num;
    final asiaPct = (_rankCfg['asia_pct'] ?? 20) as num;
    final usedIds = <int>{};
    final list = <Map<String, dynamic>>[];

    for (int i = 0; i < 20; i++) {
      final roll = rng.nextInt(100);
      final chosenRaw = roll < samePct
          ? _userCountry
          : (roll < samePct + asiaPct ? _asiaPool[rng.nextInt(_asiaPool.length)] : _europePool[rng.nextInt(_europePool.length)]);

      final lower = chosenRaw.toLowerCase();
      final namePool = lower.contains('pakistan')
          ? _pakNames
          : (lower.contains('emirates') || lower.contains('saudi') || lower.contains('qatar') || lower.contains('kuwait') || lower.contains('oman') || lower.contains('bahrain'))
              ? _arabNames
              : _westNames;

      int axId = 1000 + rng.nextInt(8999);
      while (usedIds.contains(axId)) {
        axId = 1000 + rng.nextInt(8999);
      }
      usedIds.add(axId);

      final dep = (minDep + rng.nextDouble() * (maxDep - minDep)).roundToDouble();
      final activeDays = 1 + rng.nextInt(28);
      final effRate = baseRate + (activeDays > 15 ? 1.0 : 0.0);
      final elapsedTodaySec = DateTime.now().toUtc().difference(DateTime.utc(DateTime.now().toUtc().year, DateTime.now().toUtc().month, DateTime.now().toUtc().day)).inSeconds;
      final totalEarned = (dep * (baseRate / 100.0) * activeDays) + ((dep * (effRate / 100.0)) * (elapsedTodaySec / 86400.0));

      list.add({
        'flag': _flagFor(chosenRaw),
        'name': namePool[(i + rng.nextInt(5)) % namePool.length] + ' (AX-' + axId.toString() + ')',
        'region': _cleanCountry(chosenRaw),
        'days': activeDays,
        'deposit': dep,
        'rate': effRate,
        'profit': totalEarned,
      });
    }

    list.sort((a, b) => (b['deposit'] as double).compareTo(a['deposit'] as double));
    _leaders = list;
  }

  Color _tierColor(String t) {
    if (t == 'Diamond') return AppColors.emeraldMint;
    if (t == 'Gold') return AppColors.royalGold;
    return const Color(0xFF38BDF8);
  }

  Widget _bigRankButton(String tier, String rangeLabel, IconData icon) {
    final bool active = _selectedTier == tier;
    final Color accent = _tierColor(tier);
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTier = tier;
            _generateLeaders();
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          decoration: BoxDecoration(
            color: active ? accent.withValues(alpha: 0.22) : AppColors.cardDark,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: active ? accent : AppColors.cardBorder, width: active ? 1.8 : 1.0),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 32, color: active ? accent : Colors.white54),
              const SizedBox(height: 5),
              Text(tier + ' VIP', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: active ? accent : Colors.white)),
              const SizedBox(height: 2),
              Text(rangeLabel, style: const TextStyle(fontSize: 10, color: Colors.white60)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = _tierColor(_selectedTier);
    final dayNum = _dayOfWeekInCycle();

    return Scaffold(
      backgroundColor: AppColors.bgNavy,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: accent.withValues(alpha: 0.45)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.emoji_events, color: accent, size: 28),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_selectedTier + ' VIP • Top 20 Leaders', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900, color: accent)),
                          const Text('Auto-rotates every 7 days • Live per-second yield', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: accent.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(10)),
                      child: Text('DAY ' + dayNum.toString() + '/7', style: TextStyle(color: accent, fontSize: 11, fontWeight: FontWeight.w900)),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                itemCount: _leaders.length,
                itemBuilder: (_, idx) {
                  final rankNum = idx + 1;
                  final item = _leaders[idx];
                  final isTop3 = rankNum <= 3;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 9),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.cardDark,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: isTop3 ? accent.withValues(alpha: 0.6) : AppColors.cardBorder),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: isTop3 ? accent.withValues(alpha: 0.2) : AppColors.bgNavy, borderRadius: BorderRadius.circular(10)),
                          child: Text('#' + rankNum.toString(), style: TextStyle(color: isTop3 ? accent : Colors.white70, fontWeight: FontWeight.w900, fontSize: 12.5)),
                        ),
                        const SizedBox(width: 10),
                        Text(item['flag'].toString(), style: const TextStyle(fontSize: 22)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['name'].toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5), overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 3),
                              Text('Day ' + item['days'].toString() + '/30 • ' + item['region'].toString(), style: const TextStyle(fontSize: 11, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(_curr + (item['deposit'] as double).toStringAsFixed(0), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                            const SizedBox(height: 3),
                            Text('+' + _curr + (item['profit'] as double).toStringAsFixed(4), style: TextStyle(color: accent, fontWeight: FontWeight.w900, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              decoration: const BoxDecoration(color: AppColors.bgNavy, border: Border(top: BorderSide(color: AppColors.cardBorder))),
              child: Row(
                children: [
                  _bigRankButton('Diamond', '\u00242,100–3,500', Icons.auto_awesome),
                  const SizedBox(width: 10),
                  _bigRankButton('Gold', '\u00241,100–2,000', Icons.diamond_outlined),
                  const SizedBox(width: 10),
                  _bigRankButton('Silver', '\u002450–1,000', Icons.workspace_premium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


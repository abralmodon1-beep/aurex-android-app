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
  String _selectedTier = 'Platinum';
  String _userCountry = 'Pakistan';
  Map<String, dynamic> _rankCfg = {};
  List<Map<String, dynamic>> _leaders = [];
  int _lastEpoch = -1;
  static const String _curr = '\u0024';
  static const int _weekMs = 7 * 86400 * 1000;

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

  int _weeklyEpoch() => DateTime.now().toUtc().millisecondsSinceEpoch ~/ _weekMs;

  String _weeklyCountdownText() {
    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    final remMs = _weekMs - (nowMs % _weekMs);
    final totalSec = remMs ~/ 1000;
    final d = totalSec ~/ 86400;
    final h = (totalSec % 86400) ~/ 3600;
    final m = (totalSec % 3600) ~/ 60;
    final s = totalSec % 60;
    return d.toString() + 'd ' + h.toString().padLeft(2, '0') + 'h ' + m.toString().padLeft(2, '0') + 'm ' + s.toString().padLeft(2, '0') + 's';
  }
  @override
  void initState() {
    super.initState();
    _lastEpoch = _weeklyEpoch();
    _generateLeaders();
    _loadRemoteConfig();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final curEpoch = _weeklyEpoch();
      if (curEpoch != _lastEpoch) {
        _lastEpoch = curEpoch;
        _generateLeaders();
      }
      setState(() {
        for (final item in _leaders) {
          if (item['isPaused'] == true) continue;
          final dep = item['deposit'] as double;
          final rate = item['rate'] as double;
          final perSec = (dep * (rate / 100.0)) / 86400.0;
          item['profit'] = (item['profit'] as double) + perSec;
        }
        _leaders.sort((a, b) => (b['profit'] as double).compareTo(a['profit'] as double));
        for (int i = 0; i < _leaders.length; i++) {
          final prev = _leaders[i]['prevRank'] as int;
          if (i < prev) {
            _leaders[i]['trend'] = 1;
          } else if (i > prev) {
            _leaders[i]['trend'] = -1;
          }
          _leaders[i]['prevRank'] = i;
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

  void _generateLeaders() {
    final epoch = _weeklyEpoch();
    final dayOfYear = DateTime.now().toUtc().difference(DateTime.utc(DateTime.now().toUtc().year, 1, 1)).inDays;
    final tierSeed = _selectedTier == 'Platinum' ? 404 : (_selectedTier == 'Diamond' ? 303 : (_selectedTier == 'Gold' ? 202 : 101));
    final rng = Random(epoch * 1000 + tierSeed);

    final double minDep = _selectedTier == 'Platinum' ? 3000.0 : (_selectedTier == 'Diamond' ? 2000.0 : (_selectedTier == 'Gold' ? 1000.0 : 50.0));
    final double maxDep = _selectedTier == 'Platinum' ? 4000.0 : (_selectedTier == 'Diamond' ? 2900.0 : (_selectedTier == 'Gold' ? 1900.0 : 900.0));
    final double baseRate = _selectedTier == 'Platinum' ? 8.5 : (_selectedTier == 'Diamond' ? 8.0 : (_selectedTier == 'Gold' ? 7.5 : 7.0));

    final samePct = (_rankCfg['same_country_pct'] ?? 70) as num;
    final asiaPct = (_rankCfg['asia_pct'] ?? 20) as num;
    final usedIds = <int>{};
    final list = <Map<String, dynamic>>[];

    for (int i = 0; i < 20; i++) {
      final roll = rng.nextInt(100);
      final chosenRaw = roll < samePct ? _userCountry : (roll < samePct + asiaPct ? _asiaPool[rng.nextInt(_asiaPool.length)] : _europePool[rng.nextInt(_europePool.length)]);
      final lower = chosenRaw.toLowerCase();
      final namePool = lower.contains('pakistan') ? _pakNames : ((lower.contains('emirates') || lower.contains('saudi') || lower.contains('qatar') || lower.contains('kuwait') || lower.contains('oman') || lower.contains('bahrain')) ? _arabNames : _westNames);

      int axId = 1000 + rng.nextInt(8999);
      while (usedIds.contains(axId)) {
        axId = 1000 + rng.nextInt(8999);
      }
      usedIds.add(axId);

      final dayRng = Random(dayOfYear * 97 + axId);
      final isPaused = (i % 4 == 2) || (dayRng.nextInt(100) < 22);
      final dep = (minDep + rng.nextDouble() * (maxDep - minDep)).roundToDouble();
      final activeDays = 1 + ((rng.nextInt(18) + (dayOfYear % 7)) % 28);
      final effRate = baseRate + (activeDays > 15 ? 0.5 : 0.0);
      final dailyShift = (dayRng.nextDouble() - 0.45) * (dep * 0.04);
      final baseProfit = (dep * (baseRate / 100.0) * activeDays) + dailyShift;

      list.add({
        'flag': _flagFor(chosenRaw),
        'name': namePool[(i + rng.nextInt(5)) % namePool.length] + ' (AX-' + axId.toString() + ')',
        'region': _cleanCountry(chosenRaw),
        'days': activeDays,
        'deposit': dep,
        'rate': effRate,
        'profit': baseProfit < 1 ? 1.0 : baseProfit,
        'isPaused': isPaused,
        'prevRank': i,
        'trend': isPaused ? -1 : (dayRng.nextBool() ? 1 : 0),
      });
    }

    list.sort((a, b) => (b['profit'] as double).compareTo(a['profit'] as double));
    for (int i = 0; i < list.length; i++) {
      list[i]['prevRank'] = i;
    }
    _leaders = list;
  }
  Color _tierColor(String t) {
    if (t == 'Platinum') return const Color(0xFFC084FC);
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
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
          decoration: BoxDecoration(
            color: active ? accent.withValues(alpha: 0.22) : AppColors.cardDark,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: active ? accent : AppColors.cardBorder, width: active ? 1.8 : 1.0),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 30, color: active ? accent : Colors.white54),
              const SizedBox(height: 4),
              Text(tier, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: active ? accent : Colors.white)),
              const SizedBox(height: 2),
              Text(rangeLabel, style: const TextStyle(fontSize: 9.5, color: Colors.white60)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = _tierColor(_selectedTier);
    final countdown = _weeklyCountdownText();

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
                          Text(_selectedTier + ' VIP • Top 20 Leaders', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: accent)),
                          const Text('Live yield • Exited plans rank down', style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                      decoration: BoxDecoration(color: accent.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(10), border: Border.all(color: accent.withValues(alpha: 0.4))),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('RESET IN', style: TextStyle(fontSize: 8.5, color: Colors.white60, fontWeight: FontWeight.bold)),
                          Text(countdown, style: TextStyle(color: accent, fontSize: 11, fontWeight: FontWeight.w900)),
                        ],
                      ),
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
                  final bool paused = item['isPaused'] == true;
                  final int trend = (item['trend'] ?? 0) as int;
                  final Color statusColor = paused ? Colors.redAccent : AppColors.emeraldMint;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.cardDark,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: paused ? Colors.redAccent.withValues(alpha: 0.45) : (isTop3 ? accent.withValues(alpha: 0.65) : AppColors.emeraldMint.withValues(alpha: 0.25)),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('#' + rankNum.toString(), style: TextStyle(color: statusColor, fontWeight: FontWeight.w900, fontSize: 16)),
                              if (trend != 0)
                                Text(trend > 0 ? '▲ UP' : '▼ DN', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: trend > 0 ? AppColors.emeraldMint : Colors.redAccent, height: 1.1)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(item['flag'].toString(), style: const TextStyle(fontSize: 24)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['name'].toString(), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14), overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(6)),
                                    child: Text(paused ? '● EXITED' : '● ACTIVE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: statusColor)),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(child: Text(item['region'].toString(), style: const TextStyle(fontSize: 11, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(_curr + (item['deposit'] as double).toStringAsFixed(0), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
                            const SizedBox(height: 3),
                            Text('+' + _curr + (item['profit'] as double).toStringAsFixed(4), style: const TextStyle(color: AppColors.emeraldMint, fontWeight: FontWeight.w900, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              decoration: const BoxDecoration(color: AppColors.bgNavy, border: Border(top: BorderSide(color: AppColors.cardBorder))),
              child: Row(
                children: [
                  _bigRankButton('Platinum', '\u00243k–4k', Icons.military_tech),
                  const SizedBox(width: 6),
                  _bigRankButton('Diamond', '\u00242k–2.9k', Icons.auto_awesome),
                  const SizedBox(width: 6),
                  _bigRankButton('Gold', '\u00241k–1.9k', Icons.diamond_outlined),
                  const SizedBox(width: 6),
                  _bigRankButton('Silver', '\u002450–900', Icons.workspace_premium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

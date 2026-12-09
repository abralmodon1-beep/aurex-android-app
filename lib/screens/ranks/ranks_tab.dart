import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../core/app_colors.dart';
import '../services/api_service.dart';
import '../widgets/member_rank_badge.dart';

class RanksScreen extends StatefulWidget {
  const RanksScreen({super.key});
  @override
  State<RanksScreen> createState() => _RanksScreenState();
}

class _RanksScreenState extends State<RanksScreen> {
  final _rng = Random();
  Timer? _tickTimer;
  Timer? _shuffleTimer;
  int _page = 1;
  String _userCountry = 'Pakistan';
  Map<String, dynamic> _rankCfg = {};
  List<Map<String, dynamic>> _leaders = [];

  static const _asiaPool = [
    'Afghanistan 🇦🇫', 'Armenia 🇦🇲', 'Azerbaijan 🇦🇿', 'Bahrain 🇧🇭', 'Bangladesh 🇧🇩',
    'Bhutan 🇧🇹', 'Brunei 🇧🇳', 'Cambodia 🇰🇭', 'China 🇨🇳', 'Cyprus 🇨🇾',
    'Georgia 🇬🇪', 'India 🇮🇳', 'Indonesia 🇮🇩', 'Iran 🇮🇷', 'Iraq 🇮🇶',
    'Israel 🇮🇱', 'Japan 🇯🇵', 'Jordan 🇯🇴', 'Kazakhstan 🇰🇿', 'Kuwait 🇰🇼',
    'Kyrgyzstan 🇰🇬', 'Laos 🇱🇦', 'Lebanon 🇱🇧', 'Malaysia 🇲🇾', 'Maldives 🇲🇻',
    'Mongolia 🇲🇳', 'Myanmar 🇲🇲', 'Nepal 🇳🇵', 'North Korea 🇰🇵', 'Oman 🇴🇲',
    'Pakistan 🇵🇰', 'Palestine 🇵🇸', 'Philippines 🇵🇭', 'Qatar 🇶🇦', 'Russia 🇷🇺',
    'Saudi Arabia 🇸🇦', 'Singapore 🇸🇬', 'South Korea 🇰🇷', 'Sri Lanka 🇱🇰', 'Syria 🇸🇾',
    'Taiwan 🇹🇼', 'Tajikistan 🇹🇯', 'Thailand 🇹🇭', 'Timor-Leste 🇹🇱', 'Turkey 🇹🇷',
    'Turkmenistan 🇹🇲', 'United Arab Emirates 🇦🇪', 'Uzbekistan 🇺🇿', 'Vietnam 🇻🇳', 'Yemen 🇾🇪',
  ];

  static const _europePool = [
    'Albania 🇦🇱', 'Andorra 🇦🇩', 'Austria 🇦🇹', 'Belarus 🇧🇾', 'Belgium 🇧🇪',
    'Bosnia and Herzegovina 🇧🇦', 'Bulgaria 🇧🇬', 'Croatia 🇭🇷', 'Czechia 🇨🇿', 'Denmark 🇩🇰',
    'Estonia 🇪🇪', 'Finland 🇫🇮', 'France 🇫🇷', 'Germany 🇩🇪', 'Greece 🇬🇷',
    'Hungary 🇭🇺', 'Iceland 🇮🇸', 'Ireland 🇮🇪', 'Italy 🇮🇹', 'Kosovo 🇽🇰',
    'Latvia 🇱🇻', 'Liechtenstein 🇱🇮', 'Lithuania 🇱🇹', 'Luxembourg 🇱🇺', 'Malta 🇲🇹',
    'Moldova 🇲🇩', 'Monaco 🇲🇨', 'Montenegro 🇲🇪', 'Netherlands 🇳🇱', 'North Macedonia 🇲🇰',
    'Norway 🇳🇴', 'Poland 🇵🇱', 'Portugal 🇵🇹', 'Romania 🇷🇴', 'Russia 🇷🇺',
    'San Marino 🇸🇲', 'Serbia 🇷🇸', 'Slovakia 🇸🇰', 'Slovenia 🇸🇮', 'Spain 🇪🇸',
    'Sweden 🇸🇪', 'Switzerland 🇨🇭', 'Ukraine 🇺🇦', 'United Kingdom 🇬🇧',
  ];

  static const _uniquePool = [
    'Usman H.', 'Zeeshan M.', 'Kamran T.', 'Salman N.', 'Farhan Q.', 'Noman S.',
    'Usman R.', 'Bilal M.', 'Hamza T.', 'Adeel N.', 'Tariq M.', 'Saad Al-Farsi',
    'Omar N.', 'Oliver H.', 'Liam W.', 'Arjun S.', 'Emre Y.', 'Kenji T.',
    'Daniyal R.', 'Rizwan B.', 'Waqas K.', 'Haris B.', 'Junaid P.', 'Faisal H.',
    'Khalid A.', 'Sultan M.', 'Zayed K.', 'Noah B.', 'Ethan C.', 'Lucas M.',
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
          final dep = (item['deposit'] as double);
          final rate = (item['rate'] as double);
          final perSec = (dep * (rate / 100.0)) / 86400.0;
          item['profit'] = (item['profit'] as double) + perSec;
          if (_rng.nextInt(100) < 10) {
            item['deposit'] = dep + (5 + _rng.nextInt(20)).toDouble();
          }
        }
      });
    });
    _shuffleTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!mounted || _leaders.length < 4) return;
      setState(() {
        final i = _rng.nextInt(_leaders.length - 1);
        final temp = _leaders[i];
        _leaders[i] = _leaders[i + 1];
        _leaders[i + 1] = temp;
      });
    });
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _shuffleTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadRemoteConfig() async {
    try {
      final p = await ApiService.fetchUserProfile();
      final c = '${p?['country'] ?? p?['kyc_country'] ?? ''}'.trim();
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

  String _cleanCountryName(String raw) {
    return raw.replaceAll(RegExp(r'[\u{1F1E6}-\u{1F1FF}]', unicode: true), '').trim();
  }

  void _generateLeaders() {
    final manual = List<dynamic>.from(_rankCfg['manual_items'] ?? []);
    if (_rankCfg['mode'] == 'MANUAL' && manual.isNotEmpty) {
      _leaders = manual.map((m) {
        final rank = '${m['rank'] ?? 'Diamond VIP'}';
        final rate = rank.toLowerCase().contains('diamond') ? 6.0 : (rank.toLowerCase().contains('gold') ? 5.0 : (rank.toLowerCase().contains('silver') ? 4.0 : 3.0));
        final dep = double.tryParse('${m['amount'] ?? 1500}') ?? 1500.0;
        return {
          'flag': '${m['flag'] ?? '🇵🇰'}',
          'name': '${m['name'] ?? 'Usman H. (AX-9204)'}',
          'region': '${m['country'] ?? _userCountry}',
          'rank': rank,
          'deposit': dep,
          'rate': rate,
          'profit': dep * (rate / 100.0),
        };
      }).toList();
      return;
    }

    final samePct = (_rankCfg['same_country_pct'] ?? 70) as num;
    final asiaPct = (_rankCfg['asia_pct'] ?? 20) as num;
    final bPct = (_rankCfg['basic_pct'] ?? 50) as num;
    final sPct = (_rankCfg['silver_pct'] ?? 35) as num;
    final gPct = (_rankCfg['gold_pct'] ?? 10) as num;

    final usedIds = <int>{};
    final shuffledNames = List<String>.from(_uniquePool)..shuffle(_rng);
    final list = <Map<String, dynamic>>[];

    for (int i = 0; i < 24; i++) {
      final r = _rng.nextInt(100);
      final chosenRaw = r < samePct
          ? _userCountry
          : (r < samePct + asiaPct ? _asiaPool[_rng.nextInt(_asiaPool.length)] : _europePool[_rng.nextInt(_europePool.length)]);

      int axId = 1000 + _rng.nextInt(8999);
      while (usedIds.contains(axId)) {
        axId = 1000 + _rng.nextInt(8999);
      }
      usedIds.add(axId);

      final tierRoll = _rng.nextInt(100);
      String rank = 'Basic Vault';
      double rate = 3.0;
      double dep = (100 + _rng.nextInt(400)).toDouble();

      if (tierRoll >= bPct && tierRoll < bPct + sPct) {
        rank = 'Silver VIP';
        rate = 4.0;
        dep = (500 + _rng.nextInt(1000)).toDouble();
      } else if (tierRoll >= bPct + sPct && tierRoll < bPct + sPct + gPct) {
        rank = 'Gold Elite';
        rate = 5.0;
        dep = (1500 + _rng.nextInt(1500)).toDouble();
      } else if (tierRoll >= bPct + sPct + gPct) {
        rank = 'Diamond VIP';
        rate = 6.0;
        dep = (3000 + _rng.nextInt(2000)).toDouble();
      }

      list.add({
        'flag': _flagFor(chosenRaw),
        'name': '${shuffledNames[i % shuffledNames.length]} (AX-$axId)',
        'region': _cleanCountryName(chosenRaw),
        'rank': rank,
        'deposit': dep,
        'rate': rate,
        'profit': dep * (rate / 100.0) * (1 + _rng.nextInt(5)),
      });
    }
    list.sort((a, b) => (b['deposit'] as double).compareTo(a['deposit'] as double));
    _leaders = list;
  }

  @override
  Widget build(BuildContext context) {
    final start = (_page - 1) * 6;
    final pageItems = _leaders.skip(start).take(6).toList();

    return Scaffold(
      backgroundColor: AppColors.bgNavy,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.cardDark,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.royalGold.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.emoji_events, color: AppColors.royalGold, size: 26),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Top Rank Leaders • Weekly', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        Text('Verified Global & Regional Vault Holders', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: AppColors.emeraldMint.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(10)),
                    child: const Text('DAY 7/7', style: TextStyle(color: AppColors.emeraldMint, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ...List.generate(pageItems.length, (idx) {
              final rankNum = start + idx + 1;
              final item = pageItems[idx];
              final isTop3 = rankNum <= 3;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isTop3 ? AppColors.royalGold.withValues(alpha: 0.55) : AppColors.cardBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isTop3 ? AppColors.royalGold.withValues(alpha: 0.18) : AppColors.bgNavy,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('#$rankNum', style: TextStyle(color: isTop3 ? AppColors.royalGold : Colors.white70, fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                    const SizedBox(width: 10),
                    Text('${item['flag']}', style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${item['name']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5), overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              MemberRankBadge(rank: '${item['rank']}'),
                              const SizedBox(width: 6),
                              Flexible(child: Text('• ${item['region']}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('\$${(item['deposit'] as double).toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                        const SizedBox(height: 3),
                        Text('+\$${(item['profit'] as double).toStringAsFixed(4)}', style: const TextStyle(color: AppColors.emeraldMint, fontWeight: FontWeight.bold, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int p = 1; p <= 4; p++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text('$p', style: TextStyle(fontWeight: FontWeight.bold, color: _page == p ? Colors.black : Colors.white)),
                      selected: _page == p,
                      selectedColor: AppColors.emeraldMint,
                      backgroundColor: AppColors.cardDark,
                      onSelected: (_) => setState(() => _page = p),
                    ),
                  ),
                const SizedBox(width: 6),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.royalGold, foregroundColor: Colors.black),
                  onPressed: () => setState(() => _page = _page >= 4 ? 1 : _page + 1),
                  child: const Text('Next >', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

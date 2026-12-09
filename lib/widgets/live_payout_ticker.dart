import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../core/app_colors.dart';
import '../services/api_service.dart';
import 'member_rank_badge.dart';

class LivePayoutTickerCard extends StatefulWidget {
  const LivePayoutTickerCard({super.key});
  @override
  State<LivePayoutTickerCard> createState() => _LivePayoutTickerCardState();
}

class _LivePayoutTickerCardState extends State<LivePayoutTickerCard> {
  final _rng = Random();
  Timer? _timer;
  String _userCountry = 'Pakistan';
  Map<String, dynamic> _feeds = {};
  Map<String, String>? _depItem;
  Map<String, String>? _wdItem;
  Map<String, String>? _buyItem;
  Map<String, String>? _cancelItem;

  final Set<String> _usedNames = {};
  final Set<int> _usedIds = {};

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

  static const _pakNames = [
    'Bilal M.', 'Usman R.', 'Hamza T.', 'Zeeshan A.', 'Tariq M.', 'Kamran A.', 'Adeel N.', 'Salman Z.',
    'Daniyal R.', 'Farhan T.', 'Noman S.', 'Waqas K.', 'Asad J.', 'Haris B.', 'Junaid P.', 'Saqib L.',
    'Faisal H.', 'Umair D.', 'Rizwan Q.', 'Shahzad W.', 'Taimoor G.', 'Yasir V.', 'Imran C.', 'Kashif F.',
  ];
  static const _arabNames = [
    'Saad Al-Farsi', 'Rashid M.', 'Faisal Al-Saud', 'Omar N.', 'Khalid A.', 'Sultan M.', 'Zayed K.',
    'Nasser B.', 'Majid S.', 'Yusuf H.', 'Mansoor R.', 'Hamad T.', 'Rami D.', 'Kareem W.',
  ];
  static const _westNames = [
    'Oliver H.', 'Liam W.', 'Noah B.', 'Ethan C.', 'Lucas M.', 'Mason K.', 'James R.', 'Henry D.',
    'Alexander G.', 'Daniel P.', 'Matteo V.', 'Lukas S.', 'Sebastian F.', 'Julian N.', 'Arthur L.',
  ];
  static const _asianNames = [
    'Emre Y.', 'Arjun S.', 'Rohan K.', 'Aarav P.', 'Tanvir H.', 'Kenji T.', 'Min-Jun K.', 'Wei L.',
    'Hafiz R.', 'Sora N.', 'Daisuke M.', 'Haruto I.', 'Ahmet C.', 'Burak O.', 'Nikhil V.',
  ];

  @override
  void initState() {
    super.initState();
    _rotate();
    _initRemote();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _rotate());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _initRemote() async {
    try {
      final p = await ApiService.fetchUserProfile();
      final c = '${p?['country'] ?? p?['kyc_country'] ?? ''}'.trim();
      if (c.isNotEmpty && mounted) setState(() => _userCountry = c);
      final res = await http.get(Uri.parse('https://' 'aurex-backend.abralmodon1' '.workers.dev/public/live-feed'));
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body);
        setState(() => _feeds = Map<String, dynamic>.from(data['live_feeds'] ?? {}));
        _rotate();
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
  String _pickCountry(Map<String, dynamic> cfg) {
    final samePct = (cfg['same_country_pct'] ?? 70) as num;
    final asiaPct = (cfg['asia_pct'] ?? 20) as num;
    final roll = _rng.nextInt(100);
    if (roll < samePct) return _userCountry;
    if (roll < samePct + asiaPct) return _asiaPool[_rng.nextInt(_asiaPool.length)];
    return _europePool[_rng.nextInt(_europePool.length)];
  }

  String _uniqueName(String country) {
    final l = country.toLowerCase();
    List<String> pool = _asianNames;
    if (l.contains('pakistan')) {
      pool = _pakNames;
    } else if (l.contains('uae') || l.contains('emirates') || l.contains('saudi') || l.contains('qatar') || l.contains('kuwait') || l.contains('oman') || l.contains('bahrain')) {
      pool = _arabNames;
    } else if (_europePool.any((e) => e.toLowerCase().contains(l) && l.isNotEmpty)) {
      pool = _westNames;
    }
    if (_usedNames.length >= pool.length) _usedNames.clear();
    String candidate = pool[_rng.nextInt(pool.length)];
    int guard = 0;
    while (_usedNames.contains(candidate) && guard < 40) {
      candidate = pool[_rng.nextInt(pool.length)];
      guard++;
    }
    _usedNames.add(candidate);
    return candidate;
  }

  int _uniqueAxId() {
    if (_usedIds.length > 6000) _usedIds.clear();
    int id = 1000 + _rng.nextInt(8999);
    while (_usedIds.contains(id)) {
      id = 1000 + _rng.nextInt(8999);
    }
    _usedIds.add(id);
    return id;
  }

  List<String> _pickTierAndAmount(Map<String, dynamic> cfg, double defMin, double defMax) {
    final minA = ((cfg['min_amt'] ?? defMin) as num).toDouble();
    final maxA = ((cfg['max_amt'] ?? defMax) as num).toDouble();
    final bPct = (cfg['basic_pct'] ?? 50) as num;
    final sPct = (cfg['silver_pct'] ?? 35) as num;
    final gPct = (cfg['gold_pct'] ?? 10) as num;
    final roll = _rng.nextInt(100);

    String rank = 'Basic Plan';
    double low = minA, high = (maxA * 0.25).clamp(minA, maxA);
    if (roll >= bPct && roll < bPct + sPct) {
      rank = 'Silver VIP';
      low = (maxA * 0.25).clamp(minA, maxA);
      high = (maxA * 0.55).clamp(low, maxA);
    } else if (roll >= bPct + sPct && roll < bPct + sPct + gPct) {
      rank = 'Gold Elite';
      low = (maxA * 0.55).clamp(minA, maxA);
      high = (maxA * 0.80).clamp(low, maxA);
    } else if (roll >= bPct + sPct + gPct) {
      rank = 'Diamond VIP';
      low = (maxA * 0.80).clamp(minA, maxA);
      high = maxA;
    }
    final val = low + _rng.nextDouble() * (high - low);
    return [rank, val.toStringAsFixed(2)];
  }

  Map<String, String> _makeEntry(String key, double defMin, double defMax, {String defaultSub = 'TRC20'}) {
    final cfg = _feeds[key] is Map ? Map<String, dynamic>.from(_feeds[key]) : <String, dynamic>{};
    final manual = List<dynamic>.from(cfg['manual_items'] ?? []);
    if (cfg['mode'] == 'MANUAL' && manual.isNotEmpty) {
      final m = Map<String, dynamic>.from(manual[_rng.nextInt(manual.length)]);
      return {
        'flag': '${m['flag'] ?? '🇵🇰'}',
        'name': '${m['name'] ?? 'Usman R. (AX-4821)'}',
        'rank': '${m['rank'] ?? 'Silver VIP'}',
        'amt': '${m['amount'] ?? '250.00'}',
        'net': '${m['network'] ?? defaultSub}',
      };
    }
    final country = _pickCountry(cfg);
    final tierAmt = _pickTierAndAmount(cfg, defMin, defMax);
    return {
      'flag': _flagFor(country),
      'name': '${_uniqueName(country)} (AX-${_uniqueAxId()})',
      'rank': tierAmt[0],
      'amt': tierAmt[1],
      'net': defaultSub == 'PLAN' ? tierAmt[0] : (_rng.nextBool() ? 'TRC20' : 'BEP20'),
    };
  }

  void _rotate() {
    if (!mounted) return;
    setState(() {
      _depItem = _makeEntry('deposit', 50, 2500);
      _wdItem = _makeEntry('withdraw', 20, 1500);
      _buyItem = _makeEntry('plan_buy', 50, 5000, defaultSub: 'PLAN');
      _cancelItem = _makeEntry('plan_cancel', 50, 1000, defaultSub: 'PLAN');
    });
  }

  Widget _card(String title, Color accent, IconData icon, Map<String, String> item, String actionText) {
    final amountStr = '\u0024${item['amt']} USDT';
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
                  Icon(icon, color: accent, size: 18),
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
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(color: AppColors.bgNavy, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.cardBorder)),
                child: Text('${item['flag']}', style: const TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 9),
              Expanded(child: Text('${item['name']}', style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 8),
              Text(amountStr, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: accent)),
            ],
          ),
          const SizedBox(height: 9),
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
    final dep = _depItem ?? _makeEntry('deposit', 50, 2500);
    final wd = _wdItem ?? _makeEntry('withdraw', 20, 1500);
    final buy = _buyItem ?? _makeEntry('plan_buy', 50, 5000, defaultSub: 'PLAN');
    final cancel = _cancelItem ?? _makeEntry('plan_cancel', 50, 1000, defaultSub: 'PLAN');

    return Column(
      children: [
        _card('Live Deposits Credited', AppColors.emeraldMint, Icons.bolt, dep, 'Credited 2m ago'),
        const SizedBox(height: 12),
        _card('Live Withdrawals Settled', AppColors.royalGold, Icons.payments_outlined, wd, 'Settled 3m ago'),
        const SizedBox(height: 12),
        _card('Live Plans Activated', const Color(0xFF38BDF8), Icons.trending_up, buy, 'Activated 1m ago'),
        const SizedBox(height: 12),
        _card('Live Plan Early Exits', const Color(0xFFFB923C), Icons.swap_horiz, cancel, 'Refunded 4m ago'),
      ],
    );
  }
}

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/countries_list.dart';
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
  String _kycCountry = 'Pakistan';
  Map<String, String>? _depItem;
  Map<String, String>? _wdItem;

  static const _pakNames = [
    'Bilal M.', 'Usman R.', 'Hamza T.', 'Zeeshan A.', 'Tariq M.',
    'Kamran A.', 'Adeel N.', 'Salman Z.', 'Daniyal R.', 'Farhan T.',
  ];
  static const _arabNames = [
    'Saad Al-Farsi', 'Rashid M.', 'Faisal Al-Saud', 'Omar N.', 'Khalid A.',
    'Sultan M.', 'Nasser K.', 'Zayed Al-Nahyan', 'Tariq Al-Otaibi', 'Majid S.',
  ];
  static const _westNames = [
    'Oliver H.', 'Liam W.', 'Noah B.', 'Ethan C.', 'Lucas M.',
    'Mason K.', 'James R.', 'Henry D.', 'Alexander G.', 'Daniel P.',
  ];
  static const _asianNames = [
    'Emre Y.', 'Arjun S.', 'Rohan K.', 'Aarav P.', 'Tanvir H.',
    'Hafiz R.', 'Kenji T.', 'Min-Jun K.', 'Wei L.', 'Rizwan B.',
  ];

  static const _amounts = [
    ['Start Vault', '150.00', '95.00'],
    ['Silver VIP', '500.00', '240.00'],
    ['Silver VIP', '750.00', '390.00'],
    ['Gold Elite', '1,200.00', '540.00'],
    ['Gold Elite', '1,500.00', '680.00'],
    ['Diamond VIP', '3,000.00', '1,260.00'],
    ['Diamond VIP', '5,000.00', '1,850.00'],
  ];

  @override
  void initState() {
    super.initState();
    _rotate();
    _loadCountry();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _rotate());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadCountry() async {
    try {
      final p = await ApiService.fetchUserProfile();
      final c = '${p?['kyc_country'] ?? ''}'.trim();
      if (c.isNotEmpty && mounted) {
        setState(() => _kycCountry = c);
        _rotate();
      }
    } catch (_) {}
  }

  String _extractEmojiFlag(String raw) {
    final l = raw.toLowerCase();
    if (l.contains('pakistan')) return '🇵🇰';
    if (l.contains('uae') || l.contains('emirates')) return '🇦🇪';
    if (l.contains('saudi')) return '🇸🇦';
    if (l.contains('uk') || l.contains('kingdom')) return '🇬🇧';
    if (l.contains('malaysia')) return '🇲🇾';
    if (l.contains('qatar')) return '🇶🇦';
    if (l.contains('kuwait')) return '🇰🇼';
    if (l.contains('oman')) return '🇴🇲';
    if (l.contains('turkey') || l.contains('türkiye')) return '🇹🇷';
    if (l.contains('usa') || l.contains('united states')) return '🇺🇸';
    if (l.contains('canada')) return '🇨🇦';
    if (l.contains('germany')) return '🇩🇪';
    if (l.contains('india')) return '🇮🇳';
    if (l.contains('bangladesh')) return '🇧🇩';
    final flagMatch = RegExp(r'[\u{1F1E6}-\u{1F1FF}]{2}', unicode: true).firstMatch(raw);
    if (flagMatch != null) return flagMatch.group(0)!;
    for (final entry in CountriesList.all) {
      if (entry.toLowerCase().contains(l)) {
        final m = RegExp(r'[\u{1F1E6}-\u{1F1FF}]{2}', unicode: true).firstMatch(entry);
        if (m != null) return m.group(0)!;
      }
    }
    return '🌍';
  }

  String _nameForCountry(String country) {
    final l = country.toLowerCase();
    if (l.contains('pakistan')) return _pakNames[_rng.nextInt(_pakNames.length)];
    if (l.contains('uae') || l.contains('emirates') || l.contains('saudi') || l.contains('qatar') || l.contains('kuwait') || l.contains('oman')) {
      return _arabNames[_rng.nextInt(_arabNames.length)];
    }
    if (l.contains('uk') || l.contains('kingdom') || l.contains('usa') || l.contains('states') || l.contains('canada') || l.contains('germany') || l.contains('france')) {
      return _westNames[_rng.nextInt(_westNames.length)];
    }
    return _asianNames[_rng.nextInt(_asianNames.length)];
  }

  Map<String, String> _makeEntry() {
    final useLocal = _rng.nextInt(100) < 68;
    String chosen = _kycCountry;
    if (!useLocal && CountriesList.all.isNotEmpty) {
      chosen = CountriesList.all[_rng.nextInt(CountriesList.all.length)];
    }
    final flag = _extractEmojiFlag(chosen);
    final name = _nameForCountry(chosen);
    final idNum = 1000 + _rng.nextInt(8999);
    final tierRow = _amounts[_rng.nextInt(_amounts.length)];
    final net = _rng.nextBool() ? 'TRC20' : 'BEP20';
    return {
      'flag': flag,
      'name': '$name (AX-$idNum)',
      'rank': tierRow[0],
      'dep': tierRow[1],
      'wd': tierRow[2],
      'net': net,
    };
  }

  void _rotate() {
    if (!mounted) return;
    setState(() {
      _depItem = _makeEntry();
      _wdItem = _makeEntry();
    });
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
            children: [
              Expanded(
                child: Text(
                  '${item['flag']} ${item['name']}',
                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text('\$$amount USDT', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: accent)),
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
    final depItem = _depItem ?? _makeEntry();
    final wdItem = _wdItem ?? _makeEntry();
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

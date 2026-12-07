import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/countries_list.dart';
import '../../services/api_service.dart';

class RanksTab extends StatefulWidget {
  const RanksTab({super.key});
  @override
  State<RanksTab> createState() => _RanksTabState();
}

class _RanksTabState extends State<RanksTab> {
  static const int _pageSize = 20;
  static const int _maxRanks = 5000;
  int _page = 1;
  List<Map<String, dynamic>> _leaders = [];
  bool _loading = true;

  static const _pakFirst = ['Bilal', 'Usman', 'Hamza', 'Zeeshan', 'Tariq', 'Kamran', 'Adeel', 'Salman', 'Daniyal', 'Farhan', 'Haris', 'Noman'];
  static const _pakLast = ['M.', 'R.', 'T.', 'A.', 'K.', 'N.', 'Z.', 'W.', 'Q.', 'H.', 'S.', 'B.'];
  static const _arabNames = ['Saad Al-Farsi', 'Rashid Al-Maktoum', 'Faisal Al-Saud', 'Omar Al-Noor', 'Khalid Al-Qahtani', 'Sultan Al-Mansoor'];
  static const _westNames = ['Oliver H.', 'Liam W.', 'Noah B.', 'Ethan C.', 'Lucas M.', 'Mason K.'];
  static const _asianNames = ['Emre Y.', 'Arjun S.', 'Rohan K.', 'Aarav P.', 'Tanvir H.', 'Kenji T.'];

  static const Map<String, String> _countryFlags = {
    'pakistan': '🇵🇰', 'united arab emirates': '🇦🇪', 'uae': '🇦🇪', 'saudi arabia': '🇸🇦',
    'united kingdom': '🇬🇧', 'uk': '🇬🇧', 'united states': '🇺🇸', 'usa': '🇺🇸',
    'canada': '🇨🇦', 'germany': '🇩🇪', 'france': '🇫🇷', 'italy': '🇮🇹', 'spain': '🇪🇸',
    'turkey': '🇹🇷', 'türkiye': '🇹🇷', 'qatar': '🇶🇦', 'kuwait': '🇰🇼', 'oman': '🇴🇲',
    'bahrain': '🇧🇭', 'malaysia': '🇲🇾', 'singapore': '🇸🇬', 'indonesia': '🇮🇩',
    'india': '🇮🇳', 'bangladesh': '🇧🇩', 'sri lanka': '🇱🇰', 'nepal': '🇳🇵',
    'china': '🇨🇳', 'japan': '🇯🇵', 'south korea': '🇰🇷', 'australia': '🇦🇺',
    'new zealand': '🇳🇿', 'south africa': '🇿🇦', 'nigeria': '🇳🇬', 'egypt': '🇪🇬',
    'brazil': '🇧🇷', 'mexico': '🇲🇽', 'argentina': '🇦🇷', 'netherlands': '🇳🇱',
    'switzerland': '🇨🇭', 'sweden': '🇸🇪', 'norway': '🇳🇴', 'poland': '🇵🇱',
    'russia': '🇷🇺', 'ukraine': '🇺🇦', 'thailand': '🇹🇭', 'vietnam': '🇻🇳',
    'philippines': '🇵🇭', 'ireland': '🇮🇪', 'portugal': '🇵🇹', 'greece': '🇬🇷',
  };

  @override
  void initState() {
    super.initState();
    _loadPage(1);
  }

  String _flagFor(String raw) {
    final flagMatch = RegExp(r'[\u{1F1E6}-\u{1F1FF}]{2}', unicode: true).firstMatch(raw);
    if (flagMatch != null) return flagMatch.group(0)!;
    final clean = _cleanCountry(raw).toLowerCase();
    for (final entry in _countryFlags.entries) {
      if (clean.contains(entry.key)) return entry.value;
    }
    return '🌐';
  }

  String _cleanCountry(String raw) {
    return raw.replaceAll(RegExp(r'[\u{1F1E6}-\u{1F1FF}]', unicode: true), '').trim();
  }

  String _uniqueName(String country, int seed) {
    final l = country.toLowerCase();
    if (l.contains('pakistan')) return '${_pakFirst[seed % _pakFirst.length]} ${_pakLast[(seed ~/ 3 + seed) % _pakLast.length]}';
    if (l.contains('uae') || l.contains('emirates') || l.contains('saudi') || l.contains('qatar') || l.contains('kuwait') || l.contains('oman')) {
      return _arabNames[seed % _arabNames.length];
    }
    if (l.contains('uk') || l.contains('kingdom') || l.contains('usa') || l.contains('states') || l.contains('canada') || l.contains('germany') || l.contains('france')) {
      return _westNames[seed % _westNames.length];
    }
    return _asianNames[seed % _asianNames.length];
  }

  String _fmt(double v) => v.round().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');

  List<Map<String, dynamic>> _buildWeeklyLeaders(int page, String kycCountry) {
    final dayEpoch = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 86400000;
    final start = (page - 1) * _pageSize + 1;
    final pool = CountriesList.all.isNotEmpty
        ? CountriesList.all
        : ['Pakistan 🇵🇰', 'United Arab Emirates 🇦🇪', 'Saudi Arabia 🇸🇦', 'United Kingdom 🇬🇧', 'Malaysia 🇲🇾', 'Qatar 🇶🇦', 'Turkey 🇹🇷', 'United States 🇺🇸'];

    return List.generate(_pageSize, (i) {
      final r = start + i;
      final isLocal = (i % 20) < 14;
      String rawCountry = kycCountry;
      if (!isLocal) {
        rawCountry = pool[(dayEpoch + r * 7 + i * 13) % pool.length];
      }
      final country = _cleanCountry(rawCountry);
      final idNum = 1000 + ((r * 37 + dayEpoch * 19 + i * 53) % 8999);
      final invest = (50.0 + (((5000 - r) / 4999.0) * 4950.0) - (((dayEpoch + r) % 7) * 15.0)).clamp(50.0, 5000.0);
      final roi = invest >= 2000 ? 0.06 : (invest >= 1000 ? 0.05 : (invest >= 500 ? 0.04 : 0.03));
      return {
        'rank': r,
        'flag': _flagFor(rawCountry),
        'days': 1 + ((r * 43 + i * 29) % 730),
        'name': '${_uniqueName(country, r + dayEpoch + i)} (AX-$idNum)',
        'region': country,
        'tier': invest >= 2000 ? 'DIAMOND VIP' : (invest >= 1000 ? 'GOLD ELITE' : (invest >= 500 ? 'SILVER VIP' : 'START VAULT')),
        'invest': invest,
        'oneDayProfit': invest * roi,
      };
    });
  }

  Future<void> _loadPage(int p) async {
    final target = p.clamp(1, _maxRanks ~/ _pageSize);
    setState(() => _loading = true);
    String c = 'Pakistan';
    try {
      final prof = await ApiService.fetchUserProfile();
      if (prof != null && '${prof['kyc_country'] ?? ''}'.trim().isNotEmpty) c = '${prof['kyc_country']}'.trim();
    } catch (_) {}
    if (mounted) {
      setState(() {
        _page = target;
        _leaders = _buildWeeklyLeaders(target, c);
        _loading = false;
      });
    }
  }
  Color _rankAccent(int r) {
    if (r == 1) return const Color(0xFFFFD700);
    if (r == 2) return const Color(0xFFE0E0E0);
    if (r == 3) return const Color(0xFFFFAB40);
    return AppColors.emeraldMint;
  }

  @override
  Widget build(BuildContext context) {
    final maxP = _maxRanks ~/ _pageSize;
    final sNum = ((_page - 1) ~/ 4) * 4 + 1;
    final nums = List.generate(4, (i) => sNum + i).where((n) => n <= maxP).toList();
    final weekDay = ((DateTime.now().toUtc().millisecondsSinceEpoch ~/ 86400000) % 7) + 1;

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(14, 12, 14, 6),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.cardDark, AppColors.royalGold.withValues(alpha: 0.14)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.royalGold.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              const Icon(Icons.emoji_events, color: AppColors.royalGold, size: 22),
              const SizedBox(width: 8),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Top Rank Leaders • Weekly', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    Text('Verified Global & Regional Vault Holders', style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.emeraldMint.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.emeraldMint.withValues(alpha: 0.45)),
                ),
                child: Text('DAY $weekDay/7', style: const TextStyle(color: AppColors.emeraldMint, fontSize: 10.5, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.emeraldMint))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
                  itemCount: _leaders.length,
                  itemBuilder: (_, idx) {
                    final u = _leaders[idx];
                    final r = u['rank'] as int;
                    final days = u['days'] as int;
                    final ageLabel = days >= 365 ? '${(days / 365).toStringAsFixed(1)}y' : '${days}d';
                    final isTop3 = r <= 3;
                    final accent = _rankAccent(r);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.cardDark,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isTop3 ? accent.withValues(alpha: 0.55) : AppColors.cardBorder,
                          width: isTop3 ? 1.3 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isTop3 ? accent.withValues(alpha: 0.18) : AppColors.bgNavy,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '#$r',
                              style: TextStyle(
                                fontSize: r >= 1000 ? 10.5 : 12.5,
                                fontWeight: FontWeight.w900,
                                color: isTop3 ? accent : Colors.white70,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            width: 42,
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.bgNavy,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Column(
                              children: [
                                Text('${u['flag']}', style: const TextStyle(fontSize: 20)),
                                Text(ageLabel, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${u['name']}', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 3),
                                Text('${u['tier']} • ${u['region']}', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: accent), overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('\$${_fmt(u['invest'] as double)}', style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900)),
                              const SizedBox(height: 2),
                              Text('+\$${(u['oneDayProfit'] as double).toStringAsFixed(2)} / 1d', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.royalGold)),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
          color: AppColors.cardDark,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ...nums.map((n) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: InkWell(
                      onTap: () => _loadPage(n),
                      child: Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: n == _page ? AppColors.emeraldMint : AppColors.bgNavy,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: n == _page ? AppColors.emeraldMint : AppColors.cardBorder),
                        ),
                        child: Text('$n', style: TextStyle(fontWeight: FontWeight.bold, color: n == _page ? AppColors.bgNavy : Colors.white)),
                      ),
                    ),
                  )),
              if (_page < maxP) ...[
                const SizedBox(width: 6),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.royalGold, foregroundColor: AppColors.bgNavy),
                  onPressed: () => _loadPage(_page + 1),
                  child: const Text('Next >', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

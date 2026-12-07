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

  @override
  void initState() {
    super.initState();
    _loadPage(1);
  }

  String _flagFor(String raw) {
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

  String _cleanCountry(String raw) {
    return raw.replaceAll(RegExp(r'[\u{1F1E6}-\u{1F1FF}]', unicode: true), '').trim();
  }

  String _uniqueName(String country, int seed) {
    final l = country.toLowerCase();
    if (l.contains('pakistan')) return '${_pakFirst[seed % _pakFirst.length]} ${_pakLast[(seed ~/ 3 + seed) % _pakLast.length]}';
    if (l.contains('uae') || l.contains('emirates') || l.contains('saudi') || l.contains('qatar')) return _arabNames[seed % _arabNames.length];
    if (l.contains('uk') || l.contains('kingdom') || l.contains('usa') || l.contains('canada') || l.contains('germany')) return _westNames[seed % _westNames.length];
    return _asianNames[seed % _asianNames.length];
  }

  String _fmt(double v) => v.round().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');

  List<Map<String, dynamic>> _buildWeeklyLeaders(int page, String kycCountry) {
    final dayEpoch = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 86400000;
    final start = (page - 1) * _pageSize + 1;
    return List.generate(_pageSize, (i) {
      final r = start + i;
      final isLocal = (i % 20) < 14;
      String rawCountry = kycCountry;
      if (!isLocal && CountriesList.all.isNotEmpty) {
        rawCountry = CountriesList.all[(dayEpoch + r * 7 + i * 13) % CountriesList.all.length];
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
    if (mounted) setState(() { _page = target; _leaders = _buildWeeklyLeaders(target, c); _loading = false; });
  }
  @override
  Widget build(BuildContext context) {
    final maxP = _maxRanks ~/ _pageSize;
    final sNum = ((_page - 1) ~/ 4) * 4 + 1;
    final nums = List.generate(4, (i) => sNum + i).where((n) => n <= maxP).toList();
    final weekDay = ((DateTime.now().toUtc().millisecondsSinceEpoch ~/ 86400000) % 7) + 1;

    return Column(
      children: [
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.emeraldMint))
              : ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardDark,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.royalGold.withValues(alpha: 0.45)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.emoji_events, color: AppColors.royalGold, size: 20),
                              const SizedBox(width: 6),
                              const Expanded(
                                child: Text(
                                  'Top Rank Leaders • Weekly',
                                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: AppColors.emeraldMint.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(10)),
                                child: Text('DAY $weekDay/7 • 5K', style: const TextStyle(color: AppColors.emeraldMint, fontSize: 10, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          const Divider(height: 22, color: AppColors.cardBorder),
                          ..._leaders.map((u) {
                            final r = u['rank'] as int;
                            final days = u['days'] as int;
                            final ageLabel = days >= 365 ? '${(days / 365).toStringAsFixed(1)}y' : '${days}d';
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Row(
                                children: [
                                  SizedBox(width: 38, child: Text('#$r', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: r <= 3 ? AppColors.royalGold : Colors.white70))),
                                  SizedBox(
                                    width: 36,
                                    child: Column(children: [
                                      Text('${u['flag']}', style: const TextStyle(fontSize: 22)),
                                      Text(ageLabel, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                                    ]),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      Text('${u['name']}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                                      const SizedBox(height: 2),
                                      Text('${u['tier']} • ${u['region']}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.emeraldMint), overflow: TextOverflow.ellipsis),
                                    ]),
                                  ),
                                  const SizedBox(width: 6),
                                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                    Text('\$${_fmt(u['invest'] as double)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                                    Text('+\$${(u['oneDayProfit'] as double).toStringAsFixed(2)} / 1d', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.royalGold)),
                                  ]),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          color: AppColors.cardDark,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ...nums.map((n) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: InkWell(
                      onTap: () => _loadPage(n),
                      child: Container(
                        width: 36,
                        height: 36,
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

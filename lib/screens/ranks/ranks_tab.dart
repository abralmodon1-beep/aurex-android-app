import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';
import '../../widgets/member_rank_badge.dart';

class RanksTab extends StatefulWidget {
  const RanksTab({super.key});

  @override
  State<RanksTab> createState() => _RanksTabState();
}

class _RanksTabState extends State<RanksTab> {
  static const int _pageSize = 20;
  static const int _maxHighRanks = 5000;
  int _page = 1;
  String _userCountry = 'Pakistan';
  List<Map<String, dynamic>> _leaders = [];
  bool _loading = true;

  static const _globalCountries = [
    'United Arab Emirates',
    'Saudi Arabia',
    'United Kingdom',
    'Qatar',
    'Kuwait',
    'Oman',
    'Malaysia',
    'Turkey',
    'Germany',
    'Canada',
  ];

  @override
  void initState() {
    super.initState();
    _loadPage(1);
  }

  List<Map<String, dynamic>> _generatePageLeaders(int page, String priorityCountry) {
    final startRank = (page - 1) * _pageSize + 1;
    return List.generate(_pageSize, (i) {
      final rankNum = startRank + i;
      final hash = (rankNum * 7919 + 104729) % 900000 + 100000;
      final tier = rankNum <= 250
          ? 'Diamond VIP'
          : (rankNum <= 1000 ? 'Platinum' : (rankNum <= 2500 ? 'Gold VIP' : 'Silver Pro'));
      final bal = (50000 - (rankNum * 9.5)).clamp(500.0, 50000.0);
      // Prioritize user's KYC country for top 12 slots of every page
      final region = i < 12 ? priorityCountry : _globalCountries[(rankNum + i) % _globalCountries.length];
      return {
        'rank': rankNum,
        'custom_user_id': 'AX-$hash',
        'member_rank': tier,
        'kyc_country': region,
        'deposit_balance': bal,
      };
    });
  }

  Future<void> _loadPage(int page) async {
    final maxPage = _maxHighRanks ~/ _pageSize;
    final targetPage = page.clamp(1, maxPage);
    setState(() => _loading = true);
    String country = 'Pakistan';
    try {
      final prof = await ApiService.fetchUserProfile();
      if (prof != null && '${prof['kyc_country'] ?? ''}'.isNotEmpty) {
        country = '${prof['kyc_country']}';
      }
      final generated = _generatePageLeaders(targetPage, country);

      if (targetPage == 1) {
        final realRows = await Supabase.instance.client
            .from('users')
            .select('custom_user_id, member_rank, kyc_country, deposit_balance')
            .order('deposit_balance', ascending: false)
            .limit(5);
        for (int i = 0; i < realRows.length && i < generated.length; i++) {
          final r = realRows[i];
          generated[i] = {
            'rank': i + 1,
            'custom_user_id': '${r['custom_user_id'] ?? generated[i]['custom_user_id']}',
            'member_rank': '${r['member_rank'] ?? 'Silver Pro'}',
            'kyc_country': '${r['kyc_country'] ?? country}',
            'deposit_balance': r['deposit_balance'] ?? generated[i]['deposit_balance'],
          };
        }
      }

      if (mounted) {
        setState(() {
          _userCountry = country;
          _page = targetPage;
          _leaders = generated;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _userCountry = country;
          _page = targetPage;
          _leaders = _generatePageLeaders(targetPage, country);
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxPage = _maxHighRanks ~/ _pageSize;
    final startNum = ((_page - 1) ~/ 4) * 4 + 1;
    final pageNumbers = List.generate(4, (i) => startNum + i).where((n) => n <= maxPage).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Top 5,000 Rank Leaders', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.emeraldMint.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
                child: Text('$_userCountry Priority', style: const TextStyle(color: AppColors.emeraldMint, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.emeraldMint))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _leaders.length,
                  itemBuilder: (_, i) {
                    final u = _leaders[i];
                    final rankNum = u['rank'] ?? (((_page - 1) * _pageSize) + i + 1);
                    final region = '${u['kyc_country'] ?? _userCountry}';
                    final isLocal = region.toLowerCase() == _userCountry.toLowerCase();
                    final vol = double.tryParse('${u['deposit_balance'] ?? 0}') ?? 0.0;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isLocal ? AppColors.emeraldMint.withValues(alpha: 0.2) : AppColors.bgNavy,
                          child: Text('#$rankNum', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isLocal ? AppColors.emeraldMint : AppColors.royalGold)),
                        ),
                        title: Text('${u['custom_user_id']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        subtitle: Text('Region: $region • Vault: \$${vol.toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        trailing: MemberRankBadge(rank: '${u['member_rank']}'),
                      ),
                    );
                  },
                ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          color: AppColors.cardDark,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ...pageNumbers.map((num) {
                final active = num == _page;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    onTap: () => _loadPage(num),
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? AppColors.emeraldMint : AppColors.bgNavy,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: active ? AppColors.emeraldMint : AppColors.cardBorder),
                      ),
                      child: Text(
                        '$num',
                        style: TextStyle(fontWeight: FontWeight.bold, color: active ? AppColors.bgNavy : Colors.white),
                      ),
                    ),
                  ),
                );
              }),
              if (_page < maxPage) ...[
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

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

  @override
  void initState() {
    super.initState();
    _loadPage(1);
  }

  Future<void> _loadPage(int page) async {
    final maxPage = _maxHighRanks ~/ _pageSize;
    final targetPage = page.clamp(1, maxPage);
    setState(() => _loading = true);
    try {
      final prof = await ApiService.fetchUserProfile();
      final country = (prof?['kyc_country'] ?? 'Pakistan').toString();
      final from = (targetPage - 1) * _pageSize;
      final to = from + _pageSize - 1;

      final rows = await Supabase.instance.client
          .from('users')
          .select('custom_user_id, member_rank, kyc_country, deposit_balance')
          .order('deposit_balance', ascending: false)
          .range(from, to);

      final list = List<Map<String, dynamic>>.from(rows);
      list.sort((a, b) {
        final aSame = '${a['kyc_country'] ?? ''}'.toLowerCase() == country.toLowerCase() ? 0 : 1;
        final bSame = '${b['kyc_country'] ?? ''}'.toLowerCase() == country.toLowerCase() ? 0 : 1;
        return aSame.compareTo(bSame);
      });

      if (mounted) {
        setState(() {
          _userCountry = country;
          _page = targetPage;
          _leaders = list;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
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
                    final globalRank = ((_page - 1) * _pageSize) + i + 1;
                    final country = (u['kyc_country'] ?? _userCountry).toString();
                    final isLocal = country.toLowerCase() == _userCountry.toLowerCase();
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isLocal ? AppColors.emeraldMint.withValues(alpha: 0.2) : AppColors.bgNavy,
                          child: Text('#$globalRank', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isLocal ? AppColors.emeraldMint : AppColors.royalGold)),
                        ),
                        title: Text('${u['custom_user_id'] ?? 'AX-MEMBER'}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        subtitle: Text('Region: $country', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        trailing: MemberRankBadge(rank: '${u['member_rank'] ?? 'Silver'}'),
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

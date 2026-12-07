import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class HomeHistorySheet extends StatelessWidget {
  final List<Map<String, dynamic>> deposits;
  final List<Map<String, dynamic>> plans;
  final List<Map<String, dynamic>> withdrawals;

  const HomeHistorySheet({
    super.key,
    required this.deposits,
    required this.plans,
    required this.withdrawals,
  });

  String _fmt(dynamic raw) {
    final dt = DateTime.tryParse('${raw ?? ''}')?.toLocal();
    if (dt == null) return 'Recent';
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} • ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.78,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 10, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Complete Account History', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
            ),
            const TabBar(
              indicatorColor: AppColors.emeraldMint,
              labelColor: AppColors.emeraldMint,
              unselectedLabelColor: AppColors.textSecondary,
              tabs: [Tab(text: 'Deposits'), Tab(text: 'Plans'), Tab(text: 'Withdrawals')],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildList(deposits, (d) {
                    final st = '${d['status'] ?? 'processing'}';
                    final col = st == 'confirmed' ? AppColors.emeraldMint : (st == 'rejected' ? AppColors.coralRed : AppColors.royalGold);
                    return ListTile(
                      leading: Icon(st == 'confirmed' ? Icons.check_circle : Icons.schedule, color: col),
                      title: Text('${d['network']} • \$${d['credited_amount'] ?? d['expected_amount']} USDT', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      subtitle: Text(_fmt(d['created_at']), style: const TextStyle(fontSize: 11)),
                      trailing: Text(st.toUpperCase(), style: TextStyle(color: col, fontWeight: FontWeight.bold, fontSize: 11)),
                    );
                  }, 'No deposits found'),
                  _buildList(plans, (p) {
                    final active = '${p['status']}' == 'active';
                    final col = active ? AppColors.emeraldMint : AppColors.coralRed;
                    return ListTile(
                      leading: Icon(active ? Icons.layers : Icons.cancel_outlined, color: col),
                      title: Text('${p['plan_tier'] ?? p['tier'] ?? 'Vault'} • \$${p['principal'] ?? p['amount']} USDT', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      subtitle: Text(_fmt(p['created_at']), style: const TextStyle(fontSize: 11)),
                      trailing: Text('${p['status']}'.toUpperCase(), style: TextStyle(color: col, fontWeight: FontWeight.bold, fontSize: 11)),
                    );
                  }, 'No plan history found'),
                  _buildList(withdrawals, (w) {
                    final st = '${w['status'] ?? 'pending'}';
                    final col = st == 'paid' ? AppColors.emeraldMint : (st == 'rejected' ? AppColors.coralRed : AppColors.royalGold);
                    return ListTile(
                      leading: Icon(st == 'paid' ? Icons.check_circle : Icons.hourglass_bottom, color: col),
                      title: Text('${w['network']} • \$${w['net_amount'] ?? w['gross_amount']} USDT', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      subtitle: Text(_fmt(w['created_at']), style: const TextStyle(fontSize: 11)),
                      trailing: Text(st.toUpperCase(), style: TextStyle(color: col, fontWeight: FontWeight.bold, fontSize: 11)),
                    );
                  }, 'No withdrawals found'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<Map<String, dynamic>> items, Widget Function(Map<String, dynamic>) builder, String emptyMsg) {
    if (items.isEmpty) return Center(child: Text(emptyMsg, style: const TextStyle(color: AppColors.textSecondary)));
    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: items.length,
      itemBuilder: (_, i) => Card(color: AppColors.bgNavy, child: builder(items[i])),
    );
  }
}

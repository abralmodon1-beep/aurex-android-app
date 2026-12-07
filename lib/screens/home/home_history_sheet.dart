import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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

  String _fmtDateTime(dynamic raw) {
    final dt = DateTime.tryParse('${raw ?? ''}')?.toLocal();
    if (dt == null) return 'Date & Time Recorded';
    return DateFormat('dd MMM yyyy • hh:mm a').format(dt);
  }

  Widget _empty(String msg) => Center(child: Text(msg, style: const TextStyle(color: AppColors.textSecondary)));

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.72,
        child: Column(
          children: [
            const SizedBox(height: 12),
            const Text('Complete Account Ledger', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const TabBar(
              indicatorColor: AppColors.emeraldMint,
              labelColor: AppColors.emeraldMint,
              tabs: [Tab(text: 'Deposits'), Tab(text: 'Plans'), Tab(text: 'Withdrawals')],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  deposits.isEmpty
                      ? _empty('No deposit records yet.')
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: deposits.length,
                          itemBuilder: (_, i) {
                            final d = deposits[i];
                            final st = '${d['status'] ?? 'pending'}'.toUpperCase();
                            final col = st == 'CREDITED' || st == 'APPROVED'
                                ? AppColors.emeraldMint
                                : (st == 'REJECTED' ? AppColors.coralRed : AppColors.royalGold);
                            return Card(
                              color: AppColors.bgNavy,
                              child: ListTile(
                                title: Text('\$${d['amount']} USDT (${d['network'] ?? 'TRC20'})',
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('${_fmtDateTime(d['created_at'])}\nTX: ${d['txid'] ?? '-'}',
                                    style: const TextStyle(fontSize: 11)),
                                isThreeLine: true,
                                trailing: Text(st, style: TextStyle(color: col, fontWeight: FontWeight.bold, fontSize: 11)),
                              ),
                            );
                          },
                        ),
                  plans.isEmpty
                      ? _empty('No plan records yet.')
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: plans.length,
                          itemBuilder: (_, i) {
                            final p = plans[i];
                            return Card(
                              color: AppColors.bgNavy,
                              child: ListTile(
                                title: Text('${p['plan_tier'] ?? p['tier'] ?? 'Vault'} • \$${p['amount'] ?? p['principal']}',
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text(_fmtDateTime(p['created_at']), style: const TextStyle(fontSize: 11)),
                                trailing: Text('${p['status'] ?? 'active'}'.toUpperCase(),
                                    style: const TextStyle(color: AppColors.emeraldMint, fontWeight: FontWeight.bold, fontSize: 11)),
                              ),
                            );
                          },
                        ),
                  withdrawals.isEmpty
                      ? _empty('No withdrawal records yet.')
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: withdrawals.length,
                          itemBuilder: (_, i) {
                            final w = withdrawals[i];
                            final st = '${w['status'] ?? 'pending'}'.toUpperCase();
                            final col = st == 'PAID'
                                ? AppColors.emeraldMint
                                : (st == 'REJECTED' ? AppColors.coralRed : AppColors.royalGold);
                            return Card(
                              color: AppColors.bgNavy,
                              child: ListTile(
                                title: Text('\$${w['gross_amount']} USDT (${w['network'] ?? ''})',
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('${_fmtDateTime(w['created_at'])}\n${w['wallet_address'] ?? ''}',
                                    style: const TextStyle(fontSize: 11)),
                                isThreeLine: true,
                                trailing: Text(st, style: TextStyle(color: col, fontWeight: FontWeight.bold, fontSize: 11)),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

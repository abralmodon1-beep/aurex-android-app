import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../services/api_client.dart';
import 'widgets/deposit_dialog.dart';
import 'widgets/plan_card_widget.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  Map<String, dynamic>? _profile;
  List<Map<String, dynamic>> _plans = [];
  List<Map<String, dynamic>> _deposits = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ApiClient.fetchUserProfile(),
        ApiClient.fetchActivePlans(),
        ApiClient.fetchDeposits(),
      ]);
      if (mounted) {
        setState(() {
          _profile = results[0] as Map<String, dynamic>?;
          _plans = results[1] as List<Map<String, dynamic>>;
          _deposits = results[2] as List<Map<String, dynamic>>;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppConfig.emeraldMint));
    }

    final depBal = double.tryParse('${_profile?['deposit_balance'] ?? 0}') ?? 0.0;
    final refBal = double.tryParse('${_profile?['referral_balance'] ?? 0}') ?? 0.0;
    final customId = _profile?['custom_user_id'] ?? 'AX-VERIFIED';

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppConfig.emeraldMint,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(AppConfig.appName, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text('ID: $customId', style: const TextStyle(color: AppConfig.textSecondary, fontSize: 12)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppConfig.emeraldMint.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('● LIVE AUDIT',
                    style: TextStyle(color: AppConfig.emeraldMint, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Deposit Wallet Balance', style: TextStyle(color: AppConfig.textSecondary, fontSize: 13)),
                  const SizedBox(height: 6),
                  Text(
                    '\$${depBal.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConfig.emeraldMint,
                        foregroundColor: AppConfig.bgNavy,
                      ),
                      onPressed: () => showDialog(
                        context: context,
                        builder: (_) => DepositDialog(onSuccess: _loadData),
                      ),
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('Deposit Funds (USDT)', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.card_giftcard, color: AppConfig.royalGold),
              title: const Text('Referral Rewards Wallet', style: TextStyle(fontSize: 14)),
              subtitle: const Text('Unlocks after 7 active days', style: TextStyle(fontSize: 11, color: AppConfig.textSecondary)),
              trailing: Text(
                '\$${refBal.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppConfig.royalGold),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text('Isolated Active Plans', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (_plans.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'No active plans yet. Open the Plans tab to activate a fixed tier.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppConfig.textSecondary, fontSize: 13),
                ),
              ),
            )
          else
            ..._plans.map((p) => PlanCardWidget(plan: p, onRefresh: _loadData)),
          const SizedBox(height: 18),
          const Text('Deposit Ledger & Live Status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (_deposits.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text('No deposit transactions yet.', textAlign: TextAlign.center, style: TextStyle(color: AppConfig.textSecondary, fontSize: 13)),
              ),
            )
          else
            ..._deposits.map((d) {
              final status = (d['status'] ?? 'pending').toString();
              final isConfirmed = status == 'confirmed';
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(
                    isConfirmed ? Icons.check_circle : Icons.hourglass_top,
                    color: isConfirmed ? AppConfig.emeraldMint : AppConfig.royalGold,
                  ),
                  title: Text('${d['network']} • \$${d['credited_amount']} USDT', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text('Exact Tag: \$${d['expected_amount']} • ${isConfirmed ? 'Credited' : 'Awaiting 19 Confirmations'}', style: const TextStyle(fontSize: 11)),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: (isConfirmed ? AppConfig.emeraldMint : AppConfig.royalGold).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: TextStyle(color: isConfirmed ? AppConfig.emeraldMint : AppConfig.royalGold, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

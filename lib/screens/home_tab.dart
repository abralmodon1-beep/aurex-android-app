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

  void _openHistoryAndClaimSheet() {
    final amtCtrl = TextEditingController();
    final txCtrl = TextEditingController();
    String net = 'TRC20';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppConfig.cardDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.72,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Deposit History & TXID Claim', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
                const Divider(),
                const Text('Submit Missing Deposit Claim (24h Window)', style: TextStyle(color: AppConfig.royalGold, fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    DropdownButton<String>(
                      value: net,
                      dropdownColor: AppConfig.bgNavy,
                      items: const [
                        DropdownMenuItem(value: 'TRC20', child: Text('TRC20')),
                        DropdownMenuItem(value: 'BEP20', child: Text('BEP20')),
                      ],
                      onChanged: (v) => setSheet(() => net = v!),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: amtCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(hintText: 'Amount (\$)', isDense: true, border: OutlineInputBorder()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: txCtrl,
                        decoration: const InputDecoration(hintText: 'Paste Blockchain TXID Hash', isDense: true, border: OutlineInputBorder()),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
                      onPressed: () async {
                        if (amtCtrl.text.trim().isEmpty || txCtrl.text.trim().isEmpty) return;
                        try {
                          await ApiClient.postSigned('/deposit/claim', {
                            'network': net,
                            'amount': double.tryParse(amtCtrl.text.trim()) ?? 0,
                            'txid': txCtrl.text.trim(),
                          });
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Deposit Claim Submitted to Admin Desk!'), backgroundColor: AppConfig.emeraldMint),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('$e'), backgroundColor: AppConfig.coralRed),
                            );
                          }
                        }
                      },
                      child: const Text('Claim'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text('All Deposit Records', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Expanded(
                  child: _deposits.isEmpty
                      ? const Center(child: Text('No deposit history yet', style: TextStyle(color: AppConfig.textSecondary)))
                      : ListView.builder(
                          itemCount: _deposits.length,
                          itemBuilder: (_, i) {
                            final d = _deposits[i];
                            final st = (d['status'] ?? 'pending').toString();
                            final ok = st == 'confirmed';
                            return Card(
                              color: AppConfig.bgNavy,
                              child: ListTile(
                                leading: Icon(ok ? Icons.check_circle : Icons.schedule, color: ok ? AppConfig.emeraldMint : AppConfig.royalGold),
                                title: Text('${d['network']} • \$${d['credited_amount']} USDT', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                subtitle: Text('Exact Sent: \$${d['expected_amount']}', style: const TextStyle(fontSize: 11)),
                                trailing: Text(st.toUpperCase(), style: TextStyle(color: ok ? AppConfig.emeraldMint : AppConfig.royalGold, fontWeight: FontWeight.bold, fontSize: 11)),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openWithdrawDialog(double withdrawableBal) {
    final addrCtrl = TextEditingController(text: (_profile?['usdt_address'] ?? '').toString());
    final amtCtrl = TextEditingController();
    String net = 'TRC20';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          backgroundColor: AppConfig.cardDark,
          title: const Text('Withdraw Profit (USDT)'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Available Profit: \$${withdrawableBal.toStringAsFixed(2)} USDT', style: const TextStyle(color: AppConfig.emeraldMint, fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: net,
                dropdownColor: AppConfig.bgNavy,
                items: const [
                  DropdownMenuItem(value: 'TRC20', child: Text('USDT (TRC20)')),
                  DropdownMenuItem(value: 'BEP20', child: Text('USDT (BEP20)')),
                ],
                onChanged: (v) => setDlg(() => net = v!),
              ),
              const SizedBox(height: 10),
              TextField(controller: addrCtrl, decoration: const InputDecoration(labelText: 'Your Receiving USDT Address')),
              const SizedBox(height: 10),
              TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount (Min \$50)')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppConfig.royalGold, foregroundColor: AppConfig.bgNavy),
              onPressed: () async {
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (amt < 50 || addrCtrl.text.trim().isEmpty) return;
                Navigator.pop(ctx);
                try {
                  await ApiClient.postSigned('/withdrawal/request', {
                    'network': net,
                    'wallet_address': addrCtrl.text.trim(),
                    'gross_amount': amt,
                  });
                  _loadData();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Withdrawal Request Submitted!'), backgroundColor: AppConfig.emeraldMint),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('$e'), backgroundColor: AppConfig.coralRed),
                    );
                  }
                }
              },
              child: const Text('Submit Payout', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppConfig.emeraldMint));
    }

    final depBal = double.tryParse('${_profile?['deposit_balance'] ?? 0}') ?? 0.0;
    final profitBal = double.tryParse('${_profile?['withdrawable_balance'] ?? 0}') ?? 0.0;
    final refBal = double.tryParse('${_profile?['referral_balance'] ?? 0}') ?? 0.0;
    final customId = _profile?['custom_user_id'] ?? 'AX-VERIFIED';
    final activeCapital = _plans.fold<double>(0.0, (sum, p) => sum + (double.tryParse('${p['principal'] ?? 0}') ?? 0.0));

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
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF162136), Color(0xFF101827)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppConfig.emeraldMint.withOpacity(0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Deposit Wallet Balance', style: TextStyle(color: AppConfig.textSecondary, fontSize: 13)),
                    InkWell(
                      onTap: _openHistoryAndClaimSheet,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppConfig.royalGold.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppConfig.royalGold.withOpacity(0.5)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.history, size: 14, color: AppConfig.royalGold),
                            SizedBox(width: 4),
                            Text('History & Claim', style: TextStyle(color: AppConfig.royalGold, fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '\$${depBal.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, fontFeatures: [FontFeature.tabularFigures()]),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConfig.emeraldMint,
                          foregroundColor: AppConfig.bgNavy,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () => showDialog(
                          context: context,
                          builder: (_) => DepositDialog(onSuccess: _loadData),
                        ),
                        icon: const Icon(Icons.add_circle_outline, size: 18),
                        label: const Text('Deposit', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppConfig.royalGold),
                          foregroundColor: AppConfig.royalGold,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () => _openWithdrawDialog(profitBal),
                        icon: const Icon(Icons.outbox_outlined, size: 18),
                        label: const Text('Withdraw', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppConfig.cardDark,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppConfig.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.layers, size: 16, color: AppConfig.royalGold),
                          SizedBox(width: 6),
                          Text('Active Plan Capital', style: TextStyle(color: AppConfig.textSecondary, fontSize: 11)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('\$${activeCapital.toStringAsFixed(2)}', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                      Text('${_plans.length} Running Vault(s)', style: const TextStyle(color: AppConfig.royalGold, fontSize: 11)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppConfig.cardDark,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppConfig.emeraldMint.withOpacity(0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.trending_up, size: 16, color: AppConfig.emeraldMint),
                          SizedBox(width: 6),
                          Text('Withdrawable Profit', style: TextStyle(color: AppConfig.textSecondary, fontSize: 11)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('\$${profitBal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: AppConfig.emeraldMint)),
                      const Text('Instant USDT Payout', style: const TextStyle(color: AppConfig.textSecondary, fontSize: 11)),
                    ],
                  ),
                ),
              ),
            ],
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
        ],
      ),
    );
  }
}

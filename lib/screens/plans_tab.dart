import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../services/api_client.dart';
import 'auth_screen.dart';

class PlansTab extends StatefulWidget {
  const PlansTab({super.key});

  @override
  State<PlansTab> createState() => _PlansTabState();
}

class _PlansTabState extends State<PlansTab> {
  double _availBal = 0.0;
  List<Map<String, dynamic>> _activePlans = [];
  bool _loading = true;

  static const List<Map<String, dynamic>> _plansList = [
    {
      'tier': 'Silver',
      'rate': 3.0,
      'min': 50.0,
      'max': 499.0,
      'ref': 10.0,
      'days': 30,
      'color': AppConfig.emeraldMint,
      'badge': 'STARTER VAULT',
    },
    {
      'tier': 'Gold',
      'rate': 3.5,
      'min': 500.0,
      'max': 1999.0,
      'ref': 35.0,
      'days': 30,
      'color': AppConfig.royalGold,
      'badge': 'PRIORITY YIELD',
    },
    {
      'tier': 'Platinum',
      'rate': 4.0,
      'min': 2000.0,
      'max': 4999.0,
      'ref': 100.0,
      'days': 30,
      'color': Color(0xFF38BDF8),
      'badge': 'EXECUTIVE POOL',
    },
    {
      'tier': 'Diamond VIP',
      'rate': 5.0,
      'min': 5000.0,
      'max': 50000.0,
      'ref': 250.0,
      'days': 30,
      'color': Color(0xFFC084FC),
      'badge': 'SOVEREIGN VAULT',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!ApiClient.isLoggedIn) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final p = await ApiClient.fetchUserProfile();
      final active = await ApiClient.fetchActivePlans();
      if (mounted) {
        setState(() {
          _availBal = double.tryParse('${p?['deposit_balance'] ?? 0}') ?? 0.0;
          _activePlans = active;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openBuyPlanDialog(Map<String, dynamic> plan) {
    if (!ApiClient.isLoggedIn) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen())).then((_) => _loadData());
      return;
    }

    final minAmt = (plan['min'] as num).toDouble();
    final maxAmt = (plan['max'] as num).toDouble();
    final rate = (plan['rate'] as num).toDouble();
    final refBonus = (plan['ref'] as num).toDouble();
    final amtCtrl = TextEditingController(text: minAmt.toStringAsFixed(0));
    bool autoRenew = false;
    bool submitting = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) {
          final amt = double.tryParse(amtCtrl.text.trim()) ?? 0.0;
          final dailyReturn = amt * (rate / 100.0);
          final total30d = dailyReturn * 30;

          return AlertDialog(
            backgroundColor: AppConfig.cardDark,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('${plan['tier']} Institutional Vault'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppConfig.emeraldMint.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Available Wallet Balance: \$${_availBal.toStringAsFixed(2)} USDT',
                      style: const TextStyle(color: AppConfig.emeraldMint, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amtCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Invest Amount (\$${minAmt.toInt()} - \$${maxAmt.toInt()})',
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (_) => setDlg(() {}),
                  ),
                  const SizedBox(height: 12),
                  Text('• Daily Base Profit: \$${dailyReturn.toStringAsFixed(2)} ($rate%)',
                      style: const TextStyle(color: AppConfig.emeraldMint, fontSize: 12, fontWeight: FontWeight.bold)),
                  Text('• 30-Day Total Return: \$${total30d.toStringAsFixed(2)} + Principal',
                      style: const TextStyle(color: Colors.white, fontSize: 12)),
                  const Text('• Hold Streak Bonus: +1% after Day 7, +2% after Day 15',
                      style: TextStyle(color: AppConfig.textSecondary, fontSize: 11)),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppConfig.emeraldMint,
                    title: const Text('Auto-Renew After 30 Days', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    value: autoRenew,
                    onChanged: (v) => setDlg(() => autoRenew = v),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: submitting ? null : () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
                onPressed: submitting
                    ? null
                    : () async {
                        if (amt < minAmt || amt > maxAmt) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Please enter between \$$minAmt and \$$maxAmt'), backgroundColor: AppConfig.coralRed),
                          );
                          return;
                        }
                        if (amt > _availBal) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Insufficient Available Balance.'), backgroundColor: AppConfig.coralRed),
                          );
                          return;
                        }
                        setDlg(() => submitting = true);
                        try {
                          await ApiClient.postSigned('/plan/activate', {
                            'tier': plan['tier'],
                            'principal': amt,
                            'daily_rate': rate,
                            'ref_bonus': refBonus,
                            'auto_renew': autoRenew,
                          });
                          if (ctx.mounted) Navigator.pop(ctx);
                          await _loadData();
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('${plan['tier']} Vault Activated!'), backgroundColor: AppConfig.emeraldMint),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('$e'.replaceAll('Exception: ', '')), backgroundColor: AppConfig.coralRed),
                            );
                          }
                        } finally {
                          if (ctx.mounted) setDlg(() => submitting = false);
                        }
                      },
                child: Text(submitting ? 'Activating...' : 'Activate Plan', style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppConfig.emeraldMint,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Institutional Staking Plans', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                  SizedBox(height: 2),
                  Text('30-Day Principal-Protected Yield', style: TextStyle(color: AppConfig.textSecondary, fontSize: 11)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppConfig.emeraldMint.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppConfig.emeraldMint.withOpacity(0.4)),
                ),
                child: Text(
                  _loading ? '...' : '\$${_availBal.toStringAsFixed(2)}',
                  style: const TextStyle(color: AppConfig.emeraldMint, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _plansList.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 12,
              mainAxisExtent: 258,
            ),
            itemBuilder: (_, i) {
              final p = _plansList[i];
              final Color accent = p['color'] as Color;
              return Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: AppConfig.cardDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: accent.withOpacity(0.45), width: 1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            p['badge'] as String,
                            style: TextStyle(color: accent, fontSize: 8.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(p['tier'] as String, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(
                          '${p['rate']}% Daily',
                          style: TextStyle(color: accent, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Range: \$${(p['min'] as num).toInt()}-\$${(p['max'] as num).toInt()}',
                            style: const TextStyle(color: AppConfig.textSecondary, fontSize: 11)),
                        const SizedBox(height: 2),
                        Text('Cycle: ${p['days']} Days • +\$${(p['ref'] as num).toInt()} Ref',
                            style: const TextStyle(color: AppConfig.textSecondary, fontSize: 10.5)),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 36,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accent,
                              foregroundColor: AppConfig.bgNavy,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () => _openBuyPlanDialog(p),
                            child: const Text('Activate', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          if (_activePlans.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text('Active Running Vaults', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ..._activePlans.map((ap) {
              final streak = int.tryParse('${ap['streak_days'] ?? 1}') ?? 1;
              final bonus = streak >= 15 ? '+2%' : (streak >= 7 ? '+1%' : 'Base');
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.bolt, color: AppConfig.emeraldMint),
                  title: Text('${ap['plan_tier']} • \$${ap['principal']} USDT',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text('Day ${ap['cycle_day'] ?? 1}/30 • Rate: ${ap['daily_rate']}% ($bonus Streak)',
                      style: const TextStyle(fontSize: 11, color: AppConfig.textSecondary)),
                  trailing: const Text('ACTIVE', style: TextStyle(color: AppConfig.emeraldMint, fontWeight: FontWeight.bold, fontSize: 11)),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

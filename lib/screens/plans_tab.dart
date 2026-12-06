import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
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
  bool _loading = true;

  static const List<Map<String, dynamic>> _tiers = [
    {
      'tier': 'Silver',
      'rate': 3.0,
      'min': 50.0,
      'max': 499.0,
      'ref': 10.0,
      'color': AppConfig.emeraldMint,
      'tag': 'STARTER INSTITUTIONAL VAULT',
    },
    {
      'tier': 'Gold',
      'rate': 3.5,
      'min': 500.0,
      'max': 1999.0,
      'ref': 35.0,
      'color': AppConfig.royalGold,
      'tag': 'PRIORITY YIELD VAULT',
    },
    {
      'tier': 'Platinum',
      'rate': 4.0,
      'min': 2000.0,
      'max': 4999.0,
      'ref': 100.0,
      'color': Color(0xFF38BDF8),
      'tag': 'EXECUTIVE LIQUIDITY POOL',
    },
    {
      'tier': 'Diamond VIP',
      'rate': 5.0,
      'min': 5000.0,
      'max': 50000.0,
      'ref': 250.0,
      'color': Color(0xFFC084FC),
      'tag': 'SOVEREIGN PRIVATE WEALTH',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadBalance();
  }

  Future<void> _loadBalance() async {
    if (!ApiClient.isLoggedIn) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final p = await ApiClient.fetchUserProfile();
      if (mounted) {
        setState(() {
          _availBal = double.tryParse('${p?['deposit_balance'] ?? 0}') ?? 0.0;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openActivateDialog(Map<String, dynamic> plan) {
    if (!ApiClient.isLoggedIn) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen())).then((_) => _loadBalance());
      return;
    }

    final minAmt = (plan['min'] as num).toDouble();
    final maxAmt = (plan['max'] as num).toDouble();
    final rate = (plan['rate'] as num).toDouble();
    final refBonus = (plan['ref'] as num).toDouble();
    final amtCtrl = TextEditingController(text: minAmt.toStringAsFixed(0));
    bool autoRenew = false;
    bool activating = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) {
          final amt = double.tryParse(amtCtrl.text.trim()) ?? 0.0;
          final dailyUsd = amt * (rate / 100.0);

          return AlertDialog(
            backgroundColor: AppConfig.cardDark,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('Activate ${plan['tier']} Vault'),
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
                      'Available Wallet: \$${_availBal.toStringAsFixed(2)} USDT',
                      style: const TextStyle(color: AppConfig.emeraldMint, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amtCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Principal Amount (\$${minAmt.toInt()} - \$${maxAmt.toInt()})',
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (_) => setDlg(() {}),
                  ),
                  const SizedBox(height: 10),
                  Text('• Base Daily Profit: \$${dailyUsd.toStringAsFixed(2)} / day ($rate%)',
                      style: const TextStyle(fontSize: 12, color: AppConfig.emeraldMint)),
                  const Text('• Hold Bonus: +1% after Day 7, +2% after Day 15',
                      style: TextStyle(fontSize: 11, color: AppConfig.textSecondary)),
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
              TextButton(onPressed: activating ? null : () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
                onPressed: activating
                    ? null
                    : () async {
                        if (amt < minAmt || amt > maxAmt) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Amount must be between \$$minAmt and \$$maxAmt'), backgroundColor: AppConfig.coralRed),
                          );
                          return;
                        }
                        if (amt > _availBal) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Insufficient Available Wallet balance.'), backgroundColor: AppConfig.coralRed),
                          );
                          return;
                        }
                        setDlg(() => activating = true);
                        try {
                          await ApiClient.postSigned('/plan/activate', {
                            'tier': plan['tier'],
                            'principal': amt,
                            'daily_rate': rate,
                            'ref_bonus': refBonus,
                            'auto_renew': autoRenew,
                          });
                          if (ctx.mounted) Navigator.pop(ctx);
                          await _loadBalance();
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
                          if (ctx.mounted) setDlg(() => activating = false);
                        }
                      },
                child: Text(activating ? 'Activating...' : 'Confirm & Stake', style: const TextStyle(fontWeight: FontWeight.bold)),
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
      onRefresh: _loadBalance,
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
                  Text('Institutional Staking Vaults', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(height: 3),
                  Text('30-Day Principal-Protected Yield Cycles', style: TextStyle(color: AppConfig.textSecondary, fontSize: 12)),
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
          const SizedBox(height: 16),
          ..._tiers.map((t) {
            final Color accent = t['color'] as Color;
            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppConfig.cardDark,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: accent.withOpacity(0.45), width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t['tag'] as String,
                              style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
                          const SizedBox(height: 4),
                          Text('${t['tier']} Tier', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: accent.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${t['rate']}% DAILY',
                          style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _infoCol('Allocation Range', '\$${(t['min'] as num).toInt()} – \$${(t['max'] as num).toInt()}'),
                      _infoCol('Cycle Duration', '30 Days'),
                      _infoCol('Partner Bonus', '+\$${(t['ref'] as num).toInt()} USDT'),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: AppConfig.bgNavy,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => _openActivateDialog(t),
                      child: Text('Activate ${t['tier']} Vault', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _infoCol(String label, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppConfig.textSecondary, fontSize: 11)),
        const SizedBox(height: 3),
        Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }
}

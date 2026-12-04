import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_config.dart';
import '../services/api_client.dart';
import '../services/security_service.dart';

class TeamTab extends StatefulWidget {
  const TeamTab({super.key});

  @override
  State<TeamTab> createState() => _TeamTabState();
}

class _TeamTabState extends State<TeamTab> {
  final _promoCtrl = TextEditingController();
  Map<String, dynamic>? _profile;
  bool _loading = true;
  bool _redeeming = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final p = await ApiClient.fetchUserProfile();
    if (mounted) setState(() => {_profile = p, _loading = false});
  }

  void _toast(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppConfig.coralRed : AppConfig.emeraldMint,
      ),
    );
  }

  Future<void> _redeemPromo() async {
    final code = _promoCtrl.text.trim();
    if (code.isEmpty) return;
    setState(() => _redeeming = true);
    try {
      final res = await ApiClient.postSigned('/v1/promo/redeem', {
        'code': code,
        'turnstile_token': 'app_native_verified',
      });
      _promoCtrl.clear();
      _toast('Promo credited: \$${res['credited_bonus']} to Deposit Wallet!');
      _load();
    } catch (e) {
      _toast(e.toString().replaceAll('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _redeeming = false);
    }
  }

  Future<void> _withdrawReferral() async {
    final refBal = double.tryParse('${_profile?['referral_balance'] ?? 0}') ?? 0.0;
    if (refBal < 50.0) {
      _toast('Minimum referral withdrawal is \$50.00', isError: true);
      return;
    }
    final ok = await SecurityService.authenticateBiometrics();
    if (!ok) return;

    try {
      await ApiClient.postSigned('/v1/withdraw/request', {
        'source_type': 'referral',
        'amount': refBal,
      });
      _toast('Referral withdrawal of \$${refBal.toStringAsFixed(2)} submitted!');
      _load();
    } catch (e) {
      _toast(e.toString().replaceAll('Exception: ', ''), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppConfig.emeraldMint));
    }

    final customId = _profile?['custom_user_id'] ?? 'AX-000000';
    final refBal = double.tryParse('${_profile?['referral_balance'] ?? 0}') ?? 0.0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Institutional Partner Network', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Your Partner Invite Code', style: TextStyle(color: AppConfig.textSecondary, fontSize: 12)),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(customId, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppConfig.emeraldMint)),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: customId));
                        _toast('Partner Invite Code copied!');
                      },
                      icon: const Icon(Icons.copy, size: 16),
                      label: const Text('Copy ID'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Earn \$2.50 (Starter) • \$5.00 (Silver) • \$7.50 (Gold) • \$10.00 (VIP) after your partner completes 7 active plan days.',
                  style: TextStyle(fontSize: 12, color: AppConfig.textSecondary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Cleared Referral Rewards', style: TextStyle(color: AppConfig.textSecondary, fontSize: 12)),
                const SizedBox(height: 4),
                Text('\$${refBal.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppConfig.royalGold)),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: AppConfig.royalGold)),
                    onPressed: _withdrawReferral,
                    child: const Text('Withdraw Referral Balance (Min \$50)', style: TextStyle(color: AppConfig.royalGold)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Redeem Institutional Promo Code', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _promoCtrl,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(hintText: 'Enter Code (e.g. AUREX10)', isDense: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
                      onPressed: _redeeming ? null : _redeemPromo,
                      child: Text(_redeeming ? '...' : 'Redeem'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

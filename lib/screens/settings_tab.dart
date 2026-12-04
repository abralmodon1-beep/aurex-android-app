import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/app_config.dart';
import '../services/api_client.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  Map<String, dynamic>? _profile;

  static const List<String> _tenRules = [
    '1. Principal-Only Profit: Daily returns & Hold Bonuses calculate strictly on original invested principal (no compounding).',
    '2. Hold Bonus & Streak Reset: +1% after Day 7, +2% after Day 15. Withdrawing profit resets ONLY that plan streak to Day 1.',
    '3. Early Plan Cancellation: Within 30 days refunds remaining principal minus prior profit & 5% fee. Post-Day 30 rollover has 0% fee.',
    '4. Idle Deposit 72h Rule: Uninvested Deposit Wallet funds require a 72-hour hold before withdrawal.',
    '5. Network Fee Policy: TRC20 +\$1.00, BEP20 +\$0.00 + unique micro-cent tag; 19 on-chain confirmations required.',
    '6. 24h Deposit Claim: Screenshot claims must be submitted within 24h; images auto-delete upon Admin resolution.',
    '7. 7-Day Referral Lock: Partner bonuses unlock after referred user completes 7 active plan days without cancelling.',
    '8. Minimum Withdrawal: \$50.00 minimum, 1 request per 24 hours, protected by Biometrics + PIN + 2FA.',
    '9. Security Freeze Locks: Password/PIN reset triggers 48h lock; new device or wallet change triggers 24h freeze.',
    '10. Zero-Retention KYC: Encrypted KYC images permanently delete upon approval; irreversible SHA-256 hash retained.',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await ApiClient.fetchUserProfile();
    if (mounted) setState(() => _profile = p);
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppConfig.cardDark,
        title: const Text('10 Institutional Policies'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: _tenRules.length,
            separatorBuilder: (_, __) => const Divider(height: 14),
            itemBuilder: (_, i) => Text(_tenRules[i], style: const TextStyle(fontSize: 12)),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wallet = _profile?['usdt_address'] ?? 'Not Bound Yet';
    final net = _profile?['usdt_network'] ?? '';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Vault Settings & Security', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Card(
          child: ListTile(
            leading: const Icon(Icons.account_balance_wallet, color: AppConfig.emeraldMint),
            title: const Text('Withdrawal USDT Address'),
            subtitle: Text('$net $wallet', style: const TextStyle(fontSize: 12)),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.system_update, color: AppConfig.royalGold),
            title: const Text('App Updates (GitHub / SourceForge)'),
            subtitle: const Text('Current Version: v${AppConfig.appVersion} (SHA-256 Verified)'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.gavel_outlined, color: AppConfig.emeraldMint),
            title: const Text('All 10 Institutional Rules & Policies'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showRulesDialog,
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppConfig.coralRed),
            foregroundColor: AppConfig.coralRed,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: () async {
            await Supabase.instance.client.auth.signOut();
          },
          icon: const Icon(Icons.logout),
          label: const Text('Sign Out Securely', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

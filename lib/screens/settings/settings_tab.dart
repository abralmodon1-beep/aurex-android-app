import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../core/app_colors.dart';
import '../../core/app_config.dart';
import '../../core/institutional_rules.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/member_rank_badge.dart';
import '../auth/auth_screen.dart';
import '../team/team_tab.dart';
import 'app_update_screen.dart';
import 'banks_wallets_screen.dart';
import 'crypto_wallet_screen.dart';
import 'kyc_id_scan_dialog.dart';
import 'profile_manage_screen.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});
  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  Map<String, dynamic>? _profile;
  bool _checkingUpdate = false;
  String? _latestVersion;
  String _latestApkUrl = '';
  String _releaseNotes = 'Latest institutional vault update.';

  @override
  void initState() {
    super.initState();
    _load();
  }
  bool _isNewer(String remote, String local) {
    final r = remote.replaceAll(RegExp(r'[^0-9.]'), '').split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final l = local.replaceAll(RegExp(r'[^0-9.]'), '').split('.').map((e) => int.tryParse(e) ?? 0).toList();
    for (int i = 0; i < 3; i++) {
      final rv = i < r.length ? r[i] : 0;
      final lv = i < l.length ? l[i] : 0;
      if (rv > lv) return true;
      if (rv < lv) return false;
    }
    return false;
  }

  Future<void> _fetchReleaseInfo() async {
    String ver = AppConfig.appVersion.trim();
    String url = '${AppConfig.workerBaseUrl}/download-apk';
    String notes = 'Latest institutional vault update.';

    try {
      final res = await http.get(Uri.parse('${AppConfig.workerBaseUrl}/latest-release')).timeout(const Duration(seconds: 7));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final remoteVer = '${data['latest_version'] ?? ''}'.trim();
        if (remoteVer.isNotEmpty && _isNewer(remoteVer, ver)) ver = remoteVer;
        if ('${data['apk_url'] ?? ''}'.startsWith('http')) url = '${data['apk_url']}';
        if ('${data['notes'] ?? ''}'.trim().isNotEmpty) notes = '${data['notes']}'.trim();
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        _latestVersion = ver;
        _latestApkUrl = url;
        _releaseNotes = notes;
      });
    }
  }

  Future<void> _load() async {
    if (AuthService.isLoggedIn) {
      final p = await ApiService.fetchUserProfile();
      if (mounted) setState(() => _profile = p);
    }
    await _fetchReleaseInfo();
  }

  Future<void> _openUpdateCenter() async {
    setState(() => _checkingUpdate = true);
    try {
      await _fetchReleaseInfo();
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AppUpdateScreen(
            currentVersion: AppConfig.appVersion,
            latestVersion: _latestVersion ?? AppConfig.appVersion,
            apkUrl: _latestApkUrl,
            notes: _releaseNotes,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _checkingUpdate = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    final loggedIn = AuthService.isLoggedIn;
    final isVerified = '${_profile?['kyc_status']}' == 'verified';
    final country = '${_profile?['kyc_country'] ?? 'Pakistan'}';
    final hasNew = _latestVersion != null && _isNewer(_latestVersion!, AppConfig.appVersion);
    final displayName = '${_profile?['full_name'] ?? _profile?['name'] ?? 'Manage Name, Photo & Account'}';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Vault Settings & Security', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            if (loggedIn) MemberRankBadge(rank: '${_profile?['member_rank'] ?? 'Silver'}'),
          ],
        ),
        const SizedBox(height: 14),
        Card(
          child: ListTile(
            leading: const Icon(Icons.manage_accounts_outlined, color: AppColors.royalGold),
            title: const Text('Profile Management', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(displayName, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileManageScreen(profile: _profile)));
              _load();
            },
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.groups, color: AppColors.emeraldMint),
            title: const Text('My Team & Referral Rewards', style: TextStyle(fontWeight: FontWeight.bold)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(appBar: AppBar(title: const Text('Team')), body: const TeamTab()))),
          ),
        ),
        Card(
          child: ListTile(
            leading: Icon(isVerified ? Icons.verified_user : Icons.camera_alt_outlined,
                color: isVerified ? AppColors.emeraldMint : AppColors.royalGold),
            title: const Text('Identity & AI Camera KYC', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(isVerified ? 'Verified ($country)' : 'Unverified • Scan ID to unlock banks'),
            onTap: isVerified ? null : () => KycIdScanDialog.show(context, currentCountry: country, onVerified: _load),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.account_balance, color: AppColors.royalGold),
            title: const Text('Banks & Digital Wallets', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Manage wallets, banks & local currency payouts'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              if (!isVerified) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Complete KYC first.')));
                return;
              }
              await Navigator.push(context, MaterialPageRoute(builder: (_) => BanksWalletsScreen(country: country, profile: _profile)));
              _load();
            },
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.currency_bitcoin, color: AppColors.emeraldMint),
            title: const Text('Crypto Wallet', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Manage USDT (TRC20 / BEP20) & instant payouts'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => CryptoWalletScreen(profile: _profile)));
              _load();
            },
          ),
        ),
        Card(
          child: ListTile(
            leading: Icon(Icons.system_update, color: hasNew ? AppColors.royalGold : AppColors.emeraldMint),
            title: Text(
              hasNew ? 'New Update Available: v$_latestVersion' : 'Updated (v${AppConfig.appVersion})',
              style: TextStyle(fontWeight: FontWeight.bold, color: hasNew ? AppColors.royalGold : Colors.white),
            ),
            subtitle: Text(_checkingUpdate ? 'Checking latest release...' : 'Tap to check or install update'),
            onTap: _checkingUpdate ? null : _openUpdateCenter,
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.gavel_outlined, color: AppColors.emeraldMint),
            title: const Text('All 10 Institutional Rules'),
            onTap: () => showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: AppColors.cardDark,
                title: const Text('10 Institutional Policies'),
                content: SizedBox(
                  width: double.maxFinite,
                  child: ListView(shrinkWrap: true, children: InstitutionalRules.all.map((r) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(r, style: const TextStyle(fontSize: 12)))).toList()),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (!loggedIn)
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldMint, foregroundColor: AppColors.bgNavy),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen())).then((_) => _load()),
            child: const Text('Sign In / Create Account'),
          )
        else
          OutlinedButton(
            style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.coralRed), foregroundColor: AppColors.coralRed),
            onPressed: () async {
              await AuthService.signOut();
              if (mounted) setState(() => _profile = null);
            },
            child: const Text('Sign Out Securely'),
          ),
      ],
    );
  }
}

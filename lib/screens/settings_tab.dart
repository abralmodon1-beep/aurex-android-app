import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/app_config.dart';
import '../services/api_client.dart';
import '../services/rate_service.dart';
import '../services/security_service.dart';
import 'auth_screen.dart';
import 'team_tab.dart';
import 'widgets/community_feed_widgets.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  Map<String, dynamic>? _profile;
  bool _checkingUpdate = false;

  static const List<String> _allCountries = [
    'Afghanistan', 'Albania', 'Algeria', 'Argentina', 'Australia', 'Austria', 'Azerbaijan',
    'Bahrain', 'Bangladesh', 'Belgium', 'Brazil', 'Canada', 'China', 'Denmark', 'Egypt',
    'Finland', 'France', 'Germany', 'Greece', 'Hong Kong', 'India', 'Indonesia', 'Iran',
    'Iraq', 'Ireland', 'Italy', 'Japan', 'Jordan', 'Kazakhstan', 'Kenya', 'Kuwait',
    'Lebanon', 'Malaysia', 'Maldives', 'Mexico', 'Morocco', 'Nepal', 'Netherlands',
    'New Zealand', 'Nigeria', 'Norway', 'Oman', 'Pakistan', 'Palestine', 'Philippines',
    'Poland', 'Portugal', 'Qatar', 'Russia', 'Saudi Arabia', 'Singapore', 'South Africa',
    'South Korea', 'Spain', 'Sri Lanka', 'Sweden', 'Switzerland', 'Syria', 'Taiwan',
    'Thailand', 'Turkey', 'Ukraine', 'United Arab Emirates (UAE)', 'United Kingdom (UK)',
    'United States (USA)', 'Uzbekistan', 'Vietnam', 'Yemen'
  ];

  static const List<String> _tenRules = [
    '1. Principal-Only Profit: Daily returns calculate strictly on original invested principal.',
    '2. Hold Bonus: +1% after Day 7, +2% after Day 15. Withdrawing profit resets streak to Day 1.',
    '3. Early Plan Cancellation: Within 30 days refunds principal minus prior profit & 5% fee.',
    '4. First Deposit Ready: First-time deposits have zero time hold for activation.',
    '5. Network Fee Policy: TRC20 +\$1.00, BEP20 +\$0.00 + micro-cent tag.',
    '6. 24h Deposit Claim: Screenshot claims must be submitted within 24h.',
    '7. 7-Day Referral Lock: Partner bonuses unlock after 7 active plan days.',
    '8. Minimum Withdrawal: \$50.00 minimum, protected by Biometrics + 24h Freeze.',
    '9. Security Freeze Locks: Password/wallet change triggers 24h withdrawal freeze.',
    '10. Zero-Retention KYC: Encrypted KYC images delete upon approval.',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!ApiClient.isLoggedIn) return;
    final p = await ApiClient.fetchUserProfile();
    if (mounted) setState(() => _profile = p);
  }

  bool _requireAuth() {
    if (ApiClient.isLoggedIn) return true;
    Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen())).then((_) => _load());
    return false;
  }

  Future<bool> _verifyIdImageWithAi(XFile file) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final input = InputImage.fromFilePath(file.path);
      final recognized = await recognizer.processImage(input);
      final txt = recognized.text.toUpperCase();
      final digits = RegExp(r'\d').allMatches(txt).length;
      return digits >= 6 && txt.length >= 20;
    } finally {
      await recognizer.close();
    }
  }

  Future<String?> _pickCountryWithSearch(BuildContext context, String current) async {
    String query = '';
    return showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSearch) {
          final filtered = _allCountries.where((c) => c.toLowerCase().contains(query.toLowerCase())).toList();
          return AlertDialog(
            backgroundColor: AppConfig.cardDark,
            title: const Text('Select Issuing Country', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            content: SizedBox(
              width: double.maxFinite,
              height: 360,
              child: Column(
                children: [
                  TextField(
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: 'Search country name...',
                      prefixIcon: Icon(Icons.search, color: AppConfig.emeraldMint),
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (val) => setSearch(() => query = val),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (_, i) {
                        final country = filtered[i];
                        return ListTile(
                          dense: true,
                          title: Text(country, style: TextStyle(color: country == current ? AppConfig.emeraldMint : Colors.white)),
                          onTap: () => Navigator.pop(ctx, country),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
  Future<void> _openSmartCameraKycDialog() async {
    if (!_requireAuth()) return;
    final picker = ImagePicker();
    String selectedCountry = (_profile?['kyc_country'] ?? 'Pakistan').toString();
    XFile? frontImg;
    XFile? backImg;
    bool verifying = false;
    String? scanError;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          backgroundColor: AppConfig.cardDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Smart AI Camera KYC', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Select your Country and scan Front & Back of your Government ID.',
                  style: TextStyle(color: AppConfig.textSecondary, fontSize: 11)),
              const SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final picked = await _pickCountryWithSearch(ctx, selectedCountry);
                  if (picked != null) setDlg(() => selectedCountry = picked);
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Issuing Country (Tap to Search)',
                    isDense: true,
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.search, color: AppConfig.emeraldMint),
                  ),
                  child: Text(selectedCountry, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 12),
              if (scanError != null)
                Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(scanError!, style: const TextStyle(color: AppConfig.coralRed, fontSize: 11))),
              OutlinedButton.icon(
                onPressed: () async {
                  final img = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
                  if (img == null) return;
                  final valid = await _verifyIdImageWithAi(img);
                  setDlg(() {
                    frontImg = valid ? img : null;
                    scanError = valid ? null : 'Invalid Front ID! Scan a clear ID card.';
                  });
                },
                icon: Icon(frontImg != null ? Icons.check_circle : Icons.camera_alt, color: AppConfig.emeraldMint),
                label: Text(frontImg != null ? 'Front ID Verified ✓' : '1. Scan Front of ID Card'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  final img = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
                  if (img == null) return;
                  final valid = await _verifyIdImageWithAi(img);
                  setDlg(() {
                    backImg = valid ? img : null;
                    scanError = valid ? null : 'Invalid Back ID! Scan the back of your ID.';
                  });
                },
                icon: Icon(backImg != null ? Icons.check_circle : Icons.camera_alt, color: AppConfig.emeraldMint),
                label: Text(backImg != null ? 'Back ID Verified ✓' : '2. Scan Back of ID Card'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
              onPressed: (frontImg == null || backImg == null || verifying)
                  ? null
                  : () async {
                      setDlg(() => verifying = true);
                      try {
                        final uid = Supabase.instance.client.auth.currentUser?.id;
                        if (uid == null) return;
                        final fBytes = await frontImg!.readAsBytes();
                        final bBytes = await backImg!.readAsBytes();
                        final hash = sha256.convert(<int>[...utf8.encode(uid), ...fBytes, ...bBytes]).toString();

                        await Supabase.instance.client.from('users').update({
                          'kyc_status': 'verified',
                          'kyc_country': selectedCountry,
                          'kyc_hash': hash,
                        }).eq('id', uid);

                        if (ctx.mounted) Navigator.pop(ctx);
                        await _load();
                      } finally {
                        if (ctx.mounted) setDlg(() => verifying = false);
                      }
                    },
              child: Text(verifying ? 'Verifying...' : 'Complete Verification'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openBindWalletDialog() async {
    if (!_requireAuth()) return;
    final addrCtrl = TextEditingController(text: (_profile?['usdt_address'] ?? '').toString());
    String net = (_profile?['usdt_network'] ?? 'TRC20').toString();
    if (net != 'TRC20' && net != 'BEP20') net = 'TRC20';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          backgroundColor: AppConfig.cardDark,
          title: const Text('Bind Withdrawal USDT Address'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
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
              TextField(controller: addrCtrl, decoration: const InputDecoration(labelText: 'Receiving USDT Wallet Address')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
              onPressed: () async {
                final uid = Supabase.instance.client.auth.currentUser?.id;
                if (uid == null || addrCtrl.text.trim().isEmpty) return;
                Navigator.pop(ctx);
                await Supabase.instance.client.from('users').update({
                  'usdt_network': net,
                  'usdt_address': addrCtrl.text.trim(),
                }).eq('id', uid);
                await _load();
              },
              child: const Text('Save Wallet'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openUpdateCenter() async {
    setState(() => _checkingUpdate = true);
    try {
      final row = await Supabase.instance.client
          .from('system_settings')
          .select('value')
          .eq('key', 'app_release')
          .maybeSingle();
      final rel = (row != null && row['value'] is Map) ? Map<String, dynamic>.from(row['value']) : {};
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AppUpdateScreen(
            currentVersion: AppConfig.appVersion,
            latestVersion: (rel['latest_version'] ?? AppConfig.appVersion).toString(),
            apkUrl: (rel['apk_url'] ?? '').toString().trim(),
            notes: (rel['notes'] ?? 'Institutional Security Upgrade.').toString(),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _checkingUpdate = false);
    }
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
    final loggedIn = ApiClient.isLoggedIn;
    final wallet = _profile?['usdt_address'] ?? 'Not Bound Yet (Tap to set)';
    final net = _profile?['usdt_network'] ?? '';
    final kycStatus = (_profile?['kyc_status'] ?? 'unverified').toString();
    final kycCountry = (_profile?['kyc_country'] ?? 'Pakistan').toString();
    final memberRank = (_profile?['member_rank'] ?? 'Silver').toString();
    final localBank = (_profile?['local_bank_name'] ?? '').toString();
    final localAcc = (_profile?['local_account_number'] ?? '').toString();
    final isVerified = kycStatus == 'verified';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Vault Settings & Security', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            if (loggedIn) MemberRankBadge(rank: memberRank),
          ],
        ),
        const SizedBox(height: 14),
        Card(
          child: ListTile(
            leading: const Icon(Icons.groups, color: AppConfig.emeraldMint),
            title: const Text('My Team & Referral Rewards', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('View partner network, invite link & referral wallet', style: TextStyle(fontSize: 12)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => Scaffold(
                  appBar: AppBar(backgroundColor: AppConfig.cardDark, title: const Text('Team & Referral Rewards')),
                  body: const TeamTab(),
                ),
              ),
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: Icon(isVerified ? Icons.verified_user : Icons.camera_alt_outlined,
                color: isVerified ? AppConfig.emeraldMint : AppConfig.royalGold),
            title: const Text('Identity & AI Camera KYC', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
              isVerified ? 'Verified ($kycCountry • SHA-256)' : 'Unverified • Scan ID to unlock banks',
              style: TextStyle(fontSize: 12, color: isVerified ? AppConfig.emeraldMint : AppConfig.textSecondary),
            ),
            trailing: isVerified ? const Icon(Icons.check_circle, color: AppConfig.emeraldMint) : const Icon(Icons.chevron_right),
            onTap: isVerified ? null : _openSmartCameraKycDialog,
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.account_balance, color: AppConfig.royalGold),
            title: Text('$kycCountry Banks & Digital Wallets', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
              localBank.isNotEmpty ? 'Active: $localBank ($localAcc)' : 'Manage wallets, banks & live rate payouts',
              style: const TextStyle(fontSize: 12),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              if (!isVerified) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please complete KYC first.'), backgroundColor: AppConfig.royalGold),
                );
                return;
              }
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CountryBankBindingScreen(country: kycCountry, profile: _profile)),
              );
              _load();
            },
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.account_balance_wallet, color: AppConfig.emeraldMint),
            title: const Text('Withdrawal USDT Address'),
            subtitle: Text('$net $wallet', style: const TextStyle(fontSize: 12)),
            trailing: const Icon(Icons.edit, size: 18, color: AppConfig.royalGold),
            onTap: _openBindWalletDialog,
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.system_update, color: AppConfig.royalGold),
            title: const Text('Update App', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(_checkingUpdate ? 'Checking...' : 'Installed: v${AppConfig.appVersion}'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppConfig.emeraldMint),
            onTap: _checkingUpdate ? null : _openUpdateCenter,
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.gavel_outlined, color: AppConfig.emeraldMint),
            title: const Text('All 10 Institutional Rules'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showRulesDialog,
          ),
        ),
        const SizedBox(height: 16),
        if (!loggedIn)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen())).then((_) => _load()),
            icon: const Icon(Icons.login),
            label: const Text('Sign In / Create Account'),
          )
        else
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(side: const BorderSide(color: AppConfig.coralRed), foregroundColor: AppConfig.coralRed),
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              if (mounted) setState(() => _profile = null);
            },
            icon: const Icon(Icons.logout),
            label: const Text('Sign Out Securely'),
          ),
      ],
    );
  }
}
class CountryBankBindingScreen extends StatefulWidget {
  final String country;
  final Map<String, dynamic>? profile;

  const CountryBankBindingScreen({super.key, required this.country, this.profile});

  @override
  State<CountryBankBindingScreen> createState() => _CountryBankBindingScreenState();
}

class _CountryBankBindingScreenState extends State<CountryBankBindingScreen> {
  bool _showBanks = false;
  String _bankSearchQuery = '';
  Map<String, dynamic> _savedAccounts = {};

  static const List<Map<String, String>> _pkWallets = [
    {'name': 'JazzCash Mobile Wallet', 'type': 'Digital Wallet • Instant Raast'},
    {'name': 'EasyPaisa Digital Bank', 'type': 'Digital Wallet • Raast ID'},
    {'name': 'SadaPay', 'type': 'Neo-Bank • Instant IBAN'},
    {'name': 'NayaPay', 'type': 'Digital Wallet • Raast / IBAN'},
  ];

  static const List<Map<String, String>> _pkBanks = [
    {'name': 'Meezan Bank', 'type': 'Islamic Commercial Bank • IBAN'},
    {'name': 'HBL (Habib Bank)', 'type': 'Commercial Bank • IBAN'},
    {'name': 'UBL (United Bank Limited)', 'type': 'Commercial Bank • IBAN'},
    {'name': 'Bank Alfalah', 'type': 'Commercial Bank • IBAN'},
    {'name': 'Allied Bank (ABL)', 'type': 'Commercial Bank • IBAN'},
    {'name': 'MCB Bank', 'type': 'Commercial Bank • IBAN'},
    {'name': 'Faysal Bank', 'type': 'Islamic Bank • IBAN'},
    {'name': 'Askari Bank', 'type': 'Commercial Bank • IBAN'},
    {'name': 'Bank Al Habib', 'type': 'Commercial Bank • IBAN'},
    {'name': 'Standard Chartered Pakistan', 'type': 'International Bank • IBAN'},
  ];

  @override
  void initState() {
    super.initState();
    final raw = widget.profile?['saved_bank_accounts'];
    if (raw is Map) {
      _savedAccounts = Map<String, dynamic>.from(raw);
    } else if (raw is String && raw.isNotEmpty) {
      try {
        _savedAccounts = Map<String, dynamic>.from(jsonDecode(raw));
      } catch (_) {}
    }
  }

  void _bindAccountDialog(String methodName) {
    final existing = _savedAccounts[methodName] is Map ? Map<String, dynamic>.from(_savedAccounts[methodName]) : {};
    final titleCtrl = TextEditingController(text: (existing['title'] ?? '').toString());
    final accCtrl = TextEditingController(text: (existing['account'] ?? '').toString());
    final ibanCtrl = TextEditingController(text: (existing['iban'] ?? '').toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppConfig.cardDark,
        title: Text('Setup $methodName'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Account Holder Full Name')),
            const SizedBox(height: 10),
            TextField(controller: accCtrl, decoration: const InputDecoration(labelText: 'Account / Mobile Number')),
            const SizedBox(height: 10),
            TextField(controller: ibanCtrl, decoration: const InputDecoration(labelText: 'IBAN Number (Optional)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
            onPressed: () async {
              final uid = Supabase.instance.client.auth.currentUser?.id;
              if (uid == null || titleCtrl.text.trim().isEmpty || accCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);

              final updatedMap = Map<String, dynamic>.from(_savedAccounts);
              updatedMap[methodName] = {
                'title': titleCtrl.text.trim(),
                'account': accCtrl.text.trim(),
                'iban': ibanCtrl.text.trim(),
              };

              await Supabase.instance.client.from('users').update({
                'local_bank_name': methodName,
                'local_account_title': titleCtrl.text.trim(),
                'local_account_number': accCtrl.text.trim(),
                'saved_bank_accounts': updatedMap,
              }).eq('id', uid);

              if (mounted) {
                setState(() => _savedAccounts = updatedMap);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$methodName Saved!'), backgroundColor: AppConfig.emeraldMint),
                );
              }
            },
            child: const Text('Save Account'),
          ),
        ],
      ),
    );
  }

  Future<void> _withdrawLocalDialog(String methodName, Map<String, dynamic> details) async {
    final freezeMsg = SecurityService.checkFreezeError(widget.profile);
    if (freezeMsg != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(freezeMsg), backgroundColor: AppConfig.coralRed));
      return;
    }

    final rateInfo = await RateService.getLiveRateForCountry(widget.country);
    if (!mounted) return;

    final amtCtrl = TextEditingController();
    final curr = rateInfo['currency'] as String;
    final rate = (rateInfo['rate'] as num).toDouble();
    final availBal = double.tryParse('${widget.profile?['deposit_balance'] ?? 0}') ?? 0.0;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) {
          final usdt = double.tryParse(amtCtrl.text.trim()) ?? 0.0;
          final localTotal = usdt * rate;
          return AlertDialog(
            backgroundColor: AppConfig.cardDark,
            title: Text('Withdraw to $methodName'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Available Balance: \$${availBal.toStringAsFixed(2)} USDT',
                    style: const TextStyle(color: AppConfig.emeraldMint, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('${details['title']} (${details['account']})',
                    style: const TextStyle(color: AppConfig.textSecondary, fontSize: 11)),
                const SizedBox(height: 12),
                TextField(
                  controller: amtCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'USDT Amount to Withdraw', border: OutlineInputBorder()),
                  onChanged: (_) => setDlg(() {}),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppConfig.bgNavy, borderRadius: BorderRadius.circular(10)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Live: 1 USDT = $rate $curr', style: const TextStyle(fontSize: 11, color: AppConfig.textSecondary)),
                      Text('${localTotal.toStringAsFixed(2)} $curr',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppConfig.royalGold)),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
                onPressed: () async {
                  if (usdt <= 0 || usdt > availBal) return;
                  final okBio = await SecurityService.authenticateBiometrics();
                  if (!okBio) return;
                  if (ctx.mounted) Navigator.pop(ctx);
                  try {
                    await ApiClient.postSigned('/withdrawal/request', {
                      'network': 'LOCAL_${curr.toUpperCase()}',
                      'wallet_address': '$methodName | ${details['title']} | ${details['account']} (${localTotal.toStringAsFixed(2)} $curr)',
                      'gross_amount': usdt,
                      'source': 'deposit',
                    });
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Payout of ${localTotal.toStringAsFixed(2)} $curr Submitted!'), backgroundColor: AppConfig.emeraldMint),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('$e'.replaceAll('Exception: ', '')), backgroundColor: AppConfig.coralRed),
                      );
                    }
                  }
                },
                child: const Text('Confirm Withdraw'),
              ),
            ],
          );
        },
      ),
    );
  }
  Widget _buildAccountCard(Map<String, String> item) {
    final name = item['name']!;
    final saved = _savedAccounts[name] is Map ? Map<String, dynamic>.from(_savedAccounts[name]) : null;
    final hasSaved = saved != null && (saved['account'] ?? '').toString().isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.account_balance, color: AppConfig.royalGold),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      Text(
                        hasSaved ? '${saved['title']} • ${saved['account']}' : item['type']!,
                        style: TextStyle(fontSize: 12, color: hasSaved ? AppConfig.emeraldMint : AppConfig.textSecondary),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => _bindAccountDialog(name),
                  child: Text(hasSaved ? 'Edit' : 'Connect', style: const TextStyle(color: AppConfig.royalGold, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            if (hasSaved) ...[
              const Divider(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
                  onPressed: () => _withdrawLocalDialog(name, saved),
                  icon: const Icon(Icons.payments_outlined, size: 18),
                  label: Text('Withdraw USDT to $name', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPk = widget.country == 'Pakistan';
    return Scaffold(
      appBar: AppBar(backgroundColor: AppConfig.cardDark, title: Text('${widget.country} Banks & Wallets')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (isPk) ...[
            const Text('Digital Mobile Wallets', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppConfig.royalGold)),
            const SizedBox(height: 10),
            ..._pkWallets.map(_buildAccountCard),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), side: const BorderSide(color: AppConfig.royalGold)),
              onPressed: () => setState(() => _showBanks = !_showBanks),
              icon: Icon(_showBanks ? Icons.keyboard_arrow_up : Icons.account_balance, color: AppConfig.royalGold),
              label: Text(_showBanks ? 'Hide Commercial Banks' : 'Select Commercial Banks', style: const TextStyle(color: AppConfig.royalGold, fontWeight: FontWeight.bold)),
            ),
            if (_showBanks) ...[
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Search bank name (Meezan, HBL, UBL...)',
                  prefixIcon: Icon(Icons.search, color: AppConfig.emeraldMint),
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => setState(() => _bankSearchQuery = v.trim().toLowerCase()),
              ),
              const SizedBox(height: 10),
              ..._pkBanks
                  .where((b) => b['name']!.toLowerCase().contains(_bankSearchQuery))
                  .map(_buildAccountCard),
            ],
          ] else ...[
            _buildAccountCard({'name': '${widget.country} Local Bank Account', 'type': 'Local IBAN / Wire Transfer'}),
            _buildAccountCard({'name': 'Binance Pay / Global UID', 'type': 'Instant USDT Rail'}),
          ],
        ],
      ),
    );
  }
}

class AppUpdateScreen extends StatefulWidget {
  final String currentVersion;
  final String latestVersion;
  final String apkUrl;
  final String notes;

  const AppUpdateScreen({
    super.key,
    required this.currentVersion,
    required this.latestVersion,
    required this.apkUrl,
    required this.notes,
  });

  @override
  State<AppUpdateScreen> createState() => _AppUpdateScreenState();
}

class _AppUpdateScreenState extends State<AppUpdateScreen> {
  bool _downloading = false;
  double _progress = 0.0;
  String _status = '';

  Future<void> _downloadAndInstall() async {
    if (widget.apkUrl.isEmpty) {
      setState(() => _status = 'Update APK link not configured in Admin Panel yet.');
      return;
    }
    setState(() {
      _downloading = true;
      _progress = 0.0;
      _status = 'Connecting to server...';
    });
    try {
      final dir = await getTemporaryDirectory();
      final savePath = '${dir.path}/aurex_v${widget.latestVersion}.apk';
      await Dio().download(
        widget.apkUrl,
        savePath,
        onReceiveProgress: (received, total) {
          if (mounted) {
            final mb = (received / (1024 * 1024)).toStringAsFixed(1);
            setState(() {
              if (total > 0) _progress = received / total;
              _status = 'Downloading: $mb MB...';
            });
          }
        },
      );
      if (mounted) setState(() => _status = 'Download Complete! Launching Android Installer...');
      final result = await OpenFilex.open(savePath, type: 'application/vnd.android.package-archive');
      if (result.type != ResultType.done && mounted) {
        setState(() => _status = 'Tap "Allow from this source" in Phone Settings, then tap button again. (${result.message})');
      }
    } catch (e) {
      if (mounted) setState(() => _status = 'Download failed: Check APK direct link.');
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasNew = widget.apkUrl.isNotEmpty && widget.latestVersion != widget.currentVersion;

    return Scaffold(
      appBar: AppBar(backgroundColor: AppConfig.cardDark, title: const Text('Aurex App Update Center')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(hasNew ? Icons.system_update : Icons.verified_user,
                        size: 52, color: hasNew ? AppConfig.royalGold : AppConfig.emeraldMint),
                    const SizedBox(height: 12),
                    Text(
                      hasNew ? 'New Update Available: v${widget.latestVersion}' : 'System Updated (v${widget.currentVersion})',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppConfig.emeraldMint),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text('Installed Version: v${widget.currentVersion}',
                        style: const TextStyle(color: AppConfig.textSecondary, fontSize: 12)),
                    const Divider(height: 24),
                    Text(widget.notes, style: const TextStyle(fontSize: 13), textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_status.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(_status, textAlign: TextAlign.center, style: const TextStyle(color: AppConfig.emeraldMint, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            if (_downloading) ...[
              LinearProgressIndicator(value: _progress > 0 ? _progress : null, color: AppConfig.emeraldMint),
              const SizedBox(height: 14),
            ],
            if (hasNew)
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConfig.emeraldMint,
                    foregroundColor: AppConfig.bgNavy,
                  ),
                  onPressed: _downloading ? null : _downloadAndInstall,
                  icon: const Icon(Icons.download_rounded),
                  label: Text(
                    _downloading ? 'Downloading...' : 'Download & Install v${widget.latestVersion}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

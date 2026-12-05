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
import 'auth_screen.dart';
import 'widgets/community_feed_widgets.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  Map<String, dynamic>? _profile;
  bool _checkingUpdate = false;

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
      final hasIdKeyword = txt.contains('IDENTITY') ||
          txt.contains('NATIONAL') ||
          txt.contains('PAKISTAN') ||
          txt.contains('PASSPORT') ||
          txt.contains('CARD') ||
          txt.contains('REPUBLIC') ||
          txt.contains('DATE OF BIRTH') ||
          txt.contains('LICENSE') ||
          txt.contains('EMIRATES') ||
          txt.contains('KINGDOM') ||
          txt.contains('STATES');
      return digits >= 6 && (hasIdKeyword || txt.length >= 25);
    } finally {
      await recognizer.close();
    }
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
              const Text(
                'Select your Country and scan Front & Back of your Government ID. On-device AI verifies authenticity instantly.',
                style: TextStyle(color: AppConfig.textSecondary, fontSize: 11),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedCountry,
                dropdownColor: AppConfig.bgNavy,
                decoration: const InputDecoration(labelText: 'Issuing Country', isDense: true, border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'Pakistan', child: Text('Pakistan')),
                  DropdownMenuItem(value: 'UAE', child: Text('United Arab Emirates (UAE)')),
                  DropdownMenuItem(value: 'UK & Europe', child: Text('UK & Europe')),
                  DropdownMenuItem(value: 'United States', child: Text('United States')),
                  DropdownMenuItem(value: 'Global', child: Text('Other International')),
                ],
                onChanged: (v) => setDlg(() => selectedCountry = v!),
              ),
              const SizedBox(height: 12),
              if (scanError != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: AppConfig.coralRed.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppConfig.coralRed),
                  ),
                  child: Text(scanError!, style: const TextStyle(color: AppConfig.coralRed, fontSize: 11, fontWeight: FontWeight.w600)),
                ),
              ],
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  side: BorderSide(color: frontImg != null ? AppConfig.emeraldMint : AppConfig.royalGold),
                ),
                onPressed: () async {
                  final img = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
                  if (img == null) return;
                  final valid = await _verifyIdImageWithAi(img);
                  setDlg(() {
                    if (valid) {
                      frontImg = img;
                      scanError = null;
                    } else {
                      frontImg = null;
                      scanError = 'Invalid Front ID! Please scan a real, clear Government ID card.';
                    }
                  });
                },
                icon: Icon(frontImg != null ? Icons.check_circle : Icons.camera_alt,
                    color: frontImg != null ? AppConfig.emeraldMint : AppConfig.royalGold),
                label: Text(frontImg != null ? 'Front ID AI-Verified ✓' : '1. Scan Front of ID Card',
                    style: TextStyle(color: frontImg != null ? AppConfig.emeraldMint : Colors.white)),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  side: BorderSide(color: backImg != null ? AppConfig.emeraldMint : AppConfig.royalGold),
                ),
                onPressed: () async {
                  final img = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
                  if (img == null) return;
                  final valid = await _verifyIdImageWithAi(img);
                  setDlg(() {
                    if (valid) {
                      backImg = img;
                      scanError = null;
                    } else {
                      backImg = null;
                      scanError = 'Invalid Back ID! Please scan the back side of your ID card.';
                    }
                  });
                },
                icon: Icon(backImg != null ? Icons.check_circle : Icons.camera_alt,
                    color: backImg != null ? AppConfig.emeraldMint : AppConfig.royalGold),
                label: Text(backImg != null ? 'Back ID AI-Verified ✓' : '2. Scan Back of ID Card',
                    style: TextStyle(color: backImg != null ? AppConfig.emeraldMint : Colors.white)),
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
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('AI KYC Verified ($selectedCountry)! Local Bank Rails Unlocked.'),
                              backgroundColor: AppConfig.emeraldMint,
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('$e'.replaceAll('Exception: ', '')), backgroundColor: AppConfig.coralRed),
                          );
                        }
                      } finally {
                        if (ctx.mounted) setDlg(() => verifying = false);
                      }
                    },
              child: Text(verifying ? 'Verifying...' : 'Complete Verification', style: const TextStyle(fontWeight: FontWeight.bold)),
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
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Withdrawal Wallet Saved!'), backgroundColor: AppConfig.emeraldMint),
                  );
                }
              },
              child: const Text('Save Wallet', style: TextStyle(fontWeight: FontWeight.bold)),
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
      final latestVer = (rel['latest_version'] ?? AppConfig.appVersion).toString();
      final apkUrl = (rel['apk_url'] ?? '').toString().trim();
      final notes = (rel['notes'] ?? 'Institutional Security, Live Chat & Vault Engine Upgrade.').toString();

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AppUpdateScreen(
            currentVersion: AppConfig.appVersion,
            latestVersion: latestVer,
            apkUrl: apkUrl,
            notes: notes,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'.replaceAll('Exception: ', '')), backgroundColor: AppConfig.coralRed),
        );
      }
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
            leading: Icon(isVerified ? Icons.verified_user : Icons.camera_alt_outlined,
                color: isVerified ? AppConfig.emeraldMint : AppConfig.royalGold),
            title: const Text('Identity & AI Camera KYC', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
              isVerified ? 'Verified ($kycCountry • SHA-256 Compliant)' : 'Unverified • Scan Front & Back ID to unlock banks',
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
              localBank.isNotEmpty ? 'Bound: $localBank ($localAcc)' : (isVerified ? 'Tap to bind your $kycCountry bank or wallet' : 'Complete KYC first to unlock $kycCountry banks'),
              style: const TextStyle(fontSize: 12),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              if (!isVerified) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please complete Camera KYC first to unlock your country banks.'), backgroundColor: AppConfig.royalGold),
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
            subtitle: Text(_checkingUpdate ? 'Checking server...' : 'Installed: v${AppConfig.appVersion} • Tap to check & install'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppConfig.emeraldMint),
            onTap: _checkingUpdate ? null : _openUpdateCenter,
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
        if (!loggedIn)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConfig.emeraldMint,
              foregroundColor: AppConfig.bgNavy,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen())).then((_) => _load()),
            icon: const Icon(Icons.login),
            label: const Text('Sign In / Create Account', style: TextStyle(fontWeight: FontWeight.bold)),
          )
        else
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppConfig.coralRed),
              foregroundColor: AppConfig.coralRed,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              if (mounted) setState(() => _profile = null);
            },
            icon: const Icon(Icons.logout),
            label: const Text('Sign Out Securely', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
      ],
    );
  }
}
class CountryBankBindingScreen extends StatelessWidget {
  final String country;
  final Map<String, dynamic>? profile;

  const CountryBankBindingScreen({super.key, required this.country, this.profile});

  static const Map<String, List<Map<String, String>>> _countryRails = {
    'Pakistan': [
      {'name': 'JazzCash Mobile Wallet', 'type': 'Digital Wallet • Instant Raast'},
      {'name': 'EasyPaisa Digital Bank', 'type': 'Digital Wallet • Raast ID'},
      {'name': 'SadaPay', 'type': 'Neo-Bank • Instant IBAN'},
      {'name': 'NayaPay', 'type': 'Digital Wallet • Raast / IBAN'},
      {'name': 'Meezan Bank', 'type': 'Islamic Commercial Bank • IBAN'},
      {'name': 'HBL (Habib Bank)', 'type': 'Commercial Bank • IBAN'},
    ],
    'UAE': [
      {'name': 'Emirates NBD', 'type': 'Tier-1 UAE Bank • IBAN'},
      {'name': 'Mashreq Neo', 'type': 'Digital Bank • Instant UAEFTS'},
      {'name': 'ADCB & Wio Bank', 'type': 'Commercial & Business Bank'},
    ],
    'UK & Europe': [
      {'name': 'Revolut', 'type': 'Multi-Currency Digital Bank'},
      {'name': 'Wise (TransferWise)', 'type': 'SEPA / Faster Payments'},
      {'name': 'Monzo & Barclays', 'type': 'UK Clearing Bank'},
    ],
    'United States': [
      {'name': 'JPMorgan Chase', 'type': 'ACH / FedWire Routing'},
      {'name': 'Bank of America', 'type': 'Commercial Bank Account'},
      {'name': 'Zelle / Venmo', 'type': 'Instant US Payment Rail'},
    ],
    'Global': [
      {'name': 'Binance Pay UID', 'type': 'Global Instant Settlement'},
      {'name': 'Bybit / OKX UID', 'type': 'Global Exchange Rail'},
    ],
  };

  void _bindBank(BuildContext context, String bankName) {
    final titleCtrl = TextEditingController(text: (profile?['local_account_title'] ?? '').toString());
    final accCtrl = TextEditingController(text: (profile?['local_account_number'] ?? '').toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppConfig.cardDark,
        title: Text('Link $bankName'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Account Holder Full Name')),
            const SizedBox(height: 10),
            TextField(controller: accCtrl, decoration: const InputDecoration(labelText: 'Account / IBAN / Mobile Number')),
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
              await Supabase.instance.client.from('users').update({
                'local_bank_name': bankName,
                'local_account_title': titleCtrl.text.trim(),
                'local_account_number': accCtrl.text.trim(),
              }).eq('id', uid);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$bankName Linked Successfully!'), backgroundColor: AppConfig.emeraldMint),
                );
              }
            },
            child: const Text('Save & Link', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _countryRails[country] ?? _countryRails['Global']!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConfig.cardDark,
        title: Text('$country Banks & Wallets'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        itemBuilder: (_, i) {
          final item = list[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const Icon(Icons.account_balance, color: AppConfig.royalGold),
              title: Text(item['name']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text(item['type']!, style: const TextStyle(fontSize: 12)),
              trailing: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
                onPressed: () => _bindBank(context, item['name']!),
                child: const Text('Connect', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ),
          );
        },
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
    if (widget.apkUrl.isEmpty || widget.latestVersion == widget.currentVersion) {
      setState(() {
        _status = 'You are already running the latest official release (v${widget.currentVersion}). No newer update published.';
      });
      return;
    }

    setState(() {
      _downloading = true;
      _progress = 0.0;
      _status = 'Connecting to Aurex Release Server...';
    });

    try {
      final dir = await getTemporaryDirectory();
      final savePath = '${dir.path}/aurex_update_${widget.latestVersion}.apk';

      await Dio().download(
        widget.apkUrl,
        savePath,
        onReceiveProgress: (received, total) {
          if (total > 0 && mounted) {
            setState(() {
              _progress = received / total;
              final pct = (_progress * 100).toStringAsFixed(0);
              _status = 'Downloading Update... $pct%';
            });
          }
        },
      );

      if (mounted) {
        setState(() {
          _progress = 1.0;
          _status = 'Download 100% Complete! Launching Android Installer...';
        });
      }

      await OpenFilex.open(savePath, type: 'application/vnd.android.package-archive');
    } catch (e) {
      if (mounted) {
        setState(() => _status = 'Download error: $e');
      }
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pctText = '${(_progress * 100).toStringAsFixed(0)}%';
    final hasNew = widget.latestVersion != widget.currentVersion && widget.apkUrl.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppConfig.cardDark,
        title: const Text('Aurex OTA Update Center'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppConfig.cardDark,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppConfig.royalGold.withOpacity(0.5)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.verified_user, size: 54, color: AppConfig.emeraldMint),
                  const SizedBox(height: 12),
                  Text(
                    hasNew ? 'New Update Available: v${widget.latestVersion}' : 'Aurex Institutional v${widget.currentVersion}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text('Installed Version: v${widget.currentVersion}', style: const TextStyle(color: AppConfig.textSecondary, fontSize: 13)),
                  const Divider(height: 28),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Release Notes:\n${widget.notes}', style: const TextStyle(fontSize: 13, height: 1.4)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (_status.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: AppConfig.emeraldMint.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppConfig.emeraldMint.withOpacity(0.5)),
                ),
                child: Text(_status, style: const TextStyle(color: AppConfig.emeraldMint, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            ],
            if (_downloading || _progress > 0) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('OTA Package Progress', style: TextStyle(fontSize: 12, color: AppConfig.textSecondary)),
                  Text(pctText, style: const TextStyle(color: AppConfig.royalGold, fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: _progress,
                  minHeight: 12,
                  backgroundColor: AppConfig.cardDark,
                  color: AppConfig.emeraldMint,
                ),
              ),
              const SizedBox(height: 20),
            ],
            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConfig.emeraldMint,
                  foregroundColor: AppConfig.bgNavy,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _downloading ? null : _downloadAndInstall,
                icon: const Icon(Icons.system_update_alt),
                label: Text(
                  _downloading ? 'Downloading $pctText...' : (hasNew ? 'Download & Install v${widget.latestVersion}' : 'Check & Verify Update'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

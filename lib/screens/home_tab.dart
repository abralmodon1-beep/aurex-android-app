import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/app_config.dart';
import '../services/api_client.dart';
import '../services/security_service.dart';
import 'auth_screen.dart';
import 'widgets/community_feed_widgets.dart';
import 'widgets/deposit_dialog.dart';
import 'widgets/qr_wallet_scanner.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  Map<String, dynamic>? _profile;
  List<Map<String, dynamic>> _plans = [];
  List<Map<String, dynamic>> _allPlansHistory = [];
  List<Map<String, dynamic>> _deposits = [];
  List<Map<String, dynamic>> _withdrawals = [];
  bool _loading = true;
  Timer? _liveProfitTimer;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _liveProfitTimer?.cancel();
    super.dispose();
  }

  void _startLiveTicker() {
    _liveProfitTimer?.cancel();
    _liveProfitTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _plans.isNotEmpty) setState(() {});
    });
  }

  double _calculateLiveAccruedProfit() {
    double liveAccrued = 0.0;
    final now = DateTime.now();
    for (final p in _plans) {
      final principal = double.tryParse('${p['principal'] ?? p['amount'] ?? 0}') ?? 0.0;
      final streak = int.tryParse('${p['streak_days'] ?? 1}') ?? 1;
      final bonus = streak >= 15 ? 2.0 : (streak >= 7 ? 1.0 : 0.0);
      final rate = (double.tryParse('${p['daily_rate'] ?? 3}') ?? 3.0) + bonus;
      final dailyProfit = principal * (rate / 100.0);
      final lastPayout = DateTime.tryParse('${p['last_payout_at'] ?? p['created_at'] ?? ''}') ?? now;
      final elapsedSeconds = now.difference(lastPayout).inSeconds.clamp(0, 86400);
      liveAccrued += dailyProfit * (elapsedSeconds / 86400.0);
    }
    return liveAccrued;
  }

  Future<void> _loadData() async {
    if (!ApiClient.isLoggedIn) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ApiClient.fetchUserProfile(),
        ApiClient.fetchActivePlans(),
        ApiClient.fetchAllPlansHistory(),
        ApiClient.fetchDeposits(),
        ApiClient.fetchWithdrawals(),
      ]);
      var prof = results[0] as Map<String, dynamic>?;
      var activePlansList = List<Map<String, dynamic>>.from(results[1] as List);
      var allPlansList = List<Map<String, dynamic>>.from(results[2] as List);
      final authUser = Supabase.instance.client.auth.currentUser;
      if (authUser != null) {
        try {
          final directProf = await ApiClient.fetchUserProfile();
          if (directProf != null) {
            prof = {...?prof, ...directProf};
          }
          final directPlans = await Supabase.instance.client
              .from('user_plans')
              .select()
              .eq('user_id', authUser.id)
              .order('created_at', ascending: false);
          final parsedPlans = List<Map<String, dynamic>>.from(directPlans);
          if (parsedPlans.isNotEmpty) {
            allPlansList = parsedPlans;
            activePlansList = parsedPlans
                .where((p) => (p['status'] ?? '').toString().toLowerCase() == 'active')
                .toList();
          }
        } catch (_) {}
      }
      if (mounted) {
        setState(() {
          _profile = prof;
          _plans = activePlansList;
          _allPlansHistory = allPlansList;
          _deposits = results[3] as List<Map<String, dynamic>>;
          _withdrawals = results[4] as List<Map<String, dynamic>>;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
        _startLiveTicker();
      }
    }
  }

  String _formatDateTime(dynamic raw) {
    if (raw == null) return 'Recent';
    final dt = DateTime.tryParse(raw.toString())?.toLocal();
    if (dt == null) return raw.toString();
    final d = '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    final t = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    return '$d • $t';
  }

  bool _requireAuth() {
    if (ApiClient.isLoggedIn) return true;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppConfig.cardDark,
        title: const Text('Member Sign In Required'),
        content: const Text('Please sign in to access your vault and wallet.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Later')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
            onPressed: () async {
              Navigator.pop(ctx);
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
              _loadData();
            },
            child: const Text('Sign In'),
          ),
        ],
      ),
    );
    return false;
  }
  void _openHistorySheet() {
    if (!_requireAuth()) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppConfig.cardDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => DefaultTabController(
        length: 3,
        child: SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.78,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 10, 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Complete Account History', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
              ),
              const TabBar(
                indicatorColor: AppConfig.emeraldMint,
                labelColor: AppConfig.emeraldMint,
                unselectedLabelColor: AppConfig.textSecondary,
                tabs: [
                  Tab(text: 'Deposits'),
                  Tab(text: 'Plans'),
                  Tab(text: 'Withdrawals'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _deposits.isEmpty
                        ? const Center(child: Text('No deposits found', style: TextStyle(color: AppConfig.textSecondary)))
                        : ListView.builder(
                            padding: const EdgeInsets.all(14),
                            itemCount: _deposits.length,
                            itemBuilder: (_, i) {
                              final d = _deposits[i];
                              final st = (d['status'] ?? 'processing').toString();
                              final ok = st == 'confirmed';
                              final rej = st == 'rejected';
                              final col = ok ? AppConfig.emeraldMint : (rej ? AppConfig.coralRed : AppConfig.royalGold);
                              return Card(
                                color: AppConfig.bgNavy,
                                child: ListTile(
                                  leading: Icon(ok ? Icons.check_circle : (rej ? Icons.cancel : Icons.schedule), color: col),
                                  title: Text('${d['network']} • \$${d['credited_amount'] ?? d['expected_amount']} USDT',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  subtitle: Text(_formatDateTime(d['created_at']), style: const TextStyle(fontSize: 11)),
                                  trailing: Text(st.toUpperCase(), style: TextStyle(color: col, fontWeight: FontWeight.bold, fontSize: 11)),
                                ),
                              );
                            },
                          ),
                    _allPlansHistory.isEmpty
                        ? const Center(child: Text('No plan history found', style: TextStyle(color: AppConfig.textSecondary)))
                        : ListView.builder(
                            padding: const EdgeInsets.all(14),
                            itemCount: _allPlansHistory.length,
                            itemBuilder: (_, i) {
                              final p = _allPlansHistory[i];
                              final st = (p['status'] ?? 'active').toString();
                              final isActive = st == 'active';
                              return Card(
                                color: AppConfig.bgNavy,
                                child: ListTile(
                                  leading: Icon(isActive ? Icons.layers : Icons.cancel_outlined,
                                      color: isActive ? AppConfig.emeraldMint : AppConfig.coralRed),
                                  title: Text('${p['plan_tier']} Plan • \$${p['principal'] ?? p['amount']} USDT',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  subtitle: Text(
                                    isActive
                                        ? 'Activated: ${_formatDateTime(p['created_at'])}'
                                        : 'Cancelled: ${_formatDateTime(p['updated_at'] ?? p['created_at'])}',
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  trailing: Text(st.toUpperCase(),
                                      style: TextStyle(color: isActive ? AppConfig.emeraldMint : AppConfig.coralRed, fontWeight: FontWeight.bold, fontSize: 11)),
                                ),
                              );
                            },
                          ),
                    _withdrawals.isEmpty
                        ? const Center(child: Text('No withdrawals found', style: TextStyle(color: AppConfig.textSecondary)))
                        : ListView.builder(
                            padding: const EdgeInsets.all(14),
                            itemCount: _withdrawals.length,
                            itemBuilder: (_, i) {
                              final w = _withdrawals[i];
                              final st = (w['status'] ?? 'pending').toString();
                              final paid = st == 'paid';
                              final rej = st == 'rejected';
                              final col = paid ? AppConfig.emeraldMint : (rej ? AppConfig.coralRed : AppConfig.royalGold);
                              return Card(
                                color: AppConfig.bgNavy,
                                child: ListTile(
                                  leading: Icon(paid ? Icons.check_circle : (rej ? Icons.cancel : Icons.hourglass_bottom), color: col),
                                  title: Text('${w['network']} • \$${w['net_amount'] ?? w['gross_amount']} USDT',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  subtitle: Text(_formatDateTime(w['created_at']), style: const TextStyle(fontSize: 11)),
                                  trailing: Text(st.toUpperCase(), style: TextStyle(color: col, fontWeight: FontWeight.bold, fontSize: 11)),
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
      ),
    );
  }
  void _openClaimSheet() {
    if (!_requireAuth()) return;
    final amtCtrl = TextEditingController();
    final picker = ImagePicker();
    String net = 'TRC20';
    XFile? proofImg;
    bool sending = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppConfig.cardDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Manual Deposit Claim Desk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: () => _openClaimHistoryDialog(),
                          icon: const Icon(Icons.history, size: 16, color: AppConfig.royalGold),
                          label: const Text('History', style: TextStyle(color: AppConfig.royalGold, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                        IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                      ],
                    ),
                  ],
                ),
                const Text('Submit uncredited transfer proof within 24 hours.',
                    style: TextStyle(color: AppConfig.textSecondary, fontSize: 11)),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: net,
                  dropdownColor: AppConfig.bgNavy,
                  decoration: const InputDecoration(labelText: 'Transfer Network', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'TRC20', child: Text('USDT (TRC20)')),
                    DropdownMenuItem(value: 'BEP20', child: Text('USDT (BEP20)')),
                  ],
                  onChanged: (v) => setSheet(() => net = v!),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amtCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Sent Amount (USDT)', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(color: proofImg != null ? AppConfig.emeraldMint : AppConfig.royalGold),
                  ),
                  onPressed: () async {
                    final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 50, maxWidth: 800);
                    if (img != null) setSheet(() => proofImg = img);
                  },
                  icon: Icon(proofImg != null ? Icons.check_circle : Icons.upload_file,
                      color: proofImg != null ? AppConfig.emeraldMint : AppConfig.royalGold),
                  label: Text(
                    proofImg != null ? 'Payment Screenshot Attached ✓' : 'Upload Payment Screenshot',
                    style: TextStyle(color: proofImg != null ? AppConfig.emeraldMint : Colors.white),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
                    onPressed: sending
                        ? null
                        : () async {
                            if (amtCtrl.text.trim().isEmpty || proofImg == null) return;
                            setSheet(() => sending = true);
                            try {
                              final bytes = await proofImg!.readAsBytes();
                              final b64 = base64Encode(bytes);
                              await ApiClient.postSigned('/deposit/claim', {
                                'network': net,
                                'amount': double.tryParse(amtCtrl.text.trim()) ?? 0,
                                'txid': 'CLAIM_${DateTime.now().millisecondsSinceEpoch}',
                                'proof_base64': b64,
                              });
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Deposit Claim Submitted!'), backgroundColor: AppConfig.emeraldMint),
                                );
                              }
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('$e'.replaceAll('Exception: ', '')), backgroundColor: AppConfig.coralRed),
                                );
                              }
                            } finally {
                              if (ctx.mounted) setSheet(() => sending = false);
                            }
                          },
                    child: Text(sending ? 'Submitting...' : 'Submit Deposit Claim', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openClaimHistoryDialog() async {
    final uid = Supabase.instance.client.auth.currentUser?.id;
    if (uid == null) return;
    final rows = await Supabase.instance.client
        .from('deposit_claims')
        .select()
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .limit(30);
    final claims = List<Map<String, dynamic>>.from(rows);
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppConfig.cardDark,
        title: const Text('Submitted Claim History', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          height: 320,
          child: claims.isEmpty
              ? const Center(child: Text('No claims submitted yet.', style: TextStyle(color: AppConfig.textSecondary)))
              : ListView.builder(
                  itemCount: claims.length,
                  itemBuilder: (_, i) {
                    final c = claims[i];
                    final st = (c['status'] ?? 'pending').toString();
                    final col = st == 'approved' ? AppConfig.emeraldMint : (st == 'rejected' ? AppConfig.coralRed : AppConfig.royalGold);
                    return Card(
                      color: AppConfig.bgNavy,
                      child: ListTile(
                        dense: true,
                        title: Text('${c['network']} • \$${c['amount']} USDT', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(_formatDateTime(c['created_at']), style: const TextStyle(fontSize: 11)),
                        trailing: Text(st.toUpperCase(), style: TextStyle(color: col, fontWeight: FontWeight.bold, fontSize: 11)),
                      ),
                    );
                  },
                ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
      ),
    );
  }
  void _openWithdrawDialog(double availableBal) {
    if (!_requireAuth()) return;
    final freezeMsg = SecurityService.checkFreezeError(_profile);
    if (freezeMsg != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(freezeMsg), backgroundColor: AppConfig.coralRed),
      );
      return;
    }

    final addrCtrl = TextEditingController(text: (_profile?['usdt_address'] ?? '').toString());
    final amtCtrl = TextEditingController();
    String net = 'TRC20';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          backgroundColor: AppConfig.cardDark,
          title: const Text('Withdraw Available Balance'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppConfig.emeraldMint.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Available Wallet Balance: \$${availableBal.toStringAsFixed(2)} USDT',
                    style: const TextStyle(color: AppConfig.emeraldMint, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: net,
                  dropdownColor: AppConfig.bgNavy,
                  decoration: const InputDecoration(labelText: 'Network'),
                  items: const [
                    DropdownMenuItem(value: 'TRC20', child: Text('USDT (TRC20 • \$1 Fee)')),
                    DropdownMenuItem(value: 'BEP20', child: Text('USDT (BEP20 • \$0 Fee)')),
                  ],
                  onChanged: (v) => setDlg(() => net = v!),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: addrCtrl,
                  decoration: InputDecoration(
                    labelText: 'Receiving USDT Address',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.qr_code_scanner, color: AppConfig.emeraldMint),
                      onPressed: () async {
                        final scanned = await Navigator.push<Map<String, String>>(
                          context,
                          MaterialPageRoute(builder: (_) => const QrWalletScannerScreen()),
                        );
                        if (scanned != null) {
                          setDlg(() {
                            addrCtrl.text = scanned['address'] ?? '';
                            if (scanned['network'] == 'TRC20' || scanned['network'] == 'BEP20') {
                              net = scanned['network']!;
                            }
                          });
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amtCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Enter Amount to Withdraw (USDT)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppConfig.royalGold, foregroundColor: AppConfig.bgNavy),
              onPressed: () async {
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (amt <= 0 || amt > availableBal || addrCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter a valid amount within Available Balance.'), backgroundColor: AppConfig.coralRed),
                  );
                  return;
                }
                final okBio = await SecurityService.authenticateBiometrics();
                if (!okBio) return;
                if (ctx.mounted) Navigator.pop(ctx);
                try {
                  await ApiClient.postSigned('/withdrawal/request', {
                    'network': net,
                    'wallet_address': addrCtrl.text.trim(),
                    'gross_amount': amt,
                    'source': 'deposit',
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
                      SnackBar(content: Text('$e'.replaceAll('Exception: ', '')), backgroundColor: AppConfig.coralRed),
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

  void _openProfitToWalletDialog(double profitBal) {
    if (!_requireAuth()) return;
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppConfig.cardDark,
        title: const Text('Transfer Profit to Wallet'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Available Profit: \$${profitBal.toStringAsFixed(2)} USDT',
                style: const TextStyle(color: AppConfig.emeraldMint, fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: ctrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Enter Profit Amount (USDT)', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
            onPressed: () async {
              final amt = double.tryParse(ctrl.text.trim()) ?? 0;
              if (amt <= 0 || amt > profitBal) return;
              Navigator.pop(ctx);
              try {
                await ApiClient.postSigned('/plan/claim', {'amount': amt});
                _loadData();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('\$${amt.toStringAsFixed(2)} added to Available Wallet!'), backgroundColor: AppConfig.emeraldMint),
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
            child: const Text('Withdraw to Wallet', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

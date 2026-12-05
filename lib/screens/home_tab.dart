import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/app_config.dart';
import '../services/api_client.dart';
import 'auth_screen.dart';
import 'widgets/community_feed_widgets.dart';
import 'widgets/deposit_dialog.dart';
import 'widgets/plan_card_widget.dart';
import 'widgets/qr_wallet_scanner.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  Map<String, dynamic>? _profile;
  List<Map<String, dynamic>> _plans = [];
  List<Map<String, dynamic>> _deposits = [];
  List<Map<String, dynamic>> _withdrawals = [];
  bool _loading = true;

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
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ApiClient.fetchUserProfile(),
        ApiClient.fetchActivePlans(),
        ApiClient.fetchDeposits(),
        ApiClient.fetchWithdrawals(),
      ]);
      if (mounted) {
        setState(() {
          _profile = results[0] as Map<String, dynamic>?;
          _plans = results[1] as List<Map<String, dynamic>>;
          _deposits = results[2] as List<Map<String, dynamic>>;
          _withdrawals = results[3] as List<Map<String, dynamic>>;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool _requireAuth() {
    if (ApiClient.isLoggedIn) return true;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppConfig.cardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Member Sign In Required'),
        content: const Text(
          'Please sign in or create your Aurex Institutional account to access deposits, vaults, and payouts.',
          style: TextStyle(color: AppConfig.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Later')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppConfig.emeraldMint, foregroundColor: AppConfig.bgNavy),
            onPressed: () async {
              Navigator.pop(ctx);
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
              _loadData();
            },
            child: const Text('Sign In / Register', style: TextStyle(fontWeight: FontWeight.bold)),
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
        length: 2,
        child: SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.72,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 10, 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Institutional Transaction Ledger', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
              ),
              const TabBar(
                indicatorColor: AppConfig.emeraldMint,
                labelColor: AppConfig.emeraldMint,
                unselectedLabelColor: AppConfig.textSecondary,
                tabs: [
                  Tab(text: 'Deposit Ledger'),
                  Tab(text: 'Payout Ledger'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _deposits.isEmpty
                        ? const Center(child: Text('No deposit transactions recorded', style: TextStyle(color: AppConfig.textSecondary)))
                        : ListView.builder(
                            padding: const EdgeInsets.all(14),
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
                                  subtitle: Text('Exact Tag: \$${d['expected_amount']} • ${ok ? 'Settled' : 'Verifying on-chain'}', style: const TextStyle(fontSize: 11)),
                                  trailing: Text(st.toUpperCase(), style: TextStyle(color: ok ? AppConfig.emeraldMint : AppConfig.royalGold, fontWeight: FontWeight.bold, fontSize: 11)),
                                ),
                              );
                            },
                          ),
                    _withdrawals.isEmpty
                        ? const Center(child: Text('No payout requests recorded', style: TextStyle(color: AppConfig.textSecondary)))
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
                                  title: Text('${w['network']} • \$${w['net_amount']} USDT', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  subtitle: Text('Gross: \$${w['gross_amount']} • ${w['wallet_address']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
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
    final txCtrl = TextEditingController();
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
                    const Text('Manual Deposit Claim Desk', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
                const Text(
                  'Submit uncredited transfer proof within 24 hours. Screenshots auto-purge upon desk settlement.',
                  style: TextStyle(color: AppConfig.textSecondary, fontSize: 11),
                ),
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
                const SizedBox(height: 10),
                TextField(
                  controller: amtCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Sent Amount (USDT)', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: txCtrl,
                  decoration: const InputDecoration(labelText: 'Blockchain TXID Hash', border: OutlineInputBorder()),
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
                            if (amtCtrl.text.trim().isEmpty || txCtrl.text.trim().isEmpty) return;
                            setSheet(() => sending = true);
                            try {
                              String? b64;
                              if (proofImg != null) {
                                final bytes = await proofImg!.readAsBytes();
                                b64 = base64Encode(bytes);
                              }
                              await ApiClient.postSigned('/deposit/claim', {
                                'network': net,
                                'amount': double.tryParse(amtCtrl.text.trim()) ?? 0,
                                'txid': txCtrl.text.trim(),
                                if (b64 != null) 'proof_base64': b64,
                              });
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Deposit Claim & Proof Submitted!'), backgroundColor: AppConfig.emeraldMint),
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
  void _openWithdrawDialog(double withdrawableBal, double depositBal) {
    if (!_requireAuth()) return;
    final addrCtrl = TextEditingController(text: (_profile?['usdt_address'] ?? '').toString());
    final amtCtrl = TextEditingController();
    String net = 'TRC20';
    String source = 'profit';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          backgroundColor: AppConfig.cardDark,
          title: const Text('Withdraw Funds (USDT)'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  value: source,
                  dropdownColor: AppConfig.bgNavy,
                  decoration: const InputDecoration(labelText: 'Select Wallet Source'),
                  items: [
                    DropdownMenuItem(
                      value: 'profit',
                      child: Text('Withdrawable Profit (\$${withdrawableBal.toStringAsFixed(2)})'),
                    ),
                    DropdownMenuItem(
                      value: 'deposit',
                      child: Text('Deposit Wallet (\$${depositBal.toStringAsFixed(2)})'),
                    ),
                  ],
                  onChanged: (v) => setDlg(() => source = v!),
                ),
                const SizedBox(height: 10),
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
                TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount (Min \$50)')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppConfig.royalGold, foregroundColor: AppConfig.bgNavy),
              onPressed: () async {
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (amt <= 0 || addrCtrl.text.trim().isEmpty) return;
                Navigator.pop(ctx);
                try {
                  await ApiClient.postSigned('/withdrawal/request', {
                    'network': net,
                    'wallet_address': addrCtrl.text.trim(),
                    'gross_amount': amt,
                    'source': source,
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
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppConfig.emeraldMint));
    }

    final loggedIn = ApiClient.isLoggedIn;
    final depBal = double.tryParse('${_profile?['deposit_balance'] ?? 0}') ?? 0.0;
    final profitBal = double.tryParse('${_profile?['withdrawable_balance'] ?? 0}') ?? 0.0;
    final refBal = double.tryParse('${_profile?['referral_balance'] ?? 0}') ?? 0.0;
    final customId = loggedIn ? (_profile?['custom_user_id'] ?? 'AX-VERIFIED') : 'GUEST PREVIEW';
    final memberRank = (_profile?['member_rank'] ?? 'Silver').toString();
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
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Text('ID: $customId', style: const TextStyle(color: AppConfig.textSecondary, fontSize: 12)),
                      if (loggedIn) ...[
                        const SizedBox(width: 8),
                        MemberRankBadge(rank: memberRank),
                      ],
                    ],
                  ),
                ],
              ),
              if (!loggedIn)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConfig.emeraldMint,
                    foregroundColor: AppConfig.bgNavy,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                  onPressed: () async {
                    await Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
                    _loadData();
                  },
                  child: const Text('Sign In', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                )
              else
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
                    const Text('Deposit Wallet Balance', style: TextStyle(color: AppConfig.textSecondary, fontSize: 12)),
                    Row(
                      children: [
                        InkWell(
                          onTap: _openHistorySheet,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppConfig.emeraldMint.withOpacity(0.14),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppConfig.emeraldMint.withOpacity(0.45)),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.receipt_long, size: 13, color: AppConfig.emeraldMint),
                                SizedBox(width: 4),
                                Text('History', style: TextStyle(color: AppConfig.emeraldMint, fontSize: 11, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: _openClaimSheet,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppConfig.royalGold.withOpacity(0.14),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppConfig.royalGold.withOpacity(0.45)),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.upload_file, size: 13, color: AppConfig.royalGold),
                                SizedBox(width: 4),
                                Text('Claim', style: TextStyle(color: AppConfig.royalGold, fontSize: 11, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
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
                        onPressed: () {
                          if (!_requireAuth()) return;
                          showDialog(
                            context: context,
                            builder: (_) => DepositDialog(onSuccess: _loadData),
                          );
                        },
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
                        onPressed: () => _openWithdrawDialog(profitBal, depBal),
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
          const SizedBox(height: 18),
          const LivePayoutTickerCard(),
          const SizedBox(height: 14),
          const TopRankMembersCard(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

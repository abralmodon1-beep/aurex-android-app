import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/deposit_qr_dialog.dart';
import '../../widgets/live_payout_ticker.dart';
import '../../widgets/vault_bg_canvas.dart';
import '../auth/auth_screen.dart';
import 'claim_upload_sheet.dart';
import 'home_alert_banner.dart';
import 'home_balance_box.dart';
import 'home_capital_card.dart';
import 'home_history_sheet.dart';
import 'home_plan_dialogs.dart';
import 'home_profit_card.dart';
import 'home_top_bar.dart';
import 'usdt_withdraw_dialog.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  Map<String, dynamic>? _profile;
  List<Map<String, dynamic>> _activePlans = [];
  List<Map<String, dynamic>> _deposits = [];
  List<Map<String, dynamic>> _withdrawals = [];
  double _liveProfit = 0.0;
  Timer? _ticker;
  StreamSubscription<AuthState>? _authSub;

  @override
  void initState() {
    super.initState();
    _loadAll();
    Future.delayed(const Duration(milliseconds: 900), _loadAll);
    _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((_) => _loadAll());
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _liveProfit = _calcLiveProfit());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _authSub?.cancel();
    super.dispose();
  }

  double _resolveRate(Map<String, dynamic> p) {
    final raw = double.tryParse('${p['daily_rate'] ?? 0}') ?? 0.0;
    if (raw > 0) return raw;
    final tier = '${p['plan_tier'] ?? p['tier'] ?? ''}'.toLowerCase();
    if (tier.contains('diamond')) return 0.06;
    if (tier.contains('gold')) return 0.05;
    if (tier.contains('silver')) return 0.04;
    return 0.03;
  }

  double _calcLiveProfit() {
    double sum = 0.0;
    final now = DateTime.now().toUtc();
    for (final p in _activePlans) {
      final amt = double.tryParse('${p['amount'] ?? p['principal'] ?? 0}') ?? 0.0;
      final rate = _resolveRate(p);
      final start = DateTime.tryParse('${p['last_claim_at'] ?? p['activated_at'] ?? p['created_at'] ?? ''}')?.toUtc();
      if (start == null || amt <= 0) continue;
      final elapsedSec = now.difference(start).inSeconds.clamp(0, 30 * 86400);
      final exactDays = elapsedSec / 86400.0;
      final streakBonus = exactDays >= 15 ? 0.02 : (exactDays >= 7 ? 0.01 : 0.0);
      sum += amt * (rate + streakBonus) * exactDays;
    }
    return sum;
  }

  Future<void> _loadAll() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser ?? AuthService.currentUser;
    if (user == null) {
      if (mounted) {
        setState(() {
          _profile = null;
          _activePlans = [];
          _deposits = [];
          _withdrawals = [];
          _liveProfit = 0.0;
        });
      }
      return;
    }
    try {
      Map<String, dynamic>? prof = await ApiService.fetchUserProfile();
      if (prof == null && user.email != null) {
        final byEmail = await client.from('users').select().eq('email', user.email!).maybeSingle();
        if (byEmail != null) prof = Map<String, dynamic>.from(byEmail);
      }
      final uid = '${prof?['id'] ?? user.id}';
      final plansRes = await client
          .from('user_plans')
          .select()
          .or('user_id.eq.${user.id},user_id.eq.$uid')
          .eq('status', 'active')
          .order('created_at', ascending: false);
      final depsRes = await client
          .from('deposits')
          .select()
          .or('user_id.eq.${user.id},user_id.eq.$uid')
          .order('created_at', ascending: false)
          .limit(50);
      final wdsRes = await client
          .from('withdrawals')
          .select()
          .or('user_id.eq.${user.id},user_id.eq.$uid')
          .order('created_at', ascending: false)
          .limit(50);

      if (mounted) {
        setState(() {
          _profile = prof;
          _activePlans = List<Map<String, dynamic>>.from(plansRes);
          _deposits = List<Map<String, dynamic>>.from(depsRes);
          _withdrawals = List<Map<String, dynamic>>.from(wdsRes);
          _liveProfit = _calcLiveProfit();
        });
      }
    } catch (_) {}
  }

  Future<bool> _ensureAuth() async {
    if (AuthService.isLoggedIn) return true;
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
    await _loadAll();
    return AuthService.isLoggedIn;
  }

  @override
  Widget build(BuildContext context) {
    final bal = double.tryParse('${_profile?['deposit_balance'] ?? 0}') ?? 0.0;
    final cap = _activePlans.fold<double>(0.0, (s, p) => s + (double.tryParse('${p['amount'] ?? p['principal'] ?? 0}') ?? 0.0));

    return VaultBgCanvas(
      child: RefreshIndicator(
        color: AppColors.emeraldMint,
        onRefresh: _loadAll,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            HomeTopBar(profile: _profile, onSignedIn: _loadAll),
            const SizedBox(height: 10),
            HomeAlertBanner(deposits: _deposits),
            const SizedBox(height: 12),
            HomeBalanceBox(
              totalBalance: bal + cap + _liveProfit,
              availableBalance: bal,
              onDeposit: () async {
                if (!await _ensureAuth() || !mounted) return;
                showDialog(context: context, builder: (_) => DepositQrDialog(onSuccess: _loadAll));
              },
              onHistory: () async {
                if (!await _ensureAuth() || !mounted) return;
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: AppColors.cardDark,
                  builder: (_) => HomeHistorySheet(deposits: _deposits, plans: _activePlans, withdrawals: _withdrawals),
                );
              },
              onClaim: () async {
                if (!await _ensureAuth() || !mounted) return;
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: AppColors.cardDark,
                  builder: (_) => const ClaimUploadSheet(),
                );
              },
              onWithdraw: () async {
                if (!await _ensureAuth() || !mounted) return;
                showDialog(
                  context: context,
                  builder: (_) => UsdtWithdrawDialog(profile: _profile, availableBalance: bal, onSubmitted: _loadAll),
                );
              },
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: HomeCapitalCard(
                    capital: cap,
                    count: _activePlans.length,
                    onCancel: () async {
                      if (!await _ensureAuth() || _activePlans.isEmpty || !mounted) return;
                      HomePlanDialogs.showCancelDialog(context, plan: _activePlans.first, onDone: _loadAll);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: HomeProfitCard(
                    profit: _liveProfit,
                    onWithdrawProfit: () async {
                      if (!await _ensureAuth() || _activePlans.isEmpty || !mounted) return;
                      HomePlanDialogs.showTransferProfitDialog(context, plan: _activePlans.first, profit: _liveProfit, onDone: _loadAll);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const LivePayoutTickerCard(),
          ],
        ),
      ),
    );
  }
}


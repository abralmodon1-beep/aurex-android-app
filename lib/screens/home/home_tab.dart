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
  List<Map<String, dynamic>> _allPlans = [];
  List<Map<String, dynamic>> _profitClaims = [];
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
    if (raw >= 1.0) return raw / 100.0;
    if (raw > 0) return raw;
    final tier = '${p['plan_tier'] ?? p['tier'] ?? ''}'.toLowerCase();
    if (tier.contains('diamond')) return 0.06;
    if (tier.contains('gold')) return 0.05;
    if (tier.contains('silver')) return 0.04;
    return 0.03;
  }

  double _calcLiveProfit() {
    double sum = double.tryParse('${_profile?['withdrawable_balance'] ?? 0}') ?? 0.0;
    final now = DateTime.now().toUtc();
    for (final p in _activePlans) {
      final amt = double.tryParse('${p['principal'] ?? p['amount'] ?? 0}') ?? 0.0;
      final rate = _resolveRate(p);
      final start = DateTime.tryParse('${p['last_payout_at'] ?? p['last_claim_at'] ?? p['created_at'] ?? ''}')?.toUtc();
      if (start == null || amt <= 0) continue;
      final elapsedSec = now.difference(start).inSeconds.clamp(0, 30 * 86400);
      final exactDays = elapsedSec / 86400.0;
      final streakBonus = exactDays >= 15 ? 0.02 : (exactDays >= 7 ? 0.01 : 0.0);
      sum += amt * (rate + streakBonus) * exactDays;
    }
    return sum;
  }

  Future<void> _loadAll() async {
    final user = Supabase.instance.client.auth.currentUser ?? AuthService.currentUser;
    if (user == null) {
      if (mounted) {
        setState(() {
          _profile = null;
          _activePlans = [];
          _allPlans = [];
          _profitClaims = [];
          _deposits = [];
          _withdrawals = [];
          _liveProfit = 0.0;
        });
      }
      return;
    }

    try {
      final res = await ApiService.postSigned('/user/profile', {});
      final prof = res['profile'] is Map ? Map<String, dynamic>.from(res['profile']) : await ApiService.fetchUserProfile();
      final active = res['plans'] is List
          ? List<Map<String, dynamic>>.from(res['plans'])
          : await ApiService.fetchTable('user_plans', status: 'active');
      final allP = await ApiService.fetchTable('user_plans');
      final claims = await ApiService.fetchTable('plan_claims');
      final deps = res['deposits'] is List
          ? List<Map<String, dynamic>>.from(res['deposits'])
          : await ApiService.fetchTable('deposits');
      final wds = res['withdrawals'] is List
          ? List<Map<String, dynamic>>.from(res['withdrawals'])
          : await ApiService.fetchTable('withdrawals');

      if (mounted) {
        setState(() {
          _profile = prof;
          _activePlans = active;
          _allPlans = allP.isNotEmpty ? allP : active;
          _profitClaims = claims;
          _deposits = deps;
          _withdrawals = wds;
          _liveProfit = _calcLiveProfit();
        });
      }
    } catch (_) {
      final prof = await ApiService.fetchUserProfile();
      if (prof != null && mounted) {
        setState(() {
          _profile = prof;
          _liveProfit = _calcLiveProfit();
        });
      }
    }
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
    final cap = _activePlans.fold<double>(
      0.0,
      (s, p) => s + (double.tryParse('${p['principal'] ?? p['amount'] ?? 0}') ?? 0.0),
    );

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
                  builder: (_) => HomeHistorySheet(deposits: _deposits, withdrawals: _withdrawals),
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
                    onTapPlans: () async {
                      if (!await _ensureAuth() || !mounted) return;
                      HomePlanDialogs.showActivePlansSheet(
                        context,
                        activePlans: _activePlans,
                        allPlans: _allPlans,
                        onDone: _loadAll,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: HomeProfitCard(
                    profit: _liveProfit,
                    onTapYield: () async {
                      if (!await _ensureAuth() || !mounted) return;
                      HomePlanDialogs.showYieldPlansSheet(
                        context,
                        activePlans: _activePlans,
                        profitClaims: _profitClaims,
                        totalProfit: _liveProfit,
                        onDone: _loadAll,
                      );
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

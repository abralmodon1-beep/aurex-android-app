import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/deposit_qr_dialog.dart';
import '../../widgets/live_payout_ticker.dart';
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
  bool _loading = true;
  double _liveProfit = 0.0;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _loadAll();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _liveProfit = _calcLiveProfit());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  double _calcLiveProfit() {
    double sum = 0.0;
    final now = DateTime.now().toUtc();
    for (final p in _activePlans) {
      final amt = double.tryParse('${p['amount'] ?? p['principal'] ?? 0}') ?? 0.0;
      final rate = double.tryParse('${p['daily_rate'] ?? 0.03}') ?? 0.03;
      final start = DateTime.tryParse('${p['last_claim_at'] ?? p['created_at'] ?? ''}')?.toUtc();
      if (start == null) continue;
      final sec = now.difference(start).inSeconds.clamp(0, 30 * 86400);
      final days = sec / 86400.0;
      final bonus = days >= 15 ? 0.02 : (days >= 7 ? 0.01 : 0.0);
      sum += amt * (rate + bonus) * days;
    }
    return sum;
  }

  Future<void> _loadAll() async {
    if (!AuthService.isLoggedIn) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final prof = await ApiService.fetchUserProfile();
      final plans = await ApiService.fetchTable('user_plans', status: 'active');
      final deps = await ApiService.fetchTable('deposits');
      if (mounted) {
        setState(() {
          _profile = prof;
          _activePlans = plans;
          _deposits = deps;
          _liveProfit = _calcLiveProfit();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<bool> _ensureAuth() async {
    if (AuthService.isLoggedIn) return true;
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
    _loadAll();
    return AuthService.isLoggedIn;
  }

  @override
  Widget build(BuildContext context) {
    final bal = double.tryParse('${_profile?['deposit_balance'] ?? 0}') ?? 0.0;
    final cap = _activePlans.fold<double>(0.0, (s, p) => s + (double.tryParse('${p['amount'] ?? p['principal'] ?? 0}') ?? 0.0));
    final latestDep = _deposits.isNotEmpty ? _deposits.first : null;

    return RefreshIndicator(
      color: AppColors.emeraldMint,
      onRefresh: _loadAll,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          HomeTopBar(profile: _profile, isLoggedIn: AuthService.isLoggedIn),
          if (latestDep != null) ...[
            const SizedBox(height: 10),
            HomeAlertBanner(latestDeposit: latestDep),
          ],
          const SizedBox(height: 12),
          HomeBalanceBox(
            totalBalance: bal + cap + _liveProfit,
            walletBalance: bal,
            loading: _loading,
            onDeposit: () async {
              if (!await _ensureAuth()) return;
              if (!mounted) return;
              showDialog(context: context, builder: (_) => DepositQrDialog(profile: _profile, onSubmitted: _loadAll));
            },
            onHistory: () async {
              if (!await _ensureAuth()) return;
              if (!mounted) return;
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: AppColors.cardDark,
                builder: (_) => const HomeHistorySheet(),
              );
            },
            onClaim: () async {
              if (!await _ensureAuth()) return;
              if (!mounted) return;
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: AppColors.cardDark,
                builder: (_) => ClaimUploadSheet(onSubmitted: _loadAll),
              );
            },
            onWithdraw: () async {
              if (!await _ensureAuth()) return;
              if (!mounted) return;
              showDialog(
                context: context,
                builder: (_) => UsdtWithdrawDialog(profile: _profile, availableBalance: bal, onSubmitted: _loadAll),
              );
            },
          ),
          const SizedBox(height: 12),
          HomeCapitalCard(
            activeCapital: cap,
            activePlansCount: _activePlans.length,
            onCancelTap: () async {
              if (!await _ensureAuth() || _activePlans.isEmpty || !mounted) return;
              showDialog(
                context: context,
                builder: (_) => HomePlanDialogs.buildCancelDialog(context, plan: _activePlans.first, onDone: _loadAll),
              );
            },
          ),
          const SizedBox(height: 12),
          HomeProfitCard(
            liveProfit: _liveProfit,
            onWithdrawProfit: () async {
              if (!await _ensureAuth() || _activePlans.isEmpty || !mounted) return;
              showDialog(
                context: context,
                builder: (_) => HomePlanDialogs.buildClaimProfitDialog(context, plan: _activePlans.first, liveProfit: _liveProfit, onDone: _loadAll),
              );
            },
          ),
          const SizedBox(height: 16),
          const LivePayoutTickerCard(),
        ],
      ),
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/deposit_qr_dialog.dart';
import '../../widgets/live_payout_ticker.dart';
import '../auth/auth_screen.dart';
import 'home_alert_banner.dart';
import 'home_balance_box.dart';
import 'home_capital_card.dart';
import 'home_history_sheet.dart';
import 'home_plan_dialogs.dart';
import 'home_profit_card.dart';
import 'home_top_bar.dart';
import 'claim_upload_sheet.dart';
import 'usdt_withdraw_dialog.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  Map<String, dynamic>? _profile;
  List<Map<String, dynamic>> _plans = [];
  List<Map<String, dynamic>> _allPlans = [];
  List<Map<String, dynamic>> _deposits = [];
  List<Map<String, dynamic>> _withdrawals = [];
  bool _loading = true;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  double _tierRate(String tier) {
    final t = tier.toLowerCase();
    if (t.contains('vip') || t.contains('diamond')) return 6.0;
    if (t.contains('gold')) return 5.0;
    if (t.contains('silver')) return 4.0;
    return 3.0;
  }

  double _liveProfit() {
    double total = 0.0;
    final now = DateTime.now();
    for (final p in _plans) {
      final cap = double.tryParse('${p['principal'] ?? p['amount'] ?? 0}') ?? 0.0;
      final streak = int.tryParse('${p['streak_days'] ?? 1}') ?? 1;
      final bonus = streak >= 15 ? 2.0 : (streak >= 7 ? 1.0 : 0.0);
      final raw = double.tryParse('${p['daily_rate'] ?? 0}') ?? 0.0;
      final rate = raw > 0 ? raw : _tierRate('${p['plan_tier'] ?? p['tier'] ?? 'Start'}');
      final last = DateTime.tryParse('${p['last_payout_at'] ?? p['created_at'] ?? ''}') ?? now;
      final sec = now.difference(last).inSeconds.clamp(1, 86400);
      total += (cap * ((rate + bonus) / 100.0)) * (sec / 86400.0);
    }
    return total;
  }

  Future<void> _loadData() async {
    if (!AuthService.isLoggedIn) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() => _loading = true);
    try {
      final res = await Future.wait([
        ApiService.fetchUserProfile(),
        ApiService.fetchTable('user_plans'),
        ApiService.fetchTable('deposits'),
        ApiService.fetchTable('withdrawals'),
      ]);
      final allP = res[1] as List<Map<String, dynamic>>;
      if (mounted) {
        setState(() {
          _profile = res[0] as Map<String, dynamic>?;
          _allPlans = allP;
          _plans = allP.where((p) => '${p['status']}'.toLowerCase() == 'active').toList();
          _deposits = res[2] as List<Map<String, dynamic>>;
          _withdrawals = res[3] as List<Map<String, dynamic>>;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
        _ticker?.cancel();
        _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
          if (mounted && _plans.isNotEmpty) setState(() {});
        });
      }
    }
  }

  bool _requireAuth() {
    if (AuthService.isLoggedIn) return true;
    Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen())).then((_) => _loadData());
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator(color: AppColors.emeraldMint));
    final avail = double.tryParse('${_profile?['deposit_balance'] ?? 0}') ?? 0.0;
    final savedProf = double.tryParse('${_profile?['withdrawable_balance'] ?? 0}') ?? 0.0;
    final profit = savedProf + _liveProfit();
    final capital = _plans.fold<double>(0.0, (s, p) => s + (double.tryParse('${p['principal'] ?? p['amount'] ?? 0}') ?? 0.0));

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.emeraldMint,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          HomeTopBar(profile: _profile, onSignedIn: _loadData),
          const SizedBox(height: 16),
          HomeBalanceBox(
            totalBalance: avail + capital + profit,
            availableBalance: avail,
            onHistory: () => _requireAuth() ? HomeHistorySheet.show(context, _deposits, _allPlans, _withdrawals) : null,
            onClaim: () => _requireAuth() ? ClaimUploadSheet.show(context, _loadData) : null,
            onDeposit: () => _requireAuth() ? showDialog(context: context, builder: (_) => DepositQrDialog(onSuccess: _loadData)) : null,
            onWithdraw: () => _requireAuth() ? UsdtWithdrawDialog.show(context, avail, _profile, _loadData) : null,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: HomeCapitalCard(capital: capital, count: _plans.length, onCancel: () => _requireAuth() ? HomePlanDialogs.cancelPlan(context, _plans, _loadData) : null)),
              const SizedBox(width: 10),
              Expanded(child: HomeProfitCard(profit: profit, onWithdrawProfit: () => _requireAuth() ? HomePlanDialogs.transferProfit(context, savedProf, _loadData) : null)),
            ],
          ),
          HomeAlertBanner(deposits: _deposits),
          const SizedBox(height: 16),
          const LivePayoutTicker(),
        ],
      ),
    );
  }
}

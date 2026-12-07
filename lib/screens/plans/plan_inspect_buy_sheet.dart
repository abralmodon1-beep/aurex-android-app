import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';

class PlanInspectBuySheet extends StatefulWidget {
  final String tierName;
  final double amount;
  final double dailyRate;
  final double walletBalance;
  final VoidCallback onSuccess;

  const PlanInspectBuySheet({
    super.key,
    required this.tierName,
    required this.amount,
    required this.dailyRate,
    required this.walletBalance,
    required this.onSuccess,
  });

  @override
  State<PlanInspectBuySheet> createState() => _PlanInspectBuySheetState();
}

class _PlanInspectBuySheetState extends State<PlanInspectBuySheet> {
  bool _agreed = false;
  bool _autoRenew = false;
  bool _buying = false;
  double _liveBalance = 0.0;
  String? _bannerMsg;
  bool _bannerError = false;

  @override
  void initState() {
    super.initState();
    _liveBalance = widget.walletBalance;
    _refreshWallet();
  }

  Future<void> _refreshWallet() async {
    try {
      final prof = await ApiService.fetchUserProfile();
      if (prof != null && mounted) {
        setState(() => _liveBalance = double.tryParse('${prof['deposit_balance'] ?? _liveBalance}') ?? _liveBalance);
      }
    } catch (_) {}
  }

  Future<void> _confirmBuy() async {
    if (!_agreed) {
      setState(() {
        _bannerError = true;
        _bannerMsg = 'Please tick "I agree to the Institutional Yield Contract" first.';
      });
      return;
    }
    if (widget.amount < 50 || widget.amount > 5000) {
      setState(() {
        _bannerError = true;
        _bannerMsg = 'Plan allocation must be between \$50 and \$5,000 USDT max limit.';
      });
      return;
    }
    final client = Supabase.instance.client;
    final user = client.auth.currentUser ?? AuthService.currentUser;
    if (user == null) {
      setState(() {
        _bannerError = true;
        _bannerMsg = 'Please sign in first to activate a plan.';
      });
      return;
    }

    setState(() {
      _buying = true;
      _bannerMsg = null;
    });

    try {
      Map<String, dynamic>? prof = await ApiService.fetchUserProfile();
      if (prof == null && user.email != null) {
        final byEmail = await client.from('users').select().eq('email', user.email!).maybeSingle();
        if (byEmail != null) prof = Map<String, dynamic>.from(byEmail);
      }
      final currentBal = double.tryParse('${prof?['deposit_balance'] ?? _liveBalance}') ?? 0.0;
      if (currentBal < widget.amount) {
        setState(() {
          _buying = false;
          _bannerError = true;
          _bannerMsg = 'Insufficient wallet balance (\$${currentBal.toStringAsFixed(2)}). Please deposit first.';
        });
        return;
      }

      final nowIso = DateTime.now().toUtc().toIso8601String();
      final uid = '${prof?['id'] ?? user.id}';
      await client.from('users').update({'deposit_balance': currentBal - widget.amount}).eq('id', uid);
      await client.from('user_plans').insert({
        'user_id': uid,
        'plan_tier': widget.tierName,
        'amount': widget.amount,
        'daily_rate': widget.dailyRate,
        'auto_renew': _autoRenew,
        'status': 'active',
        'created_at': nowIso,
        'last_claim_at': nowIso,
      });

      if (!mounted) return;
      setState(() {
        _buying = false;
        _bannerError = false;
        _bannerMsg = '${widget.tierName} (\$${widget.amount.toStringAsFixed(0)}) Activated Successfully!';
      });
      widget.onSuccess();
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) Navigator.pop(context);
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _buying = false;
          _bannerError = true;
          _bannerMsg = 'Activation failed: ${'$e'.replaceAll('Exception: ', '')}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dailyProfit = widget.amount * widget.dailyRate;
    final total30d = dailyProfit * 30;
    return Padding(
      padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_bannerMsg != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: (_bannerError ? AppColors.coralRed : AppColors.emeraldMint).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _bannerError ? AppColors.coralRed : AppColors.emeraldMint),
                ),
                child: Text(
                  _bannerMsg!,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _bannerError ? AppColors.coralRed : AppColors.emeraldMint),
                ),
              ),
            ],
            Text('${widget.tierName} • Institutional Yield Contract', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.bgNavy, borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('Principal Allocation:', style: TextStyle(color: AppColors.textSecondary)),
                    Text('\$${widget.amount.toStringAsFixed(2)} USDT', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 6),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('Your Wallet Balance:', style: TextStyle(color: AppColors.textSecondary)),
                    Text('\$${_liveBalance.toStringAsFixed(2)} USDT', style: const TextStyle(color: AppColors.emeraldMint, fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 6),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('24h Daily ROI (${(widget.dailyRate * 100).toStringAsFixed(1)}%):', style: TextStyle(color: AppColors.textSecondary)),
                    Text('+\$${dailyProfit.toStringAsFixed(2)} / day', style: const TextStyle(color: AppColors.royalGold, fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 6),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('30-Day Total Return:', style: TextStyle(color: AppColors.textSecondary)),
                    Text('+\$${total30d.toStringAsFixed(2)} USDT', style: const TextStyle(color: AppColors.emeraldMint, fontWeight: FontWeight.bold)),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.emeraldMint,
              title: const Text('Auto-Renew Vault After 30 Days', style: TextStyle(fontSize: 13)),
              value: _autoRenew,
              onChanged: (v) => setState(() => _autoRenew = v),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AppColors.emeraldMint,
              checkColor: AppColors.bgNavy,
              title: const Text(
                'I agree to the Institutional Yield Contract, 30-day term & 5% early exit fee policy.',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              value: _agreed,
              onChanged: (v) => setState(() => _agreed = v ?? false),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _agreed ? AppColors.emeraldMint : Colors.white24,
                  foregroundColor: AppColors.bgNavy,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _buying ? null : _confirmBuy,
                child: Text(_buying ? 'Activating Vault...' : 'Confirm & Activate Vault', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';

class HomePlanDialogs {
  static double _rateFor(Map<String, dynamic> p) {
    final raw = double.tryParse('${p['daily_rate'] ?? 0}') ?? 0.0;
    if (raw >= 1.0) return raw / 100.0;
    if (raw > 0) return raw;
    final t = '${p['plan_tier'] ?? p['tier'] ?? ''}'.toLowerCase();
    if (t.contains('diamond')) return 0.06;
    if (t.contains('gold')) return 0.05;
    if (t.contains('silver')) return 0.04;
    return 0.03;
  }

  static String _cleanTier(dynamic raw) {
    return '${raw ?? 'Standard Plan'}'.replaceAll('Vault', 'Plan').trim();
  }

  static String _fmtDt(dynamic raw) {
    final dt = DateTime.tryParse('${raw ?? ''}')?.toLocal();
    return dt == null ? 'Recorded' : DateFormat('dd MMM yyyy • hh:mm a').format(dt);
  }

  static void showActivePlansSheet(
    BuildContext context, {
    required List<Map<String, dynamic>> activePlans,
    required List<Map<String, dynamic>> allPlans,
    required VoidCallback onDone,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(child: Text('Active Plans', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                  TextButton.icon(
                    onPressed: () => _showPlanHistoryModal(context, allPlans),
                    icon: const Icon(Icons.history, color: AppColors.royalGold, size: 18),
                    label: const Text('History', style: TextStyle(color: AppColors.royalGold, fontWeight: FontWeight.bold)),
                  ),
                  IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                ],
              ),
              const SizedBox(height: 8),
              if (activePlans.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Center(child: Text('No active plans found.', style: TextStyle(color: AppColors.textSecondary))),
                )
              else
                ...activePlans.map((p) {
                  final amt = double.tryParse('${p['principal'] ?? p['amount'] ?? 0}') ?? 0.0;
                  final rate = _rateFor(p);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.bgNavy,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.royalGold.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${_cleanTier(p['plan_tier'] ?? p['tier'])} • \$${amt.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                              const SizedBox(height: 3),
                              Text('Daily: ${(rate * 100).toStringAsFixed(1)}% • ${_fmtDt(p['created_at'])}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.coralRed),
                            foregroundColor: AppColors.coralRed,
                          ),
                          onPressed: () {
                            Navigator.pop(ctx);
                            showNormalCancelSheet(context, plan: p, onDone: onDone);
                          },
                          child: const Text('Cancel Plan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }

  static void _showPlanHistoryModal(BuildContext context, List<Map<String, dynamic>> allPlans) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (_) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Plan Buy & Cancel History', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          if (allPlans.isEmpty)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No plan history recorded yet.')))
          else
            ...allPlans.map((p) {
              final amt = double.tryParse('${p['principal'] ?? p['amount'] ?? 0}') ?? 0.0;
              final st = '${p['status'] ?? 'active'}'.toUpperCase();
              final isCancelled = st.contains('CANCEL');
              return Card(
                color: AppColors.bgNavy,
                child: ListTile(
                  title: Text('${_cleanTier(p['plan_tier'] ?? p['tier'])} • \$${amt.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Started: ${_fmtDt(p['created_at'])}${p['cancelled_at'] != null ? '\nCancelled: ${_fmtDt(p['cancelled_at'])}' : ''}', style: const TextStyle(fontSize: 11)),
                  isThreeLine: p['cancelled_at'] != null,
                  trailing: Text(
                    isCancelled ? 'CANCELLED' : 'BOUGHT ($st)',
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: isCancelled ? AppColors.coralRed : AppColors.emeraldMint),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
  static void showNormalCancelSheet(
    BuildContext context, {
    required Map<String, dynamic> plan,
    required VoidCallback onDone,
  }) {
    bool agreed = false;
    bool busy = false;
    String? errMsg;
    final amt = double.tryParse('${plan['principal'] ?? plan['amount'] ?? 0}') ?? 0.0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (errMsg != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: AppColors.coralRed.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.coralRed),
                  ),
                  child: Text(errMsg!, style: const TextStyle(color: AppColors.coralRed, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              Text('Cancel ${_cleanTier(plan['plan_tier'] ?? plan['tier'])}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                'Your full principal of \$${amt.toStringAsFixed(2)} USDT will be returned directly to your Available Wallet.',
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 10),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.coralRed,
                title: const Text('I agree to cancel this active plan immediately.', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                value: agreed,
                onChanged: (v) => setSheet(() => agreed = v ?? false),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Keep Plan'))),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: agreed ? AppColors.coralRed : Colors.white24,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                      onPressed: busy
                          ? null
                          : () async {
                              if (!agreed) {
                                setSheet(() => errMsg = 'Please tick "I agree" before cancelling.');
                                return;
                              }
                              setSheet(() {
                                busy = true;
                                errMsg = null;
                              });
                              try {
                                await ApiService.postSigned('/plan/cancel', {'plan_id': plan['id'], 'normal_cancel': true});
                                if (ctx.mounted) Navigator.pop(ctx);
                                onDone();
                              } catch (e) {
                                setSheet(() {
                                  busy = false;
                                  errMsg = '${'$e'.replaceAll('Exception:', '').trim()}';
                                });
                              }
                            },
                      child: Text(busy ? 'Cancelling...' : 'Confirm Cancel Plan', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  static void showYieldPlansSheet(
    BuildContext context, {
    required List<Map<String, dynamic>> activePlans,
    required List<Map<String, dynamic>> profitClaims,
    required double totalProfit,
    required VoidCallback onDone,
  }) {
    final amtCtrl = TextEditingController();
    bool busy = false;
    String? bannerMsg;
    bool bannerError = false;
    final now = DateTime.now().toUtc();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (bannerMsg != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: (bannerError ? AppColors.coralRed : AppColors.emeraldMint).withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: bannerError ? AppColors.coralRed : AppColors.emeraldMint),
                    ),
                    child: Text(bannerMsg!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: bannerError ? AppColors.coralRed : AppColors.emeraldMint)),
                  ),
                Row(
                  children: [
                    const Expanded(child: Text('Plan Profit', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                    TextButton.icon(
                      onPressed: () => _showProfitHistoryModal(context, profitClaims),
                      icon: const Icon(Icons.history, color: AppColors.emeraldMint, size: 18),
                      label: const Text('History', style: TextStyle(color: AppColors.emeraldMint, fontWeight: FontWeight.bold)),
                    ),
                    IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                  ],
                ),
                const SizedBox(height: 6),
                if (activePlans.isEmpty && totalProfit <= 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text('No profit available yet.', style: TextStyle(color: AppColors.textSecondary))),
                  )
                else ...[
                  ...activePlans.map((p) {
                    final amt = double.tryParse('${p['principal'] ?? p['amount'] ?? 0}') ?? 0.0;
                    final rate = _rateFor(p);
                    final start = DateTime.tryParse('${p['last_payout_at'] ?? p['last_claim_at'] ?? p['created_at'] ?? ''}')?.toUtc();
                    final days = start == null ? 0.0 : now.difference(start).inSeconds.clamp(0, 30 * 86400) / 86400.0;
                    final earned = amt * rate * days;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.bgNavy,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.emeraldMint.withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('${_cleanTier(p['plan_tier'] ?? p['tier'])} (\$${amt.toStringAsFixed(0)})', style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text('Rate: ${(rate * 100).toStringAsFixed(1)}% / day', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          ]),
                          Text('+\$${earned.toStringAsFixed(4)}', style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.emeraldMint, fontSize: 15)),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: amtCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: 'Enter Profit Amount (Avail: \$${totalProfit.toStringAsFixed(4)})',
                            border: const OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.royalGold, foregroundColor: AppColors.bgNavy),
                        onPressed: () => setSheet(() => amtCtrl.text = totalProfit.toStringAsFixed(4)),
                        child: const Text('MAX', style: TextStyle(fontWeight: FontWeight.w900)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.emeraldMint,
                        foregroundColor: AppColors.bgNavy,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: busy
                          ? null
                          : () async {
                              final reqAmt = double.tryParse(amtCtrl.text.trim()) ?? 0.0;
                              if (reqAmt <= 0 || reqAmt > totalProfit + 0.0005) {
                                setSheet(() {
                                  bannerError = true;
                                  bannerMsg = 'Enter valid amount up to \$${totalProfit.toStringAsFixed(4)} USDT.';
                                });
                                return;
                              }
                              setSheet(() {
                                busy = true;
                                bannerMsg = null;
                              });
                              try {
                                await ApiService.postSigned('/plan/claim', {'amount': reqAmt});
                                if (ctx.mounted) Navigator.pop(ctx);
                                onDone();
                              } catch (e) {
                                setSheet(() {
                                  busy = false;
                                  bannerError = true;
                                  bannerMsg = '${'$e'.replaceAll('Exception:', '').trim()}';
                                });
                              }
                            },
                      child: Text(
                        busy ? 'Transferring Profit...' : 'Withdraw Profit to Wallet',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void _showProfitHistoryModal(BuildContext context, List<Map<String, dynamic>> claims) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (_) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Profit Withdrawal History', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          if (claims.isEmpty)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No profit withdrawal records yet.')))
          else
            ...claims.map((c) => Card(
                  color: AppColors.bgNavy,
                  child: ListTile(
                    title: Text('+\$${c['amount'] ?? c['gross_amount'] ?? 0} USDT Profit Claimed', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.emeraldMint)),
                    subtitle: Text(_fmtDt(c['created_at']), style: const TextStyle(fontSize: 11)),
                    trailing: const Text('CREDITED', style: TextStyle(color: AppColors.royalGold, fontWeight: FontWeight.bold, fontSize: 11)),
                  ),
                )),
        ],
      ),
    );
  }
}

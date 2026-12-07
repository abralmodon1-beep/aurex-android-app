import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';

class TeamTab extends StatefulWidget {
  const TeamTab({super.key});
  @override
  State<TeamTab> createState() => _TeamTabState();
}

class _TeamTabState extends State<TeamTab> {
  Map<String, dynamic>? _profile;
  List<Map<String, dynamic>> _invited = [];
  bool _loading = true;
  String? _bannerMsg;
  bool _bannerError = false;

  @override
  void initState() {
    super.initState();
    _loadTeam();
  }

  Future<void> _loadTeam() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser ?? AuthService.currentUser;
    if (user == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      Map<String, dynamic>? prof = await ApiService.fetchUserProfile();
      if (prof == null && user.email != null) {
        final byEmail = await client.from('users').select().eq('email', user.email!).maybeSingle();
        if (byEmail != null) prof = Map<String, dynamic>.from(byEmail);
      }
      final refCode = '${prof?['custom_user_id'] ?? prof?['referral_code'] ?? ''}';
      final members = <Map<String, dynamic>>[];
      if (refCode.isNotEmpty) {
        final res = await client
            .from('users')
            .select('id, custom_user_id, email, deposit_balance, created_at')
            .eq('referred_by', refCode)
            .order('created_at', ascending: false);
        for (final row in (res as List)) {
          members.add(Map<String, dynamic>.from(row));
        }
      }
      if (mounted) {
        setState(() {
          _profile = prof;
          _invited = members;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }
  Future<void> _claimReferralBalance() async {
    final refBal = double.tryParse('${_profile?['referral_balance'] ?? 0}') ?? 0.0;
    if (refBal < 10.0) {
      setState(() {
        _bannerError = true;
        _bannerMsg = 'Minimum \$10.00 USDT qualified referral balance is required to transfer.';
      });
      return;
    }
    try {
      final uid = '${_profile?['id']}';
      final mainBal = double.tryParse('${_profile?['deposit_balance'] ?? 0}') ?? 0.0;
      await Supabase.instance.client.from('users').update({
        'deposit_balance': mainBal + refBal,
        'referral_balance': 0.0,
      }).eq('id', uid);
      setState(() {
        _bannerError = false;
        _bannerMsg = '\$${refBal.toStringAsFixed(2)} USDT transferred to your Main Wallet!';
      });
      _loadTeam();
    } catch (e) {
      setState(() {
        _bannerError = true;
        _bannerMsg = 'Transfer error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = '${_profile?['custom_user_id'] ?? 'AX-PENDING'}';
    final refBal = double.tryParse('${_profile?['referral_balance'] ?? 0}') ?? 0.0;

    return _loading
        ? const Center(child: CircularProgressIndicator(color: AppColors.emeraldMint))
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_bannerMsg != null)
                Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: (_bannerError ? AppColors.coralRed : AppColors.emeraldMint).withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _bannerError ? AppColors.coralRed : AppColors.emeraldMint),
                  ),
                  child: Text(_bannerMsg!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _bannerError ? AppColors.coralRed : AppColors.emeraldMint)),
                ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.royalGold.withValues(alpha: 0.45)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Partner Invite Code & Qualified Rewards', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(code, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.emeraldMint)),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldMint, foregroundColor: AppColors.bgNavy),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: code));
                            setState(() {
                              _bannerError = false;
                              _bannerMsg = 'Invite Code $code copied to clipboard!';
                            });
                          },
                          icon: const Icon(Icons.copy, size: 16),
                          label: const Text('Copy Code', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const Divider(height: 22, color: AppColors.cardBorder),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Qualified Referral Balance', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          Text('\$${refBal.toStringAsFixed(2)} USDT', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.royalGold)),
                        ]),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.royalGold, foregroundColor: AppColors.bgNavy),
                          onPressed: _claimReferralBalance,
                          child: const Text('Transfer (\$10 Min)', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.emeraldMint.withValues(alpha: 0.35)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(Icons.verified_user_outlined, color: AppColors.emeraldMint, size: 18),
                      SizedBox(width: 6),
                      Text('Referral Bonus & 7-Day Risk Review Policy', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
                    ]),
                    SizedBox(height: 8),
                    Text(
                      '• Qualification Requirement: Invited partners must register with your code and activate a Vault Plan of \$50–\$5,000 USDT.\n'
                      '• 7-Day Risk Review: Upon plan activation, commissions enter a 7-day compliance review window (Start +\$2.50, Silver +\$5.00, Gold +\$7.50, Diamond +\$10.00).\n'
                      '• Auto-Credit Release: Rewards remain "Under Risk Review" until the 7-day requirement is completed, after which they are automatically credited to your balance.',
                      style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.45),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text('Invited Partners (${_invited.length})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (_invited.isEmpty)
                const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('No invited partners yet. Share your code to start earning.', style: TextStyle(color: AppColors.textSecondary))))
              else
                ..._invited.map((m) {
                  final joined = DateTime.tryParse('${m['created_at'] ?? ''}')?.toUtc();
                  final daysOld = joined == null ? 0 : DateTime.now().toUtc().difference(joined).inDays;
                  final qualified = daysOld >= 7;
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: (qualified ? AppColors.emeraldMint : AppColors.royalGold).withValues(alpha: 0.16),
                        child: Icon(qualified ? Icons.check_circle : Icons.hourglass_top, color: qualified ? AppColors.emeraldMint : AppColors.royalGold, size: 20),
                      ),
                      title: Text('${m['custom_user_id'] ?? 'Partner'}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(qualified ? '7-Day Requirement Met' : 'Day $daysOld/7 • Awaiting \$50+ Plan & 7d Hold', style: const TextStyle(fontSize: 11)),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: (qualified ? AppColors.emeraldMint : AppColors.royalGold).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          qualified ? 'AUTO-CREDITED' : 'UNDER RISK REVIEW',
                          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: qualified ? AppColors.emeraldMint : AppColors.royalGold),
                        ),
                      ),
                    ),
                  );
                }),
            ],
          );
  }
}

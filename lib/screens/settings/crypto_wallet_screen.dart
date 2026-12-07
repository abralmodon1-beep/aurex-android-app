import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_colors.dart';
import '../../services/auth_service.dart';
import '../../widgets/camera_qr_scanner.dart';

class CryptoWalletScreen extends StatefulWidget {
  final Map<String, dynamic>? profile;
  const CryptoWalletScreen({super.key, required this.profile});

  @override
  State<CryptoWalletScreen> createState() => _CryptoWalletScreenState();
}

class _CryptoWalletScreenState extends State<CryptoWalletScreen> {
  Map<String, dynamic> _wallets = {};

  @override
  void initState() {
    super.initState();
    final raw = widget.profile?['saved_crypto_wallets'];
    if (raw is Map) {
      _wallets = Map<String, dynamic>.from(raw);
    } else if ('${widget.profile?['usdt_address'] ?? ''}'.isNotEmpty) {
      _wallets['TRC20'] = {'nickname': 'Primary USDT', 'address': '${widget.profile?['usdt_address']}'};
    }
  }

  Future<void> _saveToDb() async {
    final user = Supabase.instance.client.auth.currentUser ?? AuthService.currentUser;
    if (user == null) return;
    final uid = '${widget.profile?['id'] ?? user.id}';
    final primaryAddr = '${_wallets['TRC20']?['address'] ?? _wallets['BEP20']?['address'] ?? ''}';
    await Supabase.instance.client.from('users').update({
      'saved_crypto_wallets': _wallets,
      'usdt_address': primaryAddr,
    }).eq('id', uid);
  }
  void _openChainSheet(String chainKey, String chainLabel) {
    final existing = _wallets[chainKey] is Map ? Map<String, dynamic>.from(_wallets[chainKey]) : null;
    final nickCtrl = TextEditingController(text: '${existing?['nickname'] ?? ''}');
    final addrCtrl = TextEditingController(text: '${existing?['address'] ?? ''}');
    final amtCtrl = TextEditingController();
    String? bannerMsg;
    bool bannerError = false;
    bool busy = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (bannerMsg != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: (bannerError ? AppColors.coralRed : AppColors.emeraldMint).withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: bannerError ? AppColors.coralRed : AppColors.emeraldMint),
                    ),
                    child: Text(bannerMsg!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: bannerError ? AppColors.coralRed : AppColors.emeraldMint)),
                  ),
                ],
                Row(
                  children: [
                    const CircleAvatar(backgroundColor: Color(0xFF1B3A2E), child: Text('₮', style: TextStyle(color: AppColors.emeraldMint, fontSize: 20, fontWeight: FontWeight.bold))),
                    const SizedBox(width: 10),
                    Expanded(child: Text('USDT • $chainLabel', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
                    if (existing != null)
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.coralRed),
                        onPressed: () async {
                          _wallets.remove(chainKey);
                          await _saveToDb();
                          if (mounted) setState(() {});
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(controller: nickCtrl, decoration: const InputDecoration(labelText: 'Wallet Nickname (e.g. My Binance)', border: OutlineInputBorder(), isDense: true)),
                const SizedBox(height: 10),
                TextField(
                  controller: addrCtrl,
                  decoration: InputDecoration(
                    labelText: '$chainKey Wallet Address',
                    border: const OutlineInputBorder(),
                    isDense: true,
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.qr_code_scanner, size: 20, color: AppColors.emeraldMint),
                      onPressed: () async {
                        final scanned = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const QrWalletScannerScreen()));
                        if (scanned != null && scanned.isNotEmpty) setSheet(() => addrCtrl.text = scanned);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amtCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Withdraw Amount in USDT (\$20 Min)', border: OutlineInputBorder(), isDense: true),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel'))),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.royalGold, foregroundColor: AppColors.bgNavy),
                        onPressed: busy ? null : () async {
                          if (addrCtrl.text.trim().length < 15) {
                            setSheet(() { bannerError = true; bannerMsg = 'Please enter a valid $chainKey address.'; });
                            return;
                          }
                          setSheet(() => busy = true);
                          _wallets[chainKey] = {
                            'nickname': nickCtrl.text.trim().isEmpty ? '$chainKey Vault' : nickCtrl.text.trim(),
                            'address': addrCtrl.text.trim(),
                          };
                          await _saveToDb();
                          if (mounted) setState(() {});
                          setSheet(() { busy = false; bannerError = false; bannerMsg = '$chainLabel wallet saved!'; });
                        },
                        child: const Text('Save Wallet', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldMint, foregroundColor: AppColors.bgNavy),
                        onPressed: busy ? null : () async {
                          final amt = double.tryParse(amtCtrl.text.trim()) ?? 0.0;
                          if (addrCtrl.text.trim().length < 15) {
                            setSheet(() { bannerError = true; bannerMsg = 'Enter a valid $chainKey address first.'; });
                            return;
                          }
                          if (amt < 20) {
                            setSheet(() { bannerError = true; bannerMsg = 'Minimum withdrawal is \$20 USDT.'; });
                            return;
                          }
                          final user = Supabase.instance.client.auth.currentUser ?? AuthService.currentUser;
                          if (user == null) return;
                          setSheet(() { busy = true; bannerMsg = null; });
                          try {
                            final uid = '${widget.profile?['id'] ?? user.id}';
                            final row = await Supabase.instance.client.from('users').select('deposit_balance').eq('id', uid).single();
                            final bal = double.tryParse('${row['deposit_balance'] ?? 0}') ?? 0.0;
                            if (bal < amt) {
                              setSheet(() { busy = false; bannerError = true; bannerMsg = 'Insufficient balance (\$${bal.toStringAsFixed(2)}).'; });
                              return;
                            }
                            _wallets[chainKey] = {'nickname': nickCtrl.text.trim().isEmpty ? '$chainKey Vault' : nickCtrl.text.trim(), 'address': addrCtrl.text.trim()};
                            await _saveToDb();
                            await Supabase.instance.client.from('users').update({'deposit_balance': bal - amt}).eq('id', uid);
                            await Supabase.instance.client.from('withdrawals').insert({
                              'user_id': uid,
                              'network': chainKey,
                              'gross_amount': amt,
                              'wallet_address': addrCtrl.text.trim(),
                              'status': 'pending',
                              'created_at': DateTime.now().toUtc().toIso8601String(),
                            });
                            setSheet(() { busy = false; bannerError = false; bannerMsg = 'USDT Withdrawal of \$${amt.toStringAsFixed(2)} submitted!'; });
                          } catch (e) {
                            setSheet(() { busy = false; bannerError = true; bannerMsg = 'Withdraw error: $e'; });
                          }
                        },
                        child: const Text('Withdraw', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final trc = _wallets['TRC20'];
    final bep = _wallets['BEP20'];
    return Scaffold(
      appBar: AppBar(backgroundColor: AppColors.cardDark, title: const Text('Crypto Wallet')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.emeraldMint.withValues(alpha: 0.45)),
            ),
            child: const Row(
              children: [
                CircleAvatar(radius: 24, backgroundColor: Color(0xFF1B3A2E), child: Text('₮', style: TextStyle(color: AppColors.emeraldMint, fontSize: 26, fontWeight: FontWeight.bold))),
                SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Tether (USDT)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('Select network below to manage address or withdraw', style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                  ]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const CircleAvatar(backgroundColor: Color(0x26FF5252), child: Text('TRX', style: TextStyle(color: AppColors.coralRed, fontWeight: FontWeight.bold, fontSize: 11))),
              title: const Text('Tron (TRC20)', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(trc != null ? '${trc['nickname']} • ${trc['address']}' : 'Tap to add Tron address or withdraw', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5)),
              trailing: Icon(trc != null ? Icons.edit_outlined : Icons.chevron_right, color: trc != null ? AppColors.emeraldMint : Colors.white54),
              onTap: () => _openChainSheet('TRC20', 'Tron (TRC20)'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const CircleAvatar(backgroundColor: Color(0x26FFD700), child: Text('BNB', style: TextStyle(color: AppColors.royalGold, fontWeight: FontWeight.bold, fontSize: 11))),
              title: const Text('BNB Smart Chain (BEP20)', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(bep != null ? '${bep['nickname']} • ${bep['address']}' : 'Tap to add BNB Chain address or withdraw', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5)),
              trailing: Icon(bep != null ? Icons.edit_outlined : Icons.chevron_right, color: bep != null ? AppColors.royalGold : Colors.white54),
              onTap: () => _openChainSheet('BEP20', 'BNB Chain (BEP20)'),
            ),
          ),
        ],
      ),
    );
  }
}

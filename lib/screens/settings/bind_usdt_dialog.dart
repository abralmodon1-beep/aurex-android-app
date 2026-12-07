import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_colors.dart';

class BindUsdtDialog {
  static Future<void> show(
    BuildContext context, {
    required Map<String, dynamic>? profile,
    required VoidCallback onSaved,
  }) async {
    final ctrl = TextEditingController(text: '${profile?['usdt_address'] ?? ''}');
    String net = '${profile?['usdt_network'] ?? 'TRC20'}';
    if (net != 'TRC20' && net != 'BEP20') net = 'TRC20';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          backgroundColor: AppColors.cardDark,
          title: const Text('Bind Withdrawal USDT Address'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: net,
                dropdownColor: AppColors.bgNavy,
                items: const [
                  DropdownMenuItem(value: 'TRC20', child: Text('USDT (TRC20)')),
                  DropdownMenuItem(value: 'BEP20', child: Text('USDT (BEP20)')),
                ],
                onChanged: (v) => setDlg(() => net = v!),
              ),
              const SizedBox(height: 10),
              TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Receiving USDT Address')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldMint, foregroundColor: AppColors.bgNavy),
              onPressed: () async {
                final uid = Supabase.instance.client.auth.currentUser?.id;
                if (uid == null || ctrl.text.trim().isEmpty) return;
                Navigator.pop(ctx);
                await Supabase.instance.client.from('users').update({
                  'usdt_network': net,
                  'usdt_address': ctrl.text.trim(),
                }).eq('id', uid);
                onSaved();
              },
              child: const Text('Save Wallet'),
            ),
          ],
        ),
      ),
    );
  }
}

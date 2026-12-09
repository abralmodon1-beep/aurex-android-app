import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_colors.dart';

class SupportTab extends StatefulWidget {
  const SupportTab({super.key});

  @override
  State<SupportTab> createState() => _SupportTabState();
}

class _SupportTabState extends State<SupportTab> {
  final _msgCtrl = TextEditingController();
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _messages = [];
  bool _connecting = true;
  bool _sending = false;
  Timer? _timer;

  bool _telegramEnabled = true;
  String _telegramUrl = 'https://t.me';

  @override
  void initState() {
    super.initState();
    _loadSocialLinks();
    _loadChat(initial: true);
    _timer = Timer.periodic(const Duration(seconds: 6), (_) => _loadChat());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadSocialLinks() async {
    try {
      final res = await http.get(Uri.parse('https://workers.dev'));
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body);
        final links = data['support_links'] is Map ? Map<String, dynamic>.from(data['support_links']) : <String, dynamic>{};
        setState(() {
          _telegramEnabled = links['enabled'] != false;
          final tg = '${links['telegram_url'] ?? ''}'.trim();
          if (tg.isNotEmpty) _telegramUrl = tg;
        });
      }
    } catch (_) {}
  }

  Future<void> _openTelegram() async {
    final uri = Uri.tryParse(_telegramUrl.trim());
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _loadChat({bool initial = false}) async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null) {
      if (mounted && initial) setState(() => _connecting = false);
      return;
    }
    try {
      final res = await _supabase
          .from('support_messages')
          .select()
          .eq('user_id', uid)
          .order('created_at', ascending: true)
          .limit(100);
      if (mounted) {
        setState(() {
          _messages = List<Map<String, dynamic>>.from(res);
          if (initial) _connecting = false;
        });
      }
    } catch (_) {
      if (mounted && initial) setState(() => _connecting = false);
    }
  }

  Future<void> _send() async {
    final txt = _msgCtrl.text.trim();
    final uid = _supabase.auth.currentUser?.id;
    if (txt.isEmpty || _sending || uid == null) return;
    setState(() => _sending = true);
    _msgCtrl.clear();
    try {
      await _supabase.from('support_messages').insert({
        'user_id': uid,
        'sender': 'user',
        'message': txt,
        'is_read': false,
      });
      await _loadChat();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          color: AppColors.cardDark,
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.support_agent, color: AppColors.emeraldMint, size: 28),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Aurex Concierge Desk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(
                        _connecting ? 'Connecting to Live Chat...' : '● Connected to Live Support',
                        style: TextStyle(color: _connecting ? AppColors.royalGold : AppColors.emeraldMint, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              if (_telegramEnabled && _telegramUrl.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF229ED9),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                    ),
                    onPressed: _openTelegram,
                    icon: const Icon(Icons.send, size: 17),
                    label: const Text('Chat on Telegram Support (24/7)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: _connecting
              ? const Center(child: CircularProgressIndicator(color: AppColors.emeraldMint))
              : _messages.isEmpty
                  ? const Center(child: Text('Send a message below or tap Telegram Support above.', style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _messages.length,
                      itemBuilder: (_, i) {
                        final m = _messages[i];
                        final isUser = m['sender'] == 'user';
                        return Align(
                          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 5),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: isUser ? AppColors.emeraldMint.withValues(alpha: 0.2) : AppColors.cardDark,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: isUser ? AppColors.emeraldMint : AppColors.cardBorder),
                            ),
                            child: Text('${m['message']}', style: const TextStyle(fontSize: 14)),
                          ),
                        );
                      },
                    ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          color: AppColors.cardDark,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _msgCtrl,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    hintText: 'Write message to support...',
                    filled: true,
                    fillColor: AppColors.bgNavy,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(onPressed: _sending ? null : _send, icon: const Icon(Icons.send, color: AppColors.emeraldMint)),
            ],
          ),
        ),
      ],
    );
  }
}

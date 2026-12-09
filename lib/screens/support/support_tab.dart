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

  bool _socialEnabled = true;
  String _telegramUrl = 'https://t.me';
  String _whatsappUrl = 'https://wa.me';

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
      final res = await http.get(Uri.parse('https://' 'aurex-backend.abralmodon1' '.workers.dev/public/live-feed'));
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body);
        final links = data['support_links'] is Map ? Map<String, dynamic>.from(data['support_links']) : <String, dynamic>{};
        setState(() {
          _socialEnabled = links['enabled'] != false;
          final tg = '${links['telegram_url'] ?? ''}'.trim();
          final wa = '${links['whatsapp_url'] ?? ''}'.trim();
          if (tg.isNotEmpty) _telegramUrl = tg;
          if (wa.isNotEmpty) _whatsappUrl = wa;
        });
      }
    } catch (_) {}
  }

  Future<void> _openExternal(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl.trim());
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
              if (_socialEnabled) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (_telegramUrl.isNotEmpty)
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF229ED9),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                          ),
                          onPressed: () => _openExternal(_telegramUrl),
                          icon: const Icon(Icons.send, size: 16),
                          label: const Text('Telegram Chat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                        ),
                      ),
                    if (_telegramUrl.isNotEmpty && _whatsappUrl.isNotEmpty) const SizedBox(width: 10),
                    if (_whatsappUrl.isNotEmpty)
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF25D366),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                          ),
                          onPressed: () => _openExternal(_whatsappUrl),
                          icon: const Icon(Icons.chat, size: 16),
                          label: const Text('WhatsApp Support', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: _connecting
              ? const Center(child: CircularProgressIndicator(color: AppColors.emeraldMint))
              : _messages.isEmpty
                  ? const Center(child: Text('Send a message below or use Telegram / WhatsApp above.', style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5)))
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

import 'dart:async';
import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../services/api_client.dart';

class SupportTab extends StatefulWidget {
  const SupportTab({super.key});

  @override
  State<SupportTab> createState() => _SupportTabState();
}

class _SupportTabState extends State<SupportTab> {
  final _msgCtrl = TextEditingController();
  List<Map<String, dynamic>> _messages = [];
  bool _connecting = true;
  bool _sending = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadChat(initial: true);
    _timer = Timer.periodic(const Duration(seconds: 6), (_) => _loadChat());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadChat({bool initial = false}) async {
    try {
      final list = await ApiClient.fetchSupportMessages();
      if (mounted) {
        setState(() {
          _messages = list;
          if (initial) _connecting = false;
        });
      }
    } catch (_) {
      if (mounted && initial) setState(() => _connecting = false);
    }
  }

  Future<void> _send() async {
    final txt = _msgCtrl.text.trim();
    if (txt.isEmpty || _sending) return;
    setState(() => _sending = true);
    _msgCtrl.clear();
    try {
      await ApiClient.sendSupportMessage(txt);
      await _loadChat();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: AppConfig.coralRed),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          color: AppConfig.cardDark,
          child: Row(
            children: [
              const Icon(Icons.support_agent, color: AppConfig.emeraldMint, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Aurex Concierge Desk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(
                      _connecting ? 'Connecting to Live Chat...' : '● Connected to Live Support',
                      style: TextStyle(
                        color: _connecting ? AppConfig.royalGold : AppConfig.emeraldMint,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _connecting
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: AppConfig.emeraldMint),
                      SizedBox(height: 12),
                      Text('Connecting to Live Chat...', style: TextStyle(color: AppConfig.royalGold)),
                    ],
                  ),
                )
              : _messages.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Connected to Live Support.\nSend a message below and our desk will reply shortly.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppConfig.textSecondary),
                        ),
                      ),
                    )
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
                              color: isUser ? AppConfig.emeraldMint.withOpacity(0.2) : AppConfig.cardDark,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: isUser ? AppConfig.emeraldMint : AppConfig.cardBorder),
                            ),
                            child: Text('${m['message']}', style: const TextStyle(fontSize: 14)),
                          ),
                        );
                      },
                    ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          color: AppConfig.cardDark,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _msgCtrl,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    hintText: 'Write message to support...',
                    filled: true,
                    fillColor: AppConfig.bgNavy,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _sending ? null : _send,
                icon: const Icon(Icons.send, color: AppConfig.emeraldMint),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

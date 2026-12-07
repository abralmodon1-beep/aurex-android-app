import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_colors.dart';

class AppUpdateScreen extends StatefulWidget {
  final String currentVersion;
  final String latestVersion;
  final String apkUrl;
  final String notes;

  const AppUpdateScreen({
    super.key,
    required this.currentVersion,
    required this.latestVersion,
    required this.apkUrl,
    required this.notes,
  });

  @override
  State<AppUpdateScreen> createState() => _AppUpdateScreenState();
}

class _AppUpdateScreenState extends State<AppUpdateScreen> {
  bool _downloading = false;
  double _progress = 0.0;
  String? _statusMsg;
  bool _isError = false;

  Future<void> _downloadAndInstall() async {
    final targetUrl = widget.apkUrl.isNotEmpty
        ? widget.apkUrl
        : 'https://workers.dev';

    setState(() {
      _downloading = true;
      _progress = 0.0;
      _isError = false;
      _statusMsg = 'Connecting to Aurex High-Speed Edge Server...';
    });

    try {
      final client = http.Client();
      final req = http.Request('GET', Uri.parse(targetUrl));
      final res = await client.send(req).timeout(const Duration(seconds: 60));

      if (res.statusCode != 200) {
        throw Exception('Server returned ${res.statusCode}');
      }

      final total = res.contentLength ?? 0;
      int received = 0;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/aurex_update.apk');
      final sink = file.openWrite();

      await for (final chunk in res.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (mounted && total > 0) {
          setState(() {
            _progress = (received / total).clamp(0.0, 1.0);
            _statusMsg = 'Downloading APK... ${(_progress * 100).toStringAsFixed(0)}%';
          });
        }
      }
      await sink.close();
      client.close();

      if (!mounted) return;
      setState(() {
        _downloading = false;
        _progress = 1.0;
        _isError = false;
        _statusMsg = 'Download Complete! Launching Android Installer...';
      });

      final result = await OpenFilex.open(file.path);
      if (result.type != ResultType.done && mounted) {
        setState(() {
          _isError = true;
          _statusMsg = 'Allow "Install Unknown Apps" permission, or tap Browser Download below.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _downloading = false;
          _isError = true;
          _statusMsg = 'In-app download failed ($e). Use Browser Download below.';
        });
      }
    }
  }

  Future<void> _openInBrowser() async {
    final targetUrl = widget.apkUrl.isNotEmpty
        ? widget.apkUrl
        : 'https://workers.dev';
    final uri = Uri.parse(targetUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final hasNew = widget.latestVersion.trim() != widget.currentVersion.trim();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.cardDark,
        title: const Text('Aurex App Update Center'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: (hasNew ? AppColors.royalGold : AppColors.emeraldMint).withValues(alpha: 0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      hasNew ? Icons.new_releases : Icons.verified,
                      color: hasNew ? AppColors.royalGold : AppColors.emeraldMint,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hasNew
                                ? 'New Update Available: v${widget.latestVersion}'
                                : 'Installed Version: v${widget.currentVersion}',
                            style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Current: v${widget.currentVersion}  •  Latest: v${widget.latestVersion}',
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24, color: AppColors.cardBorder),
                const Text('Release Notes:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                Text(
                  widget.notes,
                  style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (_statusMsg != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: (_isError ? AppColors.coralRed : AppColors.emeraldMint).withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _isError ? AppColors.coralRed : AppColors.emeraldMint),
              ),
              child: Text(
                _statusMsg!,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: _isError ? AppColors.coralRed : AppColors.emeraldMint,
                ),
              ),
            ),
          ],
          if (_downloading) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: _progress > 0 ? _progress : null,
                minHeight: 8,
                backgroundColor: Colors.white12,
                valueColor: const AlwaysStoppedAnimation(AppColors.emeraldMint),
              ),
            ),
            const SizedBox(height: 16),
          ],
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.emeraldMint,
              foregroundColor: AppColors.bgNavy,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            onPressed: _downloading ? null : _downloadAndInstall,
            icon: const Icon(Icons.download_for_offline),
            label: Text(
              hasNew ? 'Download & Install v${widget.latestVersion}' : 'Download Latest APK',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.royalGold),
              foregroundColor: AppColors.royalGold,
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
            onPressed: _openInBrowser,
            icon: const Icon(Icons.open_in_browser),
            label: const Text('Download via Browser (Fast Mirror)', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

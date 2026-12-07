import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_config.dart';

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

  bool _isNewer(String remote, String local) {
    final r = remote.replaceAll(RegExp(r'[^0-9.]'), '').split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final l = local.replaceAll(RegExp(r'[^0-9.]'), '').split('.').map((e) => int.tryParse(e) ?? 0).toList();
    for (int i = 0; i < 3; i++) {
      final rv = i < r.length ? r[i] : 0;
      final lv = i < l.length ? l[i] : 0;
      if (rv > lv) return true;
      if (rv < lv) return false;
    }
    return false;
  }

  Future<void> _downloadAndInstall() async {
    final targetUrl = widget.apkUrl.startsWith('http')
        ? widget.apkUrl
        : '${AppConfig.workerBaseUrl}/download-apk';

    setState(() {
      _downloading = true;
      _progress = 0.0;
      _isError = false;
      _statusMsg = 'Downloading v${widget.latestVersion} from Aurex Edge...';
    });

    try {
      final client = http.Client();
      final req = http.Request('GET', Uri.parse(targetUrl));
      final res = await client.send(req).timeout(const Duration(seconds: 90));

      if (res.statusCode != 200) {
        throw Exception('Server returned ${res.statusCode}');
      }

      final total = res.contentLength ?? 0;
      int received = 0;
      final dir = await getExternalStorageDirectory() ?? await getTemporaryDirectory();
      final file = File('${dir.path}/aurex_v${widget.latestVersion}.apk');
      if (await file.exists()) await file.delete();

      final sink = file.openWrite();
      await for (final chunk in res.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (mounted && total > 0) {
          setState(() {
            _progress = (received / total).clamp(0.0, 1.0);
            _statusMsg = 'Downloading... ${(_progress * 100).toStringAsFixed(0)}%';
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
        _statusMsg = 'Opening Android Package Installer...';
      });

      final result = await OpenFilex.open(
        file.path,
        type: 'application/vnd.android.package-archive',
      );
      if (result.type != ResultType.done && mounted) {
        setState(() {
          _isError = true;
          _statusMsg = 'Enable "Install unknown apps" for Aurex in phone settings, then tap Update again.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _downloading = false;
          _isError = true;
          _statusMsg = 'Update download failed: ${'$e'.replaceAll('Exception:', '').trim()}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasNew = _isNewer(widget.latestVersion, widget.currentVersion);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.cardDark,
        title: const Text('System Update'),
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
                      hasNew ? Icons.system_update : Icons.check_circle,
                      color: hasNew ? AppColors.royalGold : AppColors.emeraldMint,
                      size: 34,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hasNew ? 'New Update Available: v${widget.latestVersion}' : 'Your App is Up to Date',
                            style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Installed Version: v${widget.currentVersion}',
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (hasNew) ...[
                  const Divider(height: 24, color: AppColors.cardBorder),
                  const Text('What’s New:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  Text(
                    widget.notes,
                    style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
                  ),
                ],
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
          if (hasNew)
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.emeraldMint,
                foregroundColor: AppColors.bgNavy,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              onPressed: _downloading ? null : _downloadAndInstall,
              icon: const Icon(Icons.download_for_offline),
              label: Text(
                'Update Now (v${widget.latestVersion})',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
        ],
      ),
    );
  }
}

import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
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
  String _status = '';

  bool get _hasNewUpdate =>
      widget.apkUrl.trim().startsWith('http') &&
      widget.latestVersion.trim().isNotEmpty &&
      widget.latestVersion.trim() != widget.currentVersion.trim();

  Future<void> _downloadAndInstall() async {
    final url = widget.apkUrl.trim().replaceAll('"', '');
    if (!url.startsWith('http')) return;
    setState(() {
      _downloading = true;
      _progress = 0.0;
      _status = 'Connecting to release server...';
    });
    try {
      final dir = (await getExternalStorageDirectory()) ?? (await getTemporaryDirectory());
      final savePath = '${dir.path}/aurex_v${widget.latestVersion}.apk';
      final dio = Dio(BaseOptions(
        followRedirects: true,
        maxRedirects: 10,
        connectTimeout: const Duration(seconds: 25),
        receiveTimeout: const Duration(minutes: 5),
        headers: {'User-Agent': 'Mozilla/5.0 (Android; Mobile)', 'Accept': '*/*'},
      ));
      await dio.download(
        url,
        savePath,
        onReceiveProgress: (rec, tot) {
          if (mounted) {
            final mb = (rec / (1024 * 1024)).toStringAsFixed(1);
            setState(() {
              if (tot > 0) _progress = rec / tot;
              _status = 'Downloading: $mb MB...';
            });
          }
        },
      );
      final file = File(savePath);
      if (!await file.exists() || await file.length() < 3 * 1024 * 1024) {
        if (mounted) setState(() => _status = 'Error: Invalid APK file (Check public release URL).');
        return;
      }
      if (mounted) setState(() => _status = 'Installing update...');
      final res = await OpenFilex.open(savePath, type: 'application/vnd.android.package-archive');
      if (res.type != ResultType.done && mounted) {
        setState(() => _status = 'Allow "Install unknown apps" in Phone Settings, then tap again.');
      }
    } catch (e) {
      if (mounted) setState(() => _status = 'Download error: $e');
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: AppColors.cardDark, title: const Text('App Version & Updates')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      _hasNewUpdate ? Icons.system_update : Icons.verified_user,
                      size: 54,
                      color: _hasNewUpdate ? AppColors.royalGold : AppColors.emeraldMint,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _hasNewUpdate
                          ? 'New Update Available: v${widget.latestVersion}'
                          : 'Updated (v${widget.currentVersion})',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _hasNewUpdate ? AppColors.royalGold : AppColors.emeraldMint,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('Current Version: v${widget.currentVersion}',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    if (_hasNewUpdate) ...[
                      const Divider(height: 24),
                      Text(widget.notes, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13)),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_status.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(_status, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.emeraldMint, fontSize: 12)),
              ),
            if (_downloading) ...[
              LinearProgressIndicator(value: _progress > 0 ? _progress : null, color: AppColors.emeraldMint),
              const SizedBox(height: 14),
            ],
            if (_hasNewUpdate)
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldMint, foregroundColor: AppColors.bgNavy),
                  onPressed: _downloading ? null : _downloadAndInstall,
                  icon: const Icon(Icons.download_rounded),
                  label: Text(_downloading ? 'Downloading...' : 'Download & Install v${widget.latestVersion}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

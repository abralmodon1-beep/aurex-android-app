import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_colors.dart';
import '../../core/countries_list.dart';

class KycIdScanDialog {
  static Future<bool> _verifyIdWithAi(XFile file) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final res = await recognizer.processImage(InputImage.fromFilePath(file.path));
      final txt = res.text.toUpperCase();
      return RegExp(r'\d').allMatches(txt).length >= 6 && txt.length >= 20;
    } finally {
      await recognizer.close();
    }
  }

  static Future<String?> _pickCountry(BuildContext context, String current) async {
    String q = '';
    return showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSearch) {
          final list = CountriesList.all.where((c) => c.toLowerCase().contains(q.toLowerCase())).toList();
          return AlertDialog(
            backgroundColor: AppColors.cardDark,
            title: const Text('Select Issuing Country', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            content: SizedBox(
              width: double.maxFinite,
              height: 340,
              child: Column(
                children: [
                  TextField(
                    autofocus: true,
                    decoration: const InputDecoration(hintText: 'Search country...', prefixIcon: Icon(Icons.search), isDense: true),
                    onChanged: (v) => setSearch(() => q = v),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (_, i) => ListTile(
                        dense: true,
                        title: Text(list[i], style: TextStyle(color: list[i] == current ? AppColors.emeraldMint : Colors.white)),
                        onTap: () => Navigator.pop(ctx, list[i]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  static Future<void> show(BuildContext context, {required String currentCountry, required VoidCallback onVerified}) async {
    final picker = ImagePicker();
    String country = currentCountry;
    XFile? front;
    XFile? back;
    bool saving = false;
    String? err;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          backgroundColor: AppColors.cardDark,
          title: const Text('Smart AI Camera KYC'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                onTap: () async {
                  final picked = await _pickCountry(ctx, country);
                  if (picked != null) setDlg(() => country = picked);
                },
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Issuing Country', border: OutlineInputBorder(), suffixIcon: Icon(Icons.search)),
                  child: Text(country, style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 12),
              if (err != null) Text(err!, style: const TextStyle(color: AppColors.coralRed, fontSize: 11)),
              OutlinedButton.icon(
                onPressed: () async {
                  final img = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
                  if (img == null) return;
                  final ok = await _verifyIdWithAi(img);
                  setDlg(() {
                    front = ok ? img : null;
                    err = ok ? null : 'Invalid Front ID! Scan a clear government ID.';
                  });
                },
                icon: Icon(front != null ? Icons.check_circle : Icons.camera_alt, color: AppColors.emeraldMint),
                label: Text(front != null ? 'Front ID Verified ✓' : '1. Scan Front of ID Card'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  final img = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
                  if (img == null) return;
                  final ok = await _verifyIdWithAi(img);
                  setDlg(() {
                    back = ok ? img : null;
                    err = ok ? null : 'Invalid Back ID! Scan back of your ID.';
                  });
                },
                icon: Icon(back != null ? Icons.check_circle : Icons.camera_alt, color: AppColors.emeraldMint),
                label: Text(back != null ? 'Back ID Verified ✓' : '2. Scan Back of ID Card'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldMint, foregroundColor: AppColors.bgNavy),
              onPressed: (front == null || back == null || saving)
                  ? null
                  : () async {
                      setDlg(() => saving = true);
                      final uid = Supabase.instance.client.auth.currentUser?.id;
                      if (uid == null) return;
                      final hash = sha256.convert(<int>[...utf8.encode(uid), ...(await front!.readAsBytes()), ...(await back!.readAsBytes())]).toString();
                      await Supabase.instance.client.from('users').update({
                        'kyc_status': 'verified',
                        'kyc_country': country,
                        'kyc_hash': hash,
                      }).eq('id', uid);
                      if (ctx.mounted) Navigator.pop(ctx);
                      onVerified();
                    },
              child: Text(saving ? 'Verifying...' : 'Complete KYC'),
            ),
          ],
        ),
      ),
    );
  }
}

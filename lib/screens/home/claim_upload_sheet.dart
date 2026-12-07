import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/app_colors.dart';
import '../../services/api_service.dart';

class ClaimUploadSheet extends StatefulWidget {
  const ClaimUploadSheet({super.key});

  @override
  State<ClaimUploadSheet> createState() => _ClaimUploadSheetState();
}

class _ClaimUploadSheetState extends State<ClaimUploadSheet> {
  final _amtCtrl = TextEditingController();
  final _picker = ImagePicker();
  String _net = 'TRC20';
  XFile? _proof;
  bool _sending = false;

  Future<void> _submit() async {
    final amt = double.tryParse(_amtCtrl.text.trim()) ?? 0;
    if (amt <= 0 || _proof == null) return;
    setState(() => _sending = true);
    try {
      final b64 = base64Encode(await _proof!.readAsBytes());
      await ApiService.postSigned('/deposit/claim', {
        'network': _net,
        'amount': amt,
        'txid': 'CLAIM_${DateTime.now().millisecondsSinceEpoch}',
        'proof_base64': b64,
      });
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Deposit Claim Submitted!'), backgroundColor: AppColors.emeraldMint),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'.replaceAll('Exception: ', '')), backgroundColor: AppColors.coralRed),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Manual Deposit Claim Desk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _net,
            dropdownColor: AppColors.bgNavy,
            decoration: const InputDecoration(labelText: 'Transfer Network', border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 'TRC20', child: Text('USDT (TRC20)')),
              DropdownMenuItem(value: 'BEP20', child: Text('USDT (BEP20)')),
            ],
            onChanged: (v) => setState(() => _net = v!),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amtCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Sent Amount (USDT)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final img = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 50, maxWidth: 800);
              if (img != null) setState(() => _proof = img);
            },
            icon: Icon(_proof != null ? Icons.check_circle : Icons.upload_file, color: AppColors.emeraldMint),
            label: Text(_proof != null ? 'Screenshot Attached ✓' : 'Upload Payment Screenshot'),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldMint, foregroundColor: AppColors.bgNavy),
              onPressed: _sending ? null : _submit,
              child: Text(_sending ? 'Submitting...' : 'Submit Deposit Claim', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

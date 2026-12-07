import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_colors.dart';
import '../../services/auth_service.dart';

class ProfileManageScreen extends StatefulWidget {
  final Map<String, dynamic>? profile;
  const ProfileManageScreen({super.key, required this.profile});

  @override
  State<ProfileManageScreen> createState() => _ProfileManageScreenState();
}

class _ProfileManageScreenState extends State<ProfileManageScreen> {
  final _nameCtrl = TextEditingController();
  String _selectedIcon = 'shield';
  String? _base64Photo;
  bool _saving = false;
  String? _bannerMsg;
  bool _bannerError = false;

  static const _customIcons = <String, IconData>{
    'shield': Icons.shield_outlined,
    'bank': Icons.account_balance,
    'diamond': Icons.diamond_outlined,
    'crown': Icons.workspace_premium,
    'vault': Icons.lock_person_outlined,
    'globe': Icons.public,
  };

  @override
  void initState() {
    super.initState();
    _nameCtrl.text = '${widget.profile?['full_name'] ?? widget.profile?['name'] ?? ''}';
    final savedAvatar = '${widget.profile?['avatar_url'] ?? ''}';
    if (savedAvatar.startsWith('data:image')) {
      _base64Photo = savedAvatar;
    } else if (_customIcons.containsKey(savedAvatar)) {
      _selectedIcon = savedAvatar;
    }
  }

  Future<void> _pickGalleryPhoto() async {
    try {
      final picker = ImagePicker();
      final img = await picker.pickImage(source: ImageSource.gallery, maxWidth: 320, imageQuality: 75);
      if (img == null) return;
      final bytes = await File(img.path).readAsBytes();
      setState(() {
        _base64Photo = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        _bannerError = false;
        _bannerMsg = 'Gallery photo selected! Tap Save Profile Changes.';
      });
    } catch (e) {
      setState(() {
        _bannerError = true;
        _bannerMsg = 'Could not open gallery: $e';
      });
    }
  }

  Future<void> _saveProfile() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() {
        _bannerError = true;
        _bannerMsg = 'Please enter your display name.';
      });
      return;
    }
    final user = Supabase.instance.client.auth.currentUser ?? AuthService.currentUser;
    if (user == null) return;

    setState(() {
      _saving = true;
      _bannerMsg = null;
    });

    try {
      final uid = '${widget.profile?['id'] ?? user.id}';
      final avatarVal = _base64Photo ?? _selectedIcon;
      await Supabase.instance.client.from('users').update({
        'full_name': name,
        'avatar_url': avatarVal,
      }).eq('id', uid);

      if (!mounted) return;
      setState(() {
        _saving = false;
        _bannerError = false;
        _bannerMsg = 'Profile updated successfully!';
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _bannerError = true;
          _bannerMsg = 'Update failed: $e';
        });
      }
    }
  }

  Future<void> _confirmDeleteProfile() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text('Delete Vault Profile?', style: TextStyle(color: AppColors.coralRed)),
        content: const Text(
          'This will permanently deactivate your profile and sign you out. Make sure all active vaults and balances are settled first.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.coralRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete Permanently'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      final user = Supabase.instance.client.auth.currentUser ?? AuthService.currentUser;
      final uid = '${widget.profile?['id'] ?? user?.id ?? ''}';
      if (uid.isNotEmpty) {
        await Supabase.instance.client.from('users').update({'status': 'deleted'}).eq('id', uid);
      }
      await AuthService.signOut();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _bannerError = true;
          _bannerMsg = 'Delete error: $e';
        });
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    Widget avatarPreview;
    if (_base64Photo != null && _base64Photo!.contains(',')) {
      final raw = base64Decode(_base64Photo!.split(',').last);
      avatarPreview = CircleAvatar(radius: 42, backgroundImage: MemoryImage(raw));
    } else {
      avatarPreview = CircleAvatar(
        radius: 42,
        backgroundColor: AppColors.royalGold.withValues(alpha: 0.18),
        child: Icon(_customIcons[_selectedIcon] ?? Icons.shield_outlined, size: 40, color: AppColors.royalGold),
      );
    }

    return Scaffold(
      appBar: AppBar(backgroundColor: AppColors.cardDark, title: const Text('Profile Management')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_bannerMsg != null) ...[
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: (_bannerError ? AppColors.coralRed : AppColors.emeraldMint).withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _bannerError ? AppColors.coralRed : AppColors.emeraldMint),
              ),
              child: Text(_bannerMsg!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _bannerError ? AppColors.coralRed : AppColors.emeraldMint)),
            ),
          ],
          Center(child: avatarPreview),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldMint, foregroundColor: AppColors.bgNavy),
                onPressed: _pickGalleryPhoto,
                icon: const Icon(Icons.photo_library, size: 16),
                label: const Text('Gallery Photo', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              if (_base64Photo != null) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => setState(() => _base64Photo = null),
                  child: const Text('Use Icon', style: TextStyle(color: AppColors.royalGold)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          const Text('Or Select Institutional Avatar Icon:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            children: _customIcons.entries.map((e) {
              final active = _base64Photo == null && _selectedIcon == e.key;
              return InkWell(
                onTap: () => setState(() {
                  _base64Photo = null;
                  _selectedIcon = e.key;
                }),
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: active ? AppColors.royalGold : AppColors.cardDark,
                  child: Icon(e.value, color: active ? AppColors.bgNavy : Colors.white70, size: 20),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Full Name / Display Name',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.emeraldMint,
              foregroundColor: AppColors.bgNavy,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _saving ? null : _saveProfile,
            child: Text(_saving ? 'Saving...' : 'Save Profile Changes', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          ),
          const SizedBox(height: 28),
          const Divider(color: AppColors.cardBorder),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.coralRed),
              foregroundColor: AppColors.coralRed,
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
            onPressed: _confirmDeleteProfile,
            icon: const Icon(Icons.delete_forever),
            label: const Text('Delete My Profile Account', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

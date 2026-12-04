import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/app_config.dart';
import '../services/api_client.dart';
import '../services/security_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  bool _isLogin = true;
  bool _loading = false;

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    if (email.isEmpty || pass.length < 6) {
      _showMsg('Enter valid email and password (min 6 chars)', isError: true);
      return;
    }

    setState(() => _loading = true);
    try {
      final supabase = Supabase.instance.client;
      if (_isLogin) {
        await supabase.auth.signInWithPassword(email: email, password: pass);
      } else {
        await supabase.auth.signUp(email: email, password: pass);
      }

      // Check if device hardware key & profile are bound
      final profile = await ApiClient.fetchUserProfile();
      if (profile == null) {
        final fp = await SecurityService.getDeviceFingerprint();
        final pubKey = await SecurityService.getOrCreatePublicKeySpki();
        await ApiClient.postSigned(
          '/v1/auth/device-bind',
          {
            'email': email,
            'device_fingerprint': fp,
            'hardware_pub_key': pubKey,
            'referred_by': _refCtrl.text.trim().isEmpty ? null : _refCtrl.text.trim(),
            'turnstile_token': 'app_native_verified',
          },
          requireSignature: false,
        );
      }
    } catch (e) {
      _showMsg(e.toString().replaceAll('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showMsg(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppConfig.coralRed : AppConfig.emeraldMint,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.shield_outlined, size: 56, color: AppConfig.emeraldMint),
                const SizedBox(height: 16),
                const Text(
                  AppConfig.appName,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Institutional Digital Asset Management',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppConfig.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 32),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Institutional Email',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _passCtrl,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Master Password',
                            prefixIcon: Icon(Icons.lock_outline),
                          ),
                        ),
                        if (!_isLogin) ...[
                          const SizedBox(height: 14),
                          TextField(
                            controller: _refCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Sponsor Referral ID (Optional)',
                              prefixIcon: Icon(Icons.group_add_outlined),
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppConfig.emeraldMint,
                              foregroundColor: AppConfig.bgNavy,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: _loading ? null : _submit,
                            child: _loading
                                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                                : Text(
                                    _isLogin ? 'Sign In Securely' : 'Create Vault Account',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => setState(() => _isLogin = !_isLogin),
                  child: Text(
                    _isLogin ? 'New Investor? Register Institutional Account' : 'Already Registered? Sign In',
                    style: const TextStyle(color: AppConfig.royalGold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

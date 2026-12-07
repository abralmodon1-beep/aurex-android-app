import 'dart:convert';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/app_config.dart';

class AuthService {
  static final _supabase = Supabase.instance.client;
  static const _webClientId =
      '462313686935-ree0s5ecrdfpfgtosmhb5s8ra0ltvbbu.apps.googleusercontent.com';

  static bool get isLoggedIn => _supabase.auth.currentSession != null;
  static User? get currentUser => _supabase.auth.currentUser;

  static Future<void> signInEmail(String email, String password) async {
    await _supabase.auth.signInWithPassword(email: email, password: password);
  }

  static Future<void> registerEmail({
    required String email,
    required String password,
    String? referredBy,
  }) async {
    final res = await http.post(
      Uri.parse('${AppConfig.workerBaseUrl}/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        if (referredBy != null && referredBy.isNotEmpty) 'referred_by': referredBy,
      }),
    );
    final decoded = jsonDecode(res.body);
    if (res.statusCode >= 400 || decoded['ok'] == false) {
      throw Exception(decoded['error'] ?? 'Registration failed');
    }
    await signInEmail(email, password);
  }

  static Future<void> signInGoogle() async {
    final googleSignIn = GoogleSignIn(serverClientId: _webClientId);
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) throw Exception('Google Sign-In cancelled');
    final auth = await googleUser.authentication;
    if (auth.idToken == null) throw Exception('Google token unavailable');
    await _supabase.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: auth.idToken!,
      accessToken: auth.accessToken,
    );
  }

  static Future<void> signOut() async => _supabase.auth.signOut();
}

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../core/app_config.dart';
import 'security_service.dart';

class ApiClient {
  static final _supabase = Supabase.instance.client;
  static const _uuid = Uuid();

  // Signed POST Mutation to Cloudflare Worker (/v1/*)
  static Future<Map<String, dynamic>> postSigned(
    String path,
    Map<String, dynamic> body, {
    bool requireSignature = true,
  }) async {
    final session = _supabase.auth.currentSession;
    if (session == null) {
      throw Exception('Session expired. Please sign in again.');
    }

    final rawBody = jsonEncode(body);
    final idempotencyKey = _uuid.v4();

    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${session.accessToken}',
      'X-Idempotency-Key': idempotencyKey,
    };

    if (requireSignature) {
      headers['X-Hardware-Sig'] = await SecurityService.signPayload(rawBody);
    }

    final response = await http.post(
      Uri.parse('${AppConfig.workerBaseUrl}$path'),
      headers: headers,
      body: rawBody,
    );

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 400) {
      throw Exception(decoded['error'] ?? 'Request failed');
    }
    return decoded;
  }

  // Direct Read-Only Queries from Supabase (Unlimited Free Tier Reads)
  static Future<Map<String, dynamic>?> fetchUserProfile() async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null) return null;
    final res = await _supabase.from('users').select().eq('id', uid).maybeSingle();
    return res;
  }

  static Future<List<Map<String, dynamic>>> fetchActivePlans() async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null) return [];
    final res = await _supabase
        .from('user_plans')
        .select()
        .eq('user_id', uid)
        .eq('status', 'active')
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  static Future<List<Map<String, dynamic>>> fetchDeposits() async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null) return [];
    final res = await _supabase
        .from('deposits')
        .select()
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .limit(30);
    return List<Map<String, dynamic>>.from(res);
  }

  static Future<List<Map<String, dynamic>>> fetchWithdrawals() async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null) return [];
    final res = await _supabase
        .from('withdrawals')
        .select()
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .limit(30);
    return List<Map<String, dynamic>>.from(res);
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../core/app_config.dart';
import 'security_service.dart';

class ApiClient {
  static final _supabase = Supabase.instance.client;
  static const _uuid = Uuid();

  static bool get isLoggedIn => _supabase.auth.currentSession != null;

  static String _cleanError(dynamic raw) {
    final s = raw.toString();
    final msgMatch = RegExp(r'"message"\s*:\s*"([^"]+)"').firstMatch(s);
    if (msgMatch != null && msgMatch.group(1) != null) {
      return msgMatch.group(1)!;
    }
    return s
        .replaceAll('Exception:', '')
        .replaceAll(RegExp(r'Supabase Error \(\d+\):'), '')
        .trim();
  }

  static String _normalizePath(String path) {
    var clean = path.startsWith('/v1/') ? path.substring(3) : path;
    if (clean == '/deposit/check-now') clean = '/deposit/sync';
    if (clean == '/plans/activate') clean = '/plan/activate';
    if (clean == '/plans/claim') clean = '/plan/claim';
    if (clean == '/withdrawals/request') clean = '/withdrawal/request';
    return clean;
  }

  static Future<Map<String, dynamic>> postSigned(
    String path,
    Map<String, dynamic> body, {
    bool requireSignature = false,
  }) async {
    final session = _supabase.auth.currentSession;
    if (session == null) {
      throw Exception('Please sign in to continue.');
    }

    final rawBody = jsonEncode(body);
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${session.accessToken}',
      'X-Idempotency-Key': _uuid.v4(),
    };

    try {
      headers['X-Hardware-Sig'] = await SecurityService.signPayload(rawBody);
    } catch (_) {}

    final normalizedPath = _normalizePath(path);
    final response = await http.post(
      Uri.parse('${AppConfig.workerBaseUrl}$normalizedPath'),
      headers: headers,
      body: rawBody,
    );

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 400 || decoded['ok'] == false) {
      throw Exception(_cleanError(decoded['error'] ?? 'Unable to complete request.'));
    }
    return decoded;
  }

  static Future<Map<String, dynamic>?> fetchUserProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    Map<String, dynamic>? bestProfile;
    try {
      final res = await postSigned('/user/profile', {});
      if (res['profile'] != null) {
        bestProfile = Map<String, dynamic>.from(res['profile']);
      }
    } catch (_) {}

    try {
      final rows = await _supabase
          .from('users')
          .select()
          .or('id.eq.${user.id}${user.email != null ? ',email.ilike.${user.email}' : ''}');
      for (final r in rows) {
        final m = Map<String, dynamic>.from(r);
        final curDep = double.tryParse('${bestProfile?['deposit_balance'] ?? 0}') ?? 0;
        final newDep = double.tryParse('${m['deposit_balance'] ?? 0}') ?? 0;
        if (bestProfile == null || newDep > curDep || m['id'] == user.id) {
          bestProfile = {
            ...?bestProfile,
            ...m,
            'deposit_balance': newDep > curDep ? newDep : curDep,
          };
        }
      }
    } catch (_) {}

    return bestProfile;
  }

  static Future<Map<String, dynamic>> fetchMasterWallets() async {
    final row = await _supabase
        .from('system_settings')
        .select('value')
        .eq('key', 'wallets')
        .maybeSingle();
    if (row != null && row['value'] is Map) {
      return Map<String, dynamic>.from(row['value']);
    }
    return {'trc20': '', 'bep20': ''};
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

  static Future<List<Map<String, dynamic>>> fetchAllPlansHistory() async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null) return [];
    final res = await _supabase
        .from('user_plans')
        .select()
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .limit(50);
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
        .limit(50);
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
        .limit(50);
    return List<Map<String, dynamic>>.from(res);
  }

  static Future<List<Map<String, dynamic>>> fetchSupportMessages() async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null) return [];
    final res = await _supabase
        .from('support_messages')
        .select()
        .eq('user_id', uid)
        .order('created_at', ascending: true)
        .limit(100);
    return List<Map<String, dynamic>>.from(res);
  }

  static Future<void> sendSupportMessage(String text) async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null) throw Exception('Please sign in to chat with live support.');
    await _supabase.from('support_messages').insert({
      'user_id': uid,
      'sender': 'user',
      'message': text,
      'is_read': false,
    });
  }
}

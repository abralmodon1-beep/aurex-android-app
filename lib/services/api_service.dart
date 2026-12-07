import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../core/app_config.dart';
import 'biometric_service.dart';

class ApiService {
  static final _supabase = Supabase.instance.client;
  static const _uuid = Uuid();

  static String _cleanError(dynamic raw) {
    final s = raw.toString();
    final m = RegExp(r'"message"\s*:\s*"([^"]+)"').firstMatch(s);
    if (m != null && m.group(1) != null) return m.group(1)!;
    return s.replaceAll('Exception:', '').trim();
  }

  static String _normalizePath(String path) {
    var clean = path.startsWith('/v1/') ? path.substring(3) : path;
    if (clean == '/deposit/check-now') clean = '/deposit/sync';
    if (clean == '/plans/activate') clean = '/plan/activate';
    if (clean == '/plans/claim') clean = '/plan/claim';
    if (clean == '/withdrawals/request') clean = '/withdrawal/request';
    return clean;
  }

  static Future<Map<String, dynamic>> postSigned(String path, Map<String, dynamic> body) async {
    final session = _supabase.auth.currentSession;
    if (session == null) throw Exception('Please sign in to continue.');

    final rawBody = jsonEncode(body);
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${session.accessToken}',
      'X-Idempotency-Key': _uuid.v4(),
    };
    try {
      headers['X-Hardware-Sig'] = await BiometricService.signPayload(rawBody);
    } catch (_) {}

    final response = await http.post(
      Uri.parse('${AppConfig.workerBaseUrl}${_normalizePath(path)}'),
      headers: headers,
      body: rawBody,
    );
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 400 || decoded['ok'] == false) {
      throw Exception(_cleanError(decoded['error'] ?? 'Request failed'));
    }
    return decoded;
  }

  static Future<Map<String, dynamic>?> fetchUserProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;
    Map<String, dynamic>? best;
    try {
      final res = await postSigned('/user/profile', {});
      if (res['profile'] != null) best = Map<String, dynamic>.from(res['profile']);
    } catch (_) {}

    final rows = await _supabase
        .from('users')
        .select()
        .or('id.eq.${user.id}${user.email != null ? ',email.ilike.${user.email}' : ''}');
    for (final r in rows) {
      final m = Map<String, dynamic>.from(r);
      final cur = double.tryParse('${best?['deposit_balance'] ?? 0}') ?? 0;
      final nxt = double.tryParse('${m['deposit_balance'] ?? 0}') ?? 0;
      if (best == null || nxt > cur || m['id'] == user.id) {
        best = {...?best, ...m, 'deposit_balance': nxt > cur ? nxt : cur};
      }
    }
    return best;
  }

  static Future<List<Map<String, dynamic>>> fetchTable(String table, {String? status}) async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null) return [];
    var query = _supabase.from(table).select().eq('user_id', uid);
    if (status != null) query = query.eq('status', status);
    final res = await query.order('created_at', ascending: false).limit(50);
    return List<Map<String, dynamic>>.from(res);
  }
}

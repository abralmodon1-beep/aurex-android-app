import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class CurrencyRateService {
  static const Map<String, String> countryToCurrency = {
    'Pakistan': 'PKR',
    'United Arab Emirates (UAE)': 'AED',
    'Saudi Arabia': 'SAR',
    'United Kingdom (UK)': 'GBP',
    'United States (USA)': 'USD',
    'India': 'INR',
    'Qatar': 'QAR',
    'Kuwait': 'KWD',
    'Oman': 'OMR',
    'Bahrain': 'BHD',
    'Turkey': 'TRY',
    'Malaysia': 'MYR',
    'Germany': 'EUR',
    'France': 'EUR',
    'Canada': 'CAD',
    'Australia': 'AUD',
  };

  static Future<Map<String, dynamic>> getLiveRate(String country) async {
    final curr = countryToCurrency[country] ?? 'USD';
    if (curr == 'USD') return {'currency': 'USD', 'rate': 1.0};

    try {
      final url = Uri.parse(
        'https://api.coingecko.com/api/v3/simple/price?ids=tether&vs_currencies=${curr.toLowerCase()}',
      );
      final res = await http.get(url).timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final rate = (data['tether']?[curr.toLowerCase()] as num?)?.toDouble();
        if (rate != null && rate > 0) return {'currency': curr, 'rate': rate};
      }
    } catch (_) {}

    try {
      final row = await Supabase.instance.client
          .from('system_settings')
          .select('value')
          .eq('key', 'live_usdt_rates')
          .maybeSingle();
      if (row != null && row['value'] is Map) {
        final dbRate = (row['value'][curr] as num?)?.toDouble();
        if (dbRate != null && dbRate > 0) return {'currency': curr, 'rate': dbRate};
      }
    } catch (_) {}

    return {'currency': 'USD', 'rate': 1.0};
  }
}

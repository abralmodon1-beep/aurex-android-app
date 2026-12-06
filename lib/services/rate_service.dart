import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class RateService {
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
    'Italy': 'EUR',
    'Spain': 'EUR',
    'Canada': 'CAD',
    'Australia': 'AUD',
  };

  static Future<Map<String, dynamic>> getLiveRateForCountry(String country) async {
    final currency = countryToCurrency[country] ?? 'USD';
    if (currency == 'USD') return {'currency': 'USD', 'rate': 1.0};

    // 1. Live Market API se real-time USDT rate fetch karein
    try {
      final url = Uri.parse(
        'https://coingecko.com{currency.toLowerCase()}',
      );
      final res = await http.get(url).timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final liveRate = (data['tether']?[currency.toLowerCase()] as num?)?.toDouble();
        if (liveRate != null && liveRate > 0) {
          return {'currency': currency, 'rate': liveRate};
        }
      }
    } catch (_) {}

    // 2. Fallback: Supabase system_settings se rate lein
    try {
      final row = await Supabase.instance.client
          .from('system_settings')
          .select('value')
          .eq('key', 'live_usdt_rates')
          .maybeSingle();
      if (row != null && row['value'] is Map) {
        final dbRate = (row['value'][currency] as num?)?.toDouble();
        if (dbRate != null && dbRate > 0) {
          return {'currency': currency, 'rate': dbRate};
        }
      }
    } catch (_) {}

    return {'currency': 'USD', 'rate': 1.0};
  }
}

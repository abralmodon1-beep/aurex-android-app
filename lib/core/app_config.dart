import 'package:flutter/material.dart';

class AppConfig {
  static const String appName = 'Aurex Institutional';
  static const String shortName = 'Aurex';
  static const String appVersion = '1.0.0';

  // Live Backend Endpoints (Protected from browser URL shortening)
  static const String supabaseUrl = 'https://' 'dgbkzjrkjqbqilhnjwuu' '.supabase.co';
  static const String supabaseAnonKey = 'sb_publishable_ly55MDkEADXrbKWDWwrj5g_VM86vBVq';
  static const String workerBaseUrl = 'https://' 'aurex-backend.abralmodon1' '.workers.dev';

  // Dark Institutional Fintech Color Palette
  static const Color bgNavy = Color(0xFF0A0E17);
  static const Color cardDark = Color(0xFF131A29);
  static const Color cardBorder = Color(0xFF1F293D);
  static const Color emeraldMint = Color(0xFF00D084);
  static const Color royalGold = Color(0xFFF5B041);
  static const Color coralRed = Color(0xFFFF4D4D);
  static const Color textPrimary = Color(0xFFF4F6FA);
  static const Color textSecondary = Color(0xFF8B98B0);

  // 4 Plans x 5 Fixed Tiers Matrix (No Compounding)
  static const List<Map<String, dynamic>> planTiers = [
    {'tier': 'Starter', 'principal': 50.0, 'rate': 3.0, 'refBonus': 2.50, 'profit30d': 64.0},
    {'tier': 'Starter', 'principal': 100.0, 'rate': 3.0, 'refBonus': 2.50, 'profit30d': 128.0},
    {'tier': 'Starter', 'principal': 200.0, 'rate': 3.0, 'refBonus': 2.50, 'profit30d': 256.0},
    {'tier': 'Starter', 'principal': 300.0, 'rate': 3.0, 'refBonus': 2.50, 'profit30d': 384.0},
    {'tier': 'Starter', 'principal': 400.0, 'rate': 3.0, 'refBonus': 2.50, 'profit30d': 512.0},
    {'tier': 'Silver', 'principal': 500.0, 'rate': 4.0, 'refBonus': 5.00, 'profit30d': 790.0},
    {'tier': 'Silver', 'principal': 600.0, 'rate': 4.0, 'refBonus': 5.00, 'profit30d': 948.0},
    {'tier': 'Silver', 'principal': 700.0, 'rate': 4.0, 'refBonus': 5.00, 'profit30d': 1106.0},
    {'tier': 'Silver', 'principal': 800.0, 'rate': 4.0, 'refBonus': 5.00, 'profit30d': 1264.0},
    {'tier': 'Silver', 'principal': 900.0, 'rate': 4.0, 'refBonus': 5.00, 'profit30d': 1422.0},
    {'tier': 'Gold', 'principal': 1000.0, 'rate': 5.0, 'refBonus': 7.50, 'profit30d': 1880.0},
    {'tier': 'Gold', 'principal': 1250.0, 'rate': 5.0, 'refBonus': 7.50, 'profit30d': 2350.0},
    {'tier': 'Gold', 'principal': 1500.0, 'rate': 5.0, 'refBonus': 7.50, 'profit30d': 2820.0},
    {'tier': 'Gold', 'principal': 1750.0, 'rate': 5.0, 'refBonus': 7.50, 'profit30d': 3290.0},
    {'tier': 'Gold', 'principal': 1900.0, 'rate': 5.0, 'refBonus': 7.50, 'profit30d': 3572.0},
    {'tier': 'VIP', 'principal': 2000.0, 'rate': 6.0, 'refBonus': 10.00, 'profit30d': 4360.0},
    {'tier': 'VIP', 'principal': 2500.0, 'rate': 6.0, 'refBonus': 10.00, 'profit30d': 5450.0},
    {'tier': 'VIP', 'principal': 3000.0, 'rate': 6.0, 'refBonus': 10.00, 'profit30d': 6540.0},
    {'tier': 'VIP', 'principal': 4000.0, 'rate': 6.0, 'refBonus': 10.00, 'profit30d': 8720.0},
    {'tier': 'VIP', 'principal': 5000.0, 'rate': 6.0, 'refBonus': 10.00, 'profit30d': 10900.0},
  ];
}

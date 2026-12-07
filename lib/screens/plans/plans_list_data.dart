import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class PlansListData {
  static const double maxPlanCap = 5000.0;

  static const List<Map<String, dynamic>> tiers = [
    {
      'name': 'Start',
      'badge': 'ENTRY VAULT',
      'rate': 0.03,
      'rateLabel': '3.0% Daily',
      'range': '\$50–\$400',
      'ref': '+\$2.50 Ref',
      'color': AppColors.emeraldMint,
      'allocations': [50.0, 100.0, 150.0, 200.0, 300.0, 400.0],
    },
    {
      'name': 'Silver',
      'badge': 'PRIORITY YIELD',
      'rate': 0.04,
      'rateLabel': '4.0% Daily',
      'range': '\$500–\$950',
      'ref': '+\$5.00 Ref',
      'color': Colors.cyanAccent,
      'allocations': [500.0, 600.0, 700.0, 800.0, 900.0, 950.0],
    },
    {
      'name': 'Gold',
      'badge': 'EXECUTIVE POOL',
      'rate': 0.05,
      'rateLabel': '5.0% Daily',
      'range': '\$1,000–\$1,950',
      'ref': '+\$7.50 Ref',
      'color': AppColors.royalGold,
      'allocations': [1000.0, 1200.0, 1400.0, 1600.0, 1800.0, 1950.0],
    },
    {
      'name': 'Diamond VIP',
      'badge': 'SOVEREIGN MAX \$5K',
      'rate': 0.06,
      'rateLabel': '6.0% Daily',
      'range': '\$2,000–\$5,000',
      'ref': '+\$10.00 Ref',
      'color': Colors.purpleAccent,
      'allocations': [2000.0, 2500.0, 3000.0, 3500.0, 4000.0, 5000.0],
    },
  ];
}

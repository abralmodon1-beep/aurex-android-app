import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class VaultBgCanvas extends StatelessWidget {
  final Widget child;
  const VaultBgCanvas({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF070C18), AppColors.bgNavy, Color(0xFF060A13)],
        ),
      ),
      child: child,
    );
  }
}

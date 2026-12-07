import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/app_config.dart';
import '../../services/auth_service.dart';
import '../../widgets/member_rank_badge.dart';
import '../auth/auth_screen.dart';

class HomeTopBar extends StatelessWidget {
  final Map<String, dynamic>? profile;
  final VoidCallback onSignedIn;

  const HomeTopBar({super.key, required this.profile, required this.onSignedIn});

  @override
  Widget build(BuildContext context) {
    final loggedIn = AuthService.isLoggedIn;
    final customId = loggedIn ? (profile?['custom_user_id'] ?? 'AX-VERIFIED') : 'GUEST PREVIEW';
    final rank = (profile?['member_rank'] ?? 'Silver').toString();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(AppConfig.appName, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 3),
            Row(
              children: [
                Text('ID: $customId', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                if (loggedIn) ...[const SizedBox(width: 8), MemberRankBadge(rank: rank)],
              ],
            ),
          ],
        ),
        if (!loggedIn)
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldMint, foregroundColor: AppColors.bgNavy),
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
              onSignedIn();
            },
            child: const Text('Sign In', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.emeraldMint.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('● LIVE AUDIT',
                style: TextStyle(color: AppColors.emeraldMint, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
      ],
    );
  }
}

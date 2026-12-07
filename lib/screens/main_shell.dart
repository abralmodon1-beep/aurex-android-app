import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'home/home_tab.dart';
import 'plans/plans_tab.dart';
import 'ranks/ranks_tab.dart';
import 'support/support_tab.dart';
import 'settings/settings_tab.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final List<Widget> _tabs = const [
    HomeTab(),
    PlansTab(),
    RanksTab(),
    SupportTab(),
    SettingsTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _tabs[_index]),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.cardBorder, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          backgroundColor: AppColors.cardDark,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColors.emeraldMint,
          unselectedItemColor: AppColors.textSecondary,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.layers_outlined), label: 'Plans'),
            BottomNavigationBarItem(icon: Icon(Icons.emoji_events_outlined), label: 'Ranks'),
            BottomNavigationBarItem(icon: Icon(Icons.support_agent), label: 'Support'),
            BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: 'Settings'),
          ],
        ),
      ),
    );
  }
}

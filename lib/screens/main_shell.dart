import 'package:flutter/material.dart';
import '../core/app_config.dart';
import 'home_tab.dart';
import 'plans_tab.dart';
import 'support_tab.dart';
import 'settings_tab.dart';
import 'widgets/community_feed_widgets.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final List<Widget> _tabs = [
    const HomeTab(),
    const PlansTab(),
    ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Text('Top Rank Leaders', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        SizedBox(height: 14),
        TopRankMembersCard(),
      ],
    ),
    const SupportTab(),
    const SettingsTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _tabs[_index]),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppConfig.cardBorder, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          backgroundColor: AppConfig.cardDark,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppConfig.emeraldMint,
          unselectedItemColor: AppConfig.textSecondary,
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

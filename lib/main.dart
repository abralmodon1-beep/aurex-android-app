import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/app_colors.dart';
import 'core/app_config.dart';
import 'screens/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );
  runApp(const AurexInstitutionalApp());
}

class AurexInstitutionalApp extends StatelessWidget {
  const AurexInstitutionalApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData.dark();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppConfig.appName,
      theme: base.copyWith(
        scaffoldBackgroundColor: AppColors.bgNavy,
        cardColor: AppColors.cardDark,
        textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
        colorScheme: const ColorScheme.dark(
          primary: AppColors.emeraldMint,
          secondary: AppColors.royalGold,
          surface: AppColors.cardDark,
        ),
      ),
      home: const AurexSplashScreen(),
    );
  }
}

class AurexSplashScreen extends StatefulWidget {
  const AurexSplashScreen({super.key});

  @override
  State<AurexSplashScreen> createState() => _AurexSplashScreenState();
}

class _AurexSplashScreenState extends State<AurexSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..forward();

    _navTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainShell()),
      );
    });
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.0, -0.1),
            radius: 1.1,
            colors: [Color(0xFF13223D), Color(0xFF0A0F1C), Color(0xFF060911)],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 240,
              height: 240,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 230,
                    height: 230,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.royalGold.withValues(alpha: 0.22),
                        width: 1.2,
                      ),
                    ),
                  ),
                  Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.emeraldMint.withValues(alpha: 0.28),
                        width: 1.2,
                      ),
                    ),
                  ),
                  Container(
                    width: 108,
                    height: 108,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF10192C),
                      border: Border.all(color: AppColors.royalGold, width: 2.2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.royalGold.withValues(alpha: 0.35),
                          blurRadius: 34,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.account_balance,
                      size: 48,
                      color: AppColors.royalGold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'AUREX INSTITUTIONAL',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w800,
                letterSpacing: 3.2,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'SOVEREIGN PRIVATE WEALTH & VAULTS',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.4,
                color: AppColors.royalGold,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: 160,
              child: AnimatedBuilder(
                animation: _ctrl,
                builder: (_, __) => ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: _ctrl.value,
                    minHeight: 4,
                    backgroundColor: const Color(0xFF1A253B),
                    color: AppColors.emeraldMint,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

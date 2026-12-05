import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/app_config.dart';
import 'screens/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );

  runApp(const AurexApp());
}

class AurexApp extends StatelessWidget {
  const AurexApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.dark().textTheme,
    );

    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppConfig.bgNavy,
        primaryColor: AppConfig.emeraldMint,
        textTheme: baseTextTheme.apply(
          bodyColor: AppConfig.textPrimary,
          displayColor: AppConfig.textPrimary,
        ),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
        ),
        cardTheme: CardThemeData(
          color: AppConfig.cardDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppConfig.cardBorder, width: 1),
          ),
        ),
        colorScheme: const ColorScheme.dark(
          primary: AppConfig.emeraldMint,
          secondary: AppConfig.royalGold,
          error: AppConfig.coralRed,
          surface: AppConfig.cardDark,
        ),
      ),
      home: const LuxurySplashScreen(),
    );
  }
}

class LuxurySplashScreen extends StatefulWidget {
  const LuxurySplashScreen({super.key});

  @override
  State<LuxurySplashScreen> createState() => _LuxurySplashScreenState();
}

class _LuxurySplashScreenState extends State<LuxurySplashScreen> with TickerProviderStateMixin {
  late final AnimationController _spinCtrl;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);

    Timer(const Duration(seconds: 5), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainShell()),
      );
    });
  }

  @override
  void dispose() {
    _spinCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: Listenable.merge([_spinCtrl, _pulseCtrl]),
        builder: (context, _) {
          final angle = _spinCtrl.value * 2 * math.pi;
          final glow = 0.25 + (_pulseCtrl.value * 0.35);

          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(math.cos(angle) * 0.2, math.sin(angle) * 0.2),
                radius: 1.25,
                colors: const [Color(0xFF1E2D4A), Color(0xFF0E1524), Color(0xFF070A12)],
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.rotate(
                  angle: angle,
                  child: Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppConfig.royalGold.withOpacity(0.28), width: 1.5),
                    ),
                  ),
                ),
                Transform.rotate(
                  angle: -angle * 1.5,
                  child: Container(
                    width: 185,
                    height: 185,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppConfig.emeraldMint.withOpacity(0.32), width: 1.5),
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(colors: [Color(0xFF233454), Color(0xFF0E1626)]),
                        border: Border.all(color: AppConfig.royalGold, width: 2.2),
                        boxShadow: [
                          BoxShadow(color: AppConfig.royalGold.withOpacity(glow), blurRadius: 34, spreadRadius: 6),
                        ],
                      ),
                      child: const Icon(Icons.account_balance, size: 54, color: AppConfig.royalGold),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'AUREX INSTITUTIONAL',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, letterSpacing: 4, color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'SOVEREIGN PRIVATE WEALTH & VAULTS',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 2.2, color: AppConfig.royalGold),
                    ),
                    const SizedBox(height: 36),
                    SizedBox(
                      width: 170,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: _spinCtrl.value,
                          minHeight: 4,
                          backgroundColor: AppConfig.cardBorder,
                          color: AppConfig.emeraldMint,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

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
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.ltr,
          child: child!,
        );
      },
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
  late final AnimationController _progressCtrl;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _progressCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))..forward();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);

    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainShell()),
      );
    });
  }

  @override
  void dispose() {
    _progressCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: Listenable.merge([_progressCtrl, _pulseCtrl]),
        builder: (context, _) {
          final angle = _progressCtrl.value * 2 * math.pi;
          final glow = 0.25 + (_pulseCtrl.value * 0.35);

          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0A1220), Color(0xFF132238), Color(0xFF070B14)],
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.rotate(
                  angle: angle,
                  child: Container(
                    width: 230,
                    height: 230,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(56),
                      border: Border.all(color: AppConfig.emeraldMint.withOpacity(0.28), width: 1.5),
                    ),
                  ),
                ),
                Transform.rotate(
                  angle: -angle * 1.2,
                  child: Container(
                    width: 175,
                    height: 175,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppConfig.royalGold.withOpacity(0.35), width: 1.5),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1C2E4A), Color(0xFF0D1726)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: Border.all(color: AppConfig.emeraldMint, width: 2.2),
                          boxShadow: [
                            BoxShadow(color: AppConfig.emeraldMint.withOpacity(glow), blurRadius: 34, spreadRadius: 6),
                          ],
                        ),
                        child: const Icon(Icons.shield_moon_outlined, size: 54, color: AppConfig.emeraldMint),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        'AUREX INSTITUTIONAL',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, letterSpacing: 4, color: Colors.white),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'NEXT-GEN DIGITAL VAULTS & GLOBAL LIQUIDITY',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 2.0, color: AppConfig.emeraldMint),
                      ),
                      const SizedBox(height: 36),
                      SizedBox(
                        width: 200,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: _progressCtrl.value,
                            minHeight: 5,
                            backgroundColor: AppConfig.cardBorder,
                            color: AppConfig.royalGold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

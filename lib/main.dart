import 'dart:async';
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

class _LuxurySplashScreenState extends State<LuxurySplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..forward();
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack);
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);

    Timer(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainShell()),
      );
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.1,
            colors: [Color(0xFF16243B), Color(0xFF0A0E17)],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: ScaleTransition(
              scale: _scale,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(colors: [Color(0xFF1B2B44), Color(0xFF0E1524)]),
                      border: Border.all(color: AppConfig.royalGold, width: 2),
                      boxShadow: [
                        BoxShadow(color: AppConfig.royalGold.withOpacity(0.28), blurRadius: 28, spreadRadius: 4),
                      ],
                    ),
                    child: const Icon(Icons.account_balance, size: 58, color: AppConfig.royalGold),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'AUREX',
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, letterSpacing: 6, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'INSTITUTIONAL PRIVATE WEALTH',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 2.5, color: AppConfig.royalGold),
                  ),
                  const SizedBox(height: 36),
                  const SizedBox(
                    width: 120,
                    child: LinearProgressIndicator(
                      minHeight: 3,
                      backgroundColor: AppConfig.cardBorder,
                      color: AppConfig.emeraldMint,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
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
  runApp(const AurexApp());
}

class AurexApp extends StatelessWidget {
  const AurexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.bgNavy,
        cardColor: AppColors.cardDark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.emeraldMint,
          secondary: AppColors.royalGold,
          surface: AppColors.cardDark,
        ),
      ),
      home: const SovereignSplashScreen(),
    );
  }
}

class SovereignSplashScreen extends StatefulWidget {
  const SovereignSplashScreen({super.key});
  @override
  State<SovereignSplashScreen> createState() => _SovereignSplashScreenState();
}

class _SovereignSplashScreenState extends State<SovereignSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..forward();

    Timer(const Duration(milliseconds: 2800), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 450),
          pageBuilder: (_, __, ___) => const MainShell(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
        ),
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
      body: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) {
          final t = _ctrl.value;
          final fade = t < 0.2 ? (t / 0.2) : 1.0;
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(painter: _SplashVaultPainter(t)),
              ),
              Center(
                child: Opacity(
                  opacity: fade,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 150,
                        height: 150,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Transform.rotate(
                              angle: t * 2 * pi,
                              child: Container(
                                width: 142,
                                height: 142,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.royalGold.withValues(alpha: 0.65),
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                            Transform.rotate(
                              angle: -t * 3 * pi,
                              child: Container(
                                width: 114,
                                height: 114,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.emeraldMint.withValues(alpha: 0.75),
                                    width: 1.8,
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              width: 82,
                              height: 82,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF16223B), Color(0xFF0A0F1C)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.royalGold.withValues(alpha: 0.35),
                                    blurRadius: 24,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.account_balance,
                                color: AppColors.royalGold,
                                size: 38,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),
                      const Text(
                        'AUREX INSTITUTIONAL',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3.0,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'SOVEREIGN PRIVATE WEALTH & VAULTS',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.8,
                          color: AppColors.royalGold,
                        ),
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: 190,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: t,
                            minHeight: 4,
                            backgroundColor: Colors.white12,
                            valueColor: const AlwaysStoppedAnimation(AppColors.emeraldMint),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SplashVaultPainter extends CustomPainter {
  final double t;
  _SplashVaultPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 30);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF101C36), Color(0xFF070B14)],
          radius: 0.9,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // Expanding sonar pulse rings
    for (int i = 0; i < 3; i++) {
      final p = (t * 1.5 + i * 0.33) % 1.0;
      final radius = 55 + p * 170;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = (i.isEven ? AppColors.royalGold : AppColors.emeraldMint)
              .withValues(alpha: (1.0 - p) * 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }

    // Orbiting gold & emerald nodes
    for (int i = 0; i < 8; i++) {
      final angle = (t * 2 * pi) + (i * pi / 4);
      final orbitR = i.isEven ? 71.0 : 57.0;
      final pos = Offset(center.dx + cos(angle) * orbitR, center.dy + sin(angle) * orbitR);
      canvas.drawCircle(
        pos,
        3.2,
        Paint()..color = i.isEven ? AppColors.royalGold : AppColors.emeraldMint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SplashVaultPainter old) => old.t != t;
}
